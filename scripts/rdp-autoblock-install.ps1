# rdp-autoblock-install.ps1 - install the RDP scanner autoblock as a hidden SYSTEM scheduled task.
# Run ELEVATED (administrator). Writes install-result.json for verification.

$ErrorActionPreference = 'Continue'
$dir = 'C:\ProgramData\OpenClawRdpGuard'
$res = [ordered]@{ started = (Get-Date).ToString('o'); elevated = $false; ok = $true; steps = @() }
function Step($name, $ok, $detail) {
  $script:res.steps += [ordered]@{ name = $name; ok = [bool]$ok; detail = [string]$detail }
  if (-not $ok) { $script:res.ok = $false }
}

try { $res.elevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) } catch {}
Step 'is-admin' $res.elevated ('elevated=' + $res.elevated)

if (-not $res.elevated) {
  Step 'fatal' $false 'not elevated - aborting'
  try { ($res | ConvertTo-Json -Depth 6) | Out-File -FilePath 'C:\Windows\Temp\rdp-autoblock-install-result.json' -Encoding utf8 } catch {}
  try { ($res | ConvertTo-Json -Depth 6) | Out-File -FilePath (Join-Path $env:TEMP 'rdp-autoblock-install-result.json') -Encoding utf8 } catch {}
  exit 1
}

# 1. install dir + script
try { if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null } } catch {}
Step 'mkdir' (Test-Path $dir) $dir
$srcCandidates = @('C:\Windows\Temp\rdp-scanner-autoblock.ps1', '.\rdp-scanner-autoblock.ps1')
$dst = Join-Path $dir 'rdp-scanner-autoblock.ps1'
$copied = $false
foreach ($s in $srcCandidates) {
  if (Test-Path $s) { try { Copy-Item $s $dst -Force; $copied = $true; break } catch {} }
}
Step 'copy-script' $copied $dst

# 2. scheduled tasks: at startup + every 5 minutes, SYSTEM, hidden window
$act = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -NonInteractive -WindowStyle Hidden -ExecutionPolicy Bypass -File "' + $dst + '" -Apply')
$prin = New-ScheduledTaskPrincipal -UserId 'SYSTEM' -LogonType ServiceAccount -RunLevel Highest
$set = New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -StartWhenAvailable -MultipleInstances IgnoreNew -ExecutionTimeLimit (New-TimeSpan -Minutes 5) -Hidden

try {
  $trg = New-ScheduledTaskTrigger -AtStartup
  Register-ScheduledTask -TaskName 'OpenClaw RDP Autoblock (Startup)' -Action $act -Trigger $trg -Principal $prin -Settings $set -Force | Out-Null
  Step 'task-startup' $true ('OpenClaw RDP Autoblock (Startup)')
} catch { Step 'task-startup' $false $_.Exception.Message }

try {
  $trg2 = New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(1) -RepetitionInterval (New-TimeSpan -Minutes 5) -RepetitionDuration (New-TimeSpan -Days 3650)
  Register-ScheduledTask -TaskName 'OpenClaw RDP Autoblock (Every 5m)' -Action $act -Trigger $trg2 -Principal $prin -Settings $set -Force | Out-Null
  Step 'task-every5m' $true ('OpenClaw RDP Autoblock (Every 5m)')
} catch { Step 'task-every5m' $false $_.Exception.Message }

# 3. enlarge RDP event logs (1MB -> 32MB) so future floods are auditable
foreach ($l in @('Microsoft-Windows-RemoteDesktopServices-RdpCoreTS/Operational','Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational','Microsoft-Windows-TerminalServices-LocalSessionManager/Operational')) {
  try {
    wevtutil sl $l /ms:33554432 | Out-Null
    $sz = (Get-WinEvent -ListLog $l).MaximumSizeInBytes
    Step ('logsize ' + $l) ($sz -ge 33554432) ([Math]::Round($sz/1MB,2).ToString() + ' MB')
  } catch { Step ('logsize ' + $l) $false $_.Exception.Message }
}

# 4. run once now so it takes effect immediately
try {
  $out = & powershell.exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $dst -Apply 2>&1 | Out-String
  $res.firstRun = $out
  Step 'first-run' ($LASTEXITCODE -eq 0) ('exit=' + $LASTEXITCODE)
} catch { Step 'first-run' $false $_.Exception.Message }

# 5. verify
try {
  $t = Get-ScheduledTask -TaskName 'OpenClaw RDP Autoblock*' -ErrorAction SilentlyContinue
  $res.tasks = @($t | ForEach-Object { $_.TaskName + ' state=' + $_.State })
  $b = Get-NetFirewallRule -DisplayName 'RDP-ScannerBlock-*' -ErrorAction SilentlyContinue
  $res.blockRules = @($b | ForEach-Object { $_.DisplayName })
  $res.foreignEstablished = (Get-NetTCPConnection -LocalPort 3389 -State Established -ErrorAction SilentlyContinue | Where-Object { $_.RemoteAddress -notlike '192.168.*' -and $_.RemoteAddress -notlike '127.*' } | Measure-Object).Count
  Step 'verify' $true ('tasks=' + $res.tasks.Count + ' blockRules=' + $res.blockRules.Count + ' foreignEst=' + $res.foreignEstablished)
} catch { Step 'verify' $false $_.Exception.Message }

$res.finished = (Get-Date).ToString('o')
try { ($res | ConvertTo-Json -Depth 8) | Out-File -FilePath (Join-Path $dir 'install-result.json') -Encoding utf8 } catch {}
try { ($res | ConvertTo-Json -Depth 8) | Out-File -FilePath 'C:\Windows\Temp\rdp-autoblock-install-result.json' -Encoding utf8 } catch {}
try { ($res | ConvertTo-Json -Depth 8) | Out-File -FilePath (Join-Path $env:TEMP 'rdp-autoblock-install-result.json') -Encoding utf8 } catch {}
Write-Host ('INSTALL DONE ok=' + $res.ok)