# rdp-scanner-autoblock.ps1 - auto block RDP scanner sources (Windows, needs admin)
#
# Purpose: keep public RDP reachable for you, but stop the scanner flood from
#   occupying the RDP connection table (Windows default MaxConnections = 35).
#   The 2026-12-15 measurement showed 27~33 concurrent foreign connections
#   with peak exactly 35, which is what locked the owner out.
#
# Logic:
#   candidates = client addresses in RdpCoreTS Event 140 over the last N minutes
#   knownGood  = source addresses of real session logons (LSM Event 21 / 25, 30 days)
#   block      = candidates seen >= Threshold times AND not in knownGood AND public IP
#   cleanup    = drop block rules whose IP has not been seen for BlockHours
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File rdp-scanner-autoblock.ps1            # DRY RUN
#   powershell -ExecutionPolicy Bypass -File rdp-scanner-autoblock.ps1 -Apply     # execute
#
# Suggested schedule: every 5 minutes, as SYSTEM (so it can write firewall rules).

param(
  [int]$WindowMinutes = 5,
  [int]$Threshold = 5,
  [int]$BlockHours = 2,
  [switch]$Apply,
  [string[]]$ExtraAllow = @()
)

$ErrorActionPreference = 'Stop'
function Log($m) {
  $line = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss') + ' | ' + $m
  Write-Host $line
  try { Add-Content -Path $script:logFile -Value $line } catch {}
}

$dir = Join-Path $env:ProgramData 'OpenClawRdpGuard'
try { if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null } } catch { $dir = Join-Path $env:TEMP 'OpenClawRdpGuard' }
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
$script:logFile = Join-Path $dir 'guard.log'
$stateFile = Join-Path $dir 'blocked.json'

function Is-PublicIP([string]$ip) {
  if (-not $ip) { return $false }
  if ($ip -like '192.168.*' -or $ip -like '10.*' -or $ip -like '127.*' -or $ip -like '169.254.*') { return $false }
  if ($ip -like '172.16.*' -or $ip -like '172.17.*' -or $ip -like '172.18.*' -or $ip -like '172.19.*' -or $ip -like '172.2*' -or $ip -like '172.30.*' -or $ip -like '172.31.*') { return $false }
  if ($ip -like '100.64.*' -or $ip -like '198.18.*' -or $ip -like '::1') { return $false }
  return $true
}

Log ('window=' + $WindowMinutes + 'min threshold=' + $Threshold + ' apply=' + $Apply)

Log 'collecting candidates from RdpCoreTS Event 140...'
$cand = @{}
try {
  $since = (Get-Date).AddMinutes(-1 * $WindowMinutes)
  $ev = Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-RemoteDesktopServices-RdpCoreTS/Operational'; Id=140; StartTime=$since} -MaxEvents 4000
  foreach ($x in $ev) {
    $ip = [string]$x.Properties[0].Value
    if (Is-PublicIP $ip) {
      if (-not $cand.ContainsKey($ip)) { $cand[$ip] = @(0, (Get-Date)) }
      $cand[$ip][0] = $cand[$ip][0] + 1
      $cand[$ip][1] = (Get-Date)
    }
  }
  Log ('  candidates=' + $cand.Count + ' events=' + $ev.Count)
} catch { Log ('  candidate collect failed: ' + $_.Exception.Message) }

Log 'collecting known-good addresses from LocalSessionManager Event 21/25 (30 days)...'
$good = @{}
try {
  $since2 = (Get-Date).AddDays(-30)
  $ev2 = Get-WinEvent -FilterHashtable @{LogName='Microsoft-Windows-TerminalServices-LocalSessionManager/Operational'; Id=21,25; StartTime=$since2} -MaxEvents 3000
  foreach ($x in $ev2) {
    $vals = @(); foreach ($p in $x.Properties) { $vals += [string]$p.Value }
    $src = $vals[$vals.Count - 1]
    if (Is-PublicIP $src) { $good[$src] = $true; Log ('  known-good: ' + $src) }
  }
} catch { Log ('  known-good collect failed: ' + $_.Exception.Message) }
foreach ($a in $ExtraAllow) { $good[$a] = $true }

$block = @{}
foreach ($ip in $cand.Keys) {
  $n = $cand[$ip][0]
  if ($n -ge $Threshold -and -not $good.ContainsKey($ip)) {
    $block[$ip] = $cand[$ip][1]
  }
}
Log ('  would-block/target list = ' + $block.Count + ': ' + (($block.Keys | Sort-Object) -join ', '))

Log 'reconciling firewall block rules...'
$prefix = 'RDP-ScannerBlock-'
$existing = @{}
try {
  Get-NetFirewallRule -DisplayName ($prefix + '*') -ErrorAction SilentlyContinue | ForEach-Object {
    $ip = $_.DisplayName.Substring($prefix.Length)
    $existing[$ip] = $_
  }
} catch { Log ('  rule enumerate failed: ' + $_.Exception.Message) }
Log ('  existing block rules = ' + $existing.Count)

foreach ($ip in $block.Keys) {
  if (-not $existing.ContainsKey($ip)) {
    if ($Apply) {
      New-NetFirewallRule -DisplayName ($prefix + $ip) -Direction Inbound -Action Block -RemoteAddress $ip -Profile Any -Enabled True | Out-Null
      Log ('  blocked: ' + $ip + ' (hits=' + $cand[$ip][0] + ')')
    } else {
      Log ('  would block: ' + $ip + ' (hits=' + $cand[$ip][0] + ')')
    }
  }
}

foreach ($ip in $existing.Keys) {
  if (-not $block.ContainsKey($ip)) {
    $age = (Get-Date) - $cand[$ip][1]
    if (-not $cand.ContainsKey($ip) -or $age.TotalHours -gt $BlockHours) {
      if ($Apply) { Remove-NetFirewallRule -DisplayName ($prefix + $ip) -ErrorAction SilentlyContinue; Log ('  unblocked (stale): ' + $ip) }
      else { Log ('  would unblock (stale): ' + $ip) }
    }
  }
}

Log ('done. concurrent foreign connections now: ')
try {
  $c = (Get-NetTCPConnection -LocalPort 3389 -State Established -ErrorAction SilentlyContinue | Where-Object { $_.RemoteAddress -notlike '192.168.*' -and $_.RemoteAddress -notlike '127.*' })
  Log ('  foreign established = ' + ($c | Measure-Object).Count)
} catch {}