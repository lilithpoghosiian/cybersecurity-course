#Requires -RunAsAdministrator
param([switch]$Details)
$ErrorActionPreference = 'Stop'

$type = (Get-CimInstance Win32_OperatingSystem).ProductType
if ($type -eq 1) { Write-Output 'ERROR: this script is for Windows Server'; exit 2 }

if ($type -eq 2) {
    $domainSid = (Get-ADDomain).DomainSID.Value
    $builtIn = foreach ($rid in 500, 501, 503, 504) {
        $sid = "$domainSid-$rid"
        Get-ADUser -Filter "SID -eq '$sid'"
    }
} else {
    $builtIn = Get-LocalUser | Where-Object { $_.SID.Value -match '-50[0134]$' }
}

$enabled = @($builtIn | Where-Object { $_.Enabled })

if ($enabled.Count -eq 0) { Write-Output 'PASS'; exit 0 }
Write-Output 'FAIL'
if ($Details) { $enabled | ForEach-Object { Write-Output "  - default account is enabled: $($_.Name) ($($_.SID))" } }
exit 1
