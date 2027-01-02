#Requires -RunAsAdministrator
param([switch]$Details)
$ErrorActionPreference = 'Stop'
$maxAgeDays = 35
$problems = @()

$type = (Get-CimInstance Win32_OperatingSystem).ProductType
if ($type -eq 1) { Write-Output 'ERROR: this script is for Windows Server'; exit 2 }

if ((Get-Service wuauserv).StartType -eq 'Disabled') {
    $problems += 'Windows Update service is disabled'
}

$key = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU'
$au  = Get-ItemProperty -Path $key -ErrorAction SilentlyContinue
if ($au.NoAutoUpdate -eq 1) { $problems += 'automatic updates are turned off (NoAutoUpdate = 1)' }
if ($au.AUOptions -ne 4)    { $problems += "automatic install is not configured (AUOptions = '$($au.AUOptions)', must be 4)" }

$last = Get-HotFix | Where-Object { $_.InstalledOn } | Sort-Object InstalledOn | Select-Object -Last 1
if (-not $last) {
    $problems += 'no installed updates found'
} elseif ($last.InstalledOn -lt (Get-Date).AddDays(-$maxAgeDays)) {
    $problems += "last update $($last.HotFixID) was installed on $($last.InstalledOn.ToString('yyyy-MM-dd')), more than $maxAgeDays days ago"
}

if ($problems.Count -eq 0) { Write-Output 'PASS'; exit 0 }
Write-Output 'FAIL'
if ($Details) { $problems | ForEach-Object { Write-Output "  - $_" } }
exit 1
