#Requires -RunAsAdministrator
param([switch]$Details)
$ErrorActionPreference = 'Stop'
$problems = @()

$type = (Get-CimInstance Win32_OperatingSystem).ProductType
if ($type -eq 1) { Write-Output 'ERROR: this script is for Windows Server'; exit 2 }

if ($type -eq 2) {
    $policy     = Get-ADDefaultDomainPasswordPolicy
    $minLength  = $policy.MinPasswordLength
    $history    = $policy.PasswordHistoryCount
    $complexity = $policy.ComplexityEnabled
    $noPassword = @(Get-ADUser -Filter 'Enabled -eq $true -and PasswordNotRequired -eq $true')
} else {
    $file = Join-Path $env:TEMP 'cis52-policy.inf'
    secedit /export /cfg $file /areas SECURITYPOLICY | Out-Null
    $policy = @{}
    Get-Content $file | ForEach-Object {
        if ($_ -match '^\s*(\w+)\s*=\s*(\d+)\s*$') { $policy[$Matches[1]] = [int]$Matches[2] }
    }
    Remove-Item $file
    $minLength  = $policy['MinimumPasswordLength']
    $history    = $policy['PasswordHistorySize']
    $complexity = ($policy['PasswordComplexity'] -eq 1)
    $noPassword = @(Get-LocalUser | Where-Object { $_.Enabled -and -not $_.PasswordRequired })
}

if ($minLength -lt 14) { $problems += "minimum password length is $minLength, must be 14 or more" }
if ($history -lt 24)   { $problems += "password history is $history, must be 24" }
if (-not $complexity)  { $problems += 'password complexity is disabled' }
foreach ($u in $noPassword) { $problems += "account may have an empty password: $($u.Name)" }

if ($problems.Count -eq 0) { Write-Output 'PASS'; exit 0 }
Write-Output 'FAIL'
if ($Details) { $problems | ForEach-Object { Write-Output "  - $_" } }
exit 1
