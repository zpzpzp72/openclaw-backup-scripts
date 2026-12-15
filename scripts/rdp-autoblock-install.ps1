# rdp-autoblock-install.ps1 - install RDP scanner autoblock as hidden SYSTEM scheduled tasks.
# MUST run elevated (AtStartup + SYSTEM tasks need admin). Writes install-result.json.
# Uses schtasks.exe (proven persistent) instead of Register-ScheduledTask.

$ErrorActionPreference = 'Stop'
$dir = 'C:\ProgramData\OpenClawRdpGuard'
$trace = Join-Path $dir 'task-run.log'
$res = [ordered]@{ started = (Get-Date).ToString('o'); elevated = $false; ok = $true; steps = @() }
function Step($name, $ok, $detail) {
  $script:res.steps += [ordered]@{ name = $name; ok = [bool]$ok; detail = [string]$detail }
  Write-Host ('  step: ' + $name + ' -> ok=' + $ok + '  ' + $detail)
  if (-not $ok) { $script:res.ok = $false }
}

try { $res.elevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) } catch {}
Step 'is-admin' $res.elevated ('elevated=' + $res.elevated)
if (-not $res.elevated) {
  Step 'fatal' $false 'not elevated - aborting'
  try { ($res | ConvertTo-Json -Depth 8) | Out-File -FilePath 'C:\Windows\Temp\rdp-autoblock-install-result.json' -Encoding utf8 } catch {}
  Write-Host 'NOT ELEVATED - aborting'
  Start-Sleep -Seconds 8
  exit 1
}

# 1. install dir + script + wrapper cmd
try { if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null } } catch {}
Step 'mkdir' (Test-Path $dir) $dir
$dst = Join-Path $dir 'rdp-scanner-autoblock.ps1'
$copied = $false
foreach ($s in @('C:\Windows\Temp\rdp-scanner-autoblock.ps1', '.\rdp-scanner-autoblock.ps1')) {
  if (Test-Path $s) { try { Copy-Item $s $dst -Force; $copied = $true; break } catch {} }
}
Step 'copy-script' $copied $dst

$runCmd = Join-Path $dir 'run.cmd'
$runLines = @(
  '@echo off',
  'powershell.exe -NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File \"C:\\ProgramData\\OpenClawRdpGuard\\rdp-scanner-autoblock.ps1\" -Apply >> \"C:\\ProgramData\\OpenClawRdpGuard\\task-run.log\" 2>&1'
)
Set-Content -Path $runCmd -Value $runLines -Encoding ASCII
Step 'write-wrapper' (Test-Path $runCmd) $runCmd

# 2. scheduled tasks via schtasks (no quoting issues, proven persistent)
foreach ($spec in @(
  @{ name = 'OpenClaw RDP Autoblock (Every 5m)'; sched = 'minute'; extra = '/mo 5' },
  @{ name = 'OpenClaw RDP Autoblock (Startup)'; sched = 'onstart'; extra = '/delay 0002:00' }
)) {
  $a = @('/create', '/tn', $spec.name, '/tr', $runCmd, '/sc', $spec.sched)
  if ($spec.extra) { $a += $spec.extra.Split(' ') }
  $a += @('/ru', 'SYSTEM', '/rl', 'HIGHEST', '/f')
  $out = & schtasks.exe @a 2>&1 | Out-String
  $rc = $LASTEXITCODE
  Step ('create ' + $spec.name) ($rc -eq 0) ('exit=' + $rc + ' | ' + $out.Trim())
}

# 3. verify the tasks really exist (elevated query; SYSTEM tasks are invisible to medium IL)
foreach ($n in @('OpenClaw RDP Autoblock (Every 5m)','OpenClaw RDP Autoblock (Startup)')) {
  $q = & schtasks.exe /query /tn $n /fo LIST /v 2>&1 | Out-String
  Step ('verify-exists ' + $n) ($q -match [regex]::Escape($n)) ('len=' + $q.Length)
}

# 4. enlarge RDP event logs 1MB -> 32MB
foreach ($l in @('Microsoft-Windows-RemoteDesktopServices-RdpCoreTS/Operational','Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational','Microsoft-Windows-TerminalServices-LocalSessionManager/Operational')) {
  try {
    wevtutil sl $l /ms:33554432 | Out-Null
    $sz = (Get-WinEvent -ListLog $l).MaximumSizeInBytes
    Step ('logsize ' + $l) ($sz -ge 33554432) ([Math]::Round($sz/1MB,2).ToString() + ' MB')
  } catch { Step ('logsize ' + $l) $false $_.Exception.Message }
}

# 5. end-to-end proof: trigger the task now, watch the trace log grow
try {
  if (Test-Path $trace) { Remove-Item $trace -Force }
  & schtasks.exe /run /tn 'OpenClaw RDP Autoblock (Every 5m)' | Out-Null
  Start-Sleep -Seconds 30
  $after = -1
  if (Test-Path $trace) { $after = (Get-Item $trace).Length }
  $res.trace = $(if (Test-Path $trace) { Get-Content $trace -Raw } else { '' })
  Step 'task-runs-end-to-end' ($after -gt 0) ('trace bytes=' + $after)
} catch { Step 'task-runs-end-to-end' $false $_.Exception.Message }

# 6. final snapshot
try {
  $b = Get-NetFirewallRule -DisplayName 'RDP-ScannerBlock-*' -ErrorAction SilentlyContinue
  $res.blockRules = @($b | ForEach-Object { $_.DisplayName })
  $c = Get-NetTCPConnection -LocalPort 3389 -State Established -ErrorAction SilentlyContinue | Where-Object { $_.RemoteAddress -notlike '192.168.*' -and $_.RemoteAddress -notlike '127.*' }
  $res.foreignEstablished = ($c | Measure-Object).Count
  Step 'snapshot' $true ('blockRules=' + ($res.blockRules | Measure-Object).Count + ' foreignEst=' + $res.foreignEstablished)
} catch { Step 'snapshot' $false $_.Exception.Message }

$res.finished = (Get-Date).ToString('o')
foreach ($p in @('C:\Windows\Temp\rdp-autoblock-install-result.json', (Join-Path $dir 'install-result.json'))) {
  try { ($res | ConvertTo-Json -Depth 8) | Out-File -FilePath $p -Encoding utf8 } catch {}
}
Write-Host ''
Write-Host '========== RDP AUTOBLOCK INSTALL SUMMARY =========='
Write-Host ('  elevated      : ' + $res.elevated)
Write-Host ('  ok            : ' + $res.ok)
Write-Host ('  blockRules    : ' + ($res.blockRules | Measure-Object).Count)
Write-Host ('  foreignEst3389: ' + $res.foreignEstablished)
Write-Host '==================================================='
Start-Sleep -Seconds 12