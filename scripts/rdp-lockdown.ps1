# rdp-lockdown.ps1 - RDP exposure lockdown (Windows, needs elevated PowerShell)
# Usage:
#   powershell -ExecutionPolicy Bypass -File rdp-lockdown.ps1            # DRY RUN
#   powershell -ExecutionPolicy Bypass -File rdp-lockdown.ps1 -Apply     # execute
#   powershell -ExecutionPolicy Bypass -File rdp-lockdown.ps1 -Rollback   # back to Any
#
# Background (measured 2026-12-15): RDP listener holds 27~32 concurrent connections,
#   public scanners hit it at ~493 conn/min, Windows RDP default MaxConnections = 35,
#   so legitimate users get refused with a connection-count-limit error.
#
# This script only touches Windows Firewall RDP inbound rules + event log sizes.

param(
  [switch]$Apply,
  [switch]$Rollback,
  [string[]]$Allow = @('192.168.31.0/24','100.64.0.0/10')
)

$ErrorActionPreference = 'Stop'
function Log($m) { Write-Host $m }

$rules = Get-NetFirewallRule -Enabled True -Direction Inbound | Where-Object {
  $pf = $_ | Get-NetFirewallPortFilter
  $pf.LocalPort -match '3389'
}

Log '=== target rules ==='
foreach ($r in $rules) {
  $af = $r | Get-NetFirewallAddressFilter
  $pf = $r | Get-NetFirewallPortFilter
  Log ('  ' + $r.DisplayName + ' | port=' + $pf.LocalPort + ' | remote=' + ($af.RemoteAddress -join ',') + ' | action=' + $r.Action)
}
if (-not $rules) { Log '  (no RDP inbound rule found)'; exit 1 }

if ($Rollback) {
  Log '=== ROLLBACK to Any ==='
  foreach ($r in $rules) {
    if ($Apply) { Set-NetFirewallRule -Name $r.Name -RemoteAddress Any; Log ('  applied: ' + $r.Name) }
    else { Log ('  would set ' + $r.Name + ' -> Any') }
  }
  exit 0
}

Log ('=== target allowlist: ' + ($Allow -join ',') + ' ===')
Log '    192.168.31.0/24 = your LAN (keeps LAN + router hairpin working)'
Log '    100.64.0.0/10  = Tailscale tailnet (install+login Tailscale on Windows first)'
Log '    without tailnet, phone-over-4G direct RDP will be blocked'

foreach ($r in $rules) {
  if ($Apply) {
    Set-NetFirewallRule -Name $r.Name -RemoteAddress $Allow -Enabled True
    Log ('  applied: ' + $r.Name + ' -> ' + ($Allow -join ','))
  } else {
    Log ('  would set ' + $r.Name + ' -> ' + ($Allow -join ','))
  }
}

Log '=== event log capacity (currently 1MB, scanner flood rotates it in ~4 min) ==='
$logs = @(
  'Microsoft-Windows-RemoteDesktopServices-RdpCoreTS/Operational',
  'Microsoft-Windows-TerminalServices-RemoteConnectionManager/Operational',
  'Microsoft-Windows-TerminalServices-LocalSessionManager/Operational')
foreach ($l in $logs) {
  $sz = (Get-WinEvent -ListLog $l).MaximumSizeInBytes
  Log ('  ' + $l + ' = ' + [Math]::Round($sz/1MB,2) + ' MB')
  if ($Apply) {
    wevtutil sl $l /ms:33554432 | Out-Null
    $sz2 = (Get-WinEvent -ListLog $l).MaximumSizeInBytes
    Log ('    -> ' + [Math]::Round($sz2/1MB,2) + ' MB')
  } else {
    Log '    would set 32 MB'
  }
}

Log '=== verify ==='
Log '  1) run this script with -Apply in an elevated PowerShell'
Log '  2) remove the 3389 port-forward in the Xiaomi router app / airport panel (real root cause)'
Log '  3) from phone on 4G, mstsc to 199.127.152.94 must fail; LAN 192.168.31.201 must still work'
Log '  4) check netstat -ano | findstr :3389 for remaining foreign peers'