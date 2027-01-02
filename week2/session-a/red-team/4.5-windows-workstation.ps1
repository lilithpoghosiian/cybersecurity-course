#Requires -RunAsAdministrator
param([switch]$Details)
$ErrorActionPreference = 'Stop'
$problems = @()

$type = (Get-CimInstance Win32_OperatingSystem).ProductType
if ($type -ne 1) { Write-Output 'ERROR: this script is for Windows Workstation'; exit 2 }

if ((Get-Service mpssvc).Status -ne 'Running') {
    $problems += 'Windows Firewall service (mpssvc) is not running'
}

foreach ($p in Get-NetFirewallProfile -PolicyStore ActiveStore) {
    if ($p.Enabled -ne 'True')                 { $problems += "$($p.Name): firewall is OFF" }
    if ($p.DefaultInboundAction -eq 'Allow')   { $problems += "$($p.Name): inbound traffic is allowed by default" }
}

if ($problems.Count -eq 0) { Write-Output 'PASS'; exit 0 }
Write-Output 'FAIL'
if ($Details) { $problems | ForEach-Object { Write-Output "  - $_" } }
exit 1
