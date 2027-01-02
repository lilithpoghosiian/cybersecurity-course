#Requires -RunAsAdministrator
param([switch]$Details)
$ErrorActionPreference = 'Stop'
$maxSignatureAge = 7
$problems = @()

$type = (Get-CimInstance Win32_OperatingSystem).ProductType
if ($type -ne 1) { Write-Output 'ERROR: this script is for Windows Workstation'; exit 2 }

$other = @(Get-CimInstance -Namespace root/SecurityCenter2 -ClassName AntiVirusProduct -ErrorAction SilentlyContinue |
    Where-Object {
        $_.displayName -notmatch 'Defender' -and
        ($_.productState -band 0xF000) -eq 0x1000 -and
        ($_.productState -band 0xF0) -eq 0
    })
if ($other.Count -gt 0) {
    Write-Output 'PASS'
    if ($Details) { Write-Output "  - active antivirus: $($other[0].displayName)" }
    exit 0
}

try {
    $mp = Get-MpComputerStatus
    if (-not $mp.AMServiceEnabled)          { $problems += 'Defender service is off' }
    if (-not $mp.AntivirusEnabled)          { $problems += 'Defender antivirus is off' }
    if (-not $mp.RealTimeProtectionEnabled) { $problems += 'real-time protection is off' }
    if ($mp.AntivirusSignatureAge -gt $maxSignatureAge) {
        $problems += "signatures are too old (age in days: $($mp.AntivirusSignatureAge))"
    }
} catch {
    $problems += 'Microsoft Defender is not running and no other antivirus was found'
}

if ($problems.Count -eq 0) { Write-Output 'PASS'; exit 0 }
Write-Output 'FAIL'
if ($Details) { $problems | ForEach-Object { Write-Output "  - $_" } }
exit 1
