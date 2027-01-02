# Week 2 - Session A: Homework (Blue Team / Hardening)

Lab: DC01 (Windows Server 2019, domain controller, corp.lab), WS01 (Windows 10 workstation), lab-server (Ubuntu). Hardening means reducing the ways an attacker can get in.

In my first version two controls were not complete: updates were only configured, and the antivirus signatures were old. So I removed my settings, started from zero and did all the controls again.

| Control | Machine | Before | After |
|---|---|---|---|
| 4.4 Firewall | lab-server | FAIL | PASS |
| 4.4 Firewall | DC01 | FAIL | PASS |
| 4.5 Firewall | WS01 | FAIL | PASS |
| 4.7 Default accounts | WS01 | FAIL | PASS |
| 4.7 Default accounts | DC01 | FAIL | PASS |
| 5.2 Passwords | DC01 | FAIL | PASS |
| 7.3 Patch management | DC01 | FAIL | PASS |
| 10.1 Anti-malware | WS01 | FAIL | PASS |

## Files I downloaded

| File | Why | Machine |
|---|---|---|
| mpam-fe.exe | New Defender signatures | WS01 |
| windows10.0-kb5143582-x64.msu | Windows security update | DC01 |

Both files are from official Microsoft pages:
- https://www.microsoft.com/en-us/wdsi/defenderupdates
- https://www.catalog.update.microsoft.com

## 0. Preparation
Step 1. I removed my old settings and checked every control. Why: to have a clear starting point.

Step 2. I took a snapshot of each machine. Why: to go back if something breaks.

## 1. CIS 4.4 - Firewall on lab-server
A firewall controls which network connections are allowed.

Step 1. I checked the state. It was inactive.
```bash
sudo ufw status verbose
```

Step 2. I set the default rules. Why: everything incoming is closed unless I allow it, but the server can still connect out.
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
```

Step 3. I allowed SSH only from the lab network. Why: to manage the server remotely without opening SSH to other networks.
```bash
sudo ufw allow from 10.10.10.0/24 to any port 22 proto tcp
```

Step 4. I enabled the firewall and checked it. Why: to apply the rules and prove that they work.
```bash
sudo ufw enable
sudo ufw status verbose
```

Result: Status: active, Default: deny (incoming). PASS.

## 2. CIS 4.4 and 4.5 - Windows firewall on DC01 and WS01
Step 1. I checked the state on both machines. The firewall was off.
```powershell
Get-NetFirewallProfile -PolicyStore ActiveStore | Format-Table Name, Enabled, DefaultInboundAction
```

Step 2. I applied the settings. Why: to block connections that have no allow rule and to keep a log of blocked attempts.
```powershell
Set-NetFirewallProfile -Profile Domain,Private,Public -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow -LogBlocked True
```

Step 3. I repeated the command from step 1. Result: True and Block on all three profiles. PASS.

## 3. CIS 4.7 - Default accounts on WS01
Attackers know the names Administrator and Guest and try them first.

Step 1. I signed in with my own admin account. Why: to keep access after I disable Administrator.

Step 2. I disabled the built-in accounts.
```powershell
Get-LocalUser | Where-Object { $_.SID.Value -match '-50[0134]$' -and $_.Enabled } | Disable-LocalUser
```
The command uses the SID and not the name, because a name can be changed but the end of the SID stays the same. 500 is Administrator and 501 is Guest.

Step 3. I checked again. PASS.

## 4. CIS 10.1 - Anti-malware on WS01
Step 1. I checked Defender. It was on, but the signatures were from 24/09/2019, 2656 days old.
```powershell
Get-MpComputerStatus | Format-List RealTimeProtectionEnabled, AntivirusSignatureAge
```

Step 2. I tried to update the signatures. Why: old signatures miss new malware.
```powershell
Update-MpSignature
```
It gave error 0x8024402c, because the workstation could not reach the update server.

Step 3. I turned on Adapter 2 (NAT) in VirtualBox for a short time. Then I got error 0x80070652, which means that another installation is running.

Step 4. I downloaded the signature file mpam-fe.exe (64-bit) from Microsoft. Why: it has the newest signatures and does not need Windows Update.

Step 5. I ran mpam-fe.exe as administrator. No window opened. This is normal, because it works in the background.

Step 6. I checked the age of the signatures. It changed from 2656 to 0. PASS.
```powershell
(Get-MpComputerStatus).AntivirusSignatureAge
```

Step 7. I turned Adapter 2 off. Why: the lab must not have internet access.

## 5. CIS 5.2 - Passwords on DC01
Weak and reused passwords are easy to break.

Step 1. I checked the policy. The minimum length was 7.
```powershell
Get-ADDefaultDomainPasswordPolicy
```

Step 2. I set a stronger policy.
```powershell
Set-ADDefaultDomainPasswordPolicy -Identity (Get-ADDomain).DNSRoot -MinPasswordLength 14 -PasswordHistoryCount 24 -ComplexityEnabled $true -ReversibleEncryptionEnabled $false
```
- Length 14: long passwords are harder to guess.
- History 24: old passwords cannot be reused.
- Complexity: different character types are required.

Step 3. The final check found one more problem with the labadmin account. I describe it in section 8.

Note: the policy does not check if existing passwords are unique.

## 6. CIS 7.3 - Patch management on DC01
Updates fix known vulnerabilities.

Step 1. I checked the server. The last update was from November 2022 and the build revision was 3650.

Step 2. I set automatic updates. Why: patches are installed without waiting for a person.
```powershell
$k = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
if (-not (Test-Path $k)) { New-Item $k -Force | Out-Null }
Set-ItemProperty $k NoAutoUpdate 0 -Type DWord           # updates on
Set-ItemProperty $k AUOptions 4 -Type DWord              # download and install
Set-ItemProperty $k ScheduledInstallDay 0 -Type DWord    # every day
Set-ItemProperty $k ScheduledInstallTime 3 -Type DWord   # at 03:00
```

Step 3. I downloaded the December 2026 update KB5143582 from the Microsoft Update Catalog and installed it on DC01. The file name says "windows10.0", but this update is also for Windows Server 2019. I used Adapter 2 (NAT) only for the updates and then turned it off.

Step 4. I restarted the server. Why: the build number changes only after a restart.

Step 5. I checked the build revision. It changed from 3650 to 9625. PASS.
```powershell
(Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion").UBR
```

## 7. CIS 4.7 - Default accounts on DC01
I did this control last, because a mistake could lock me out of the server.

Step 1. I checked that labadmin is a domain admin. Why: to have another admin before I disable the old one.
```powershell
Get-ADGroupMember "Domain Admins" | Select-Object Name
```

Step 2. I signed in as CORP\labadmin. Why: to be sure that this account works.

Step 3. I disabled the built-in accounts.
```powershell
$d = (Get-ADDomain).DomainSID.Value
500,501,503,504 | ForEach-Object { Get-ADUser -Filter "SID -eq '$d-$_'" } | Where-Object Enabled | Disable-ADAccount
```

Step 4. I checked again. PASS.

## 8. Final check with the red team scripts
Why: my own commands can miss something, and a second check is better proof.

Step 1. I copied the red-team folder to WS01 and DC01 with VirtualBox (Devices, Drag and Drop, Bidirectional).

Step 2. I opened PowerShell as administrator and went to the folder.
```powershell
cd C:\Users\Admin\Desktop\red-team
```

Step 3. I looked at the code before running it. Why: a check script must only read settings and must not change anything.
```powershell
notepad .\4.5-windows-workstation.ps1
```

Step 4. I ran the scripts on WS01.
```powershell
powershell -ExecutionPolicy Bypass -File .\4.5-windows-workstation.ps1 -Details
powershell -ExecutionPolicy Bypass -File .\4.7-windows-workstation.ps1 -Details
powershell -ExecutionPolicy Bypass -File .\10.1-windows-workstation.ps1 -Details
```
"-ExecutionPolicy Bypass" allows the script only for this one run. "-Details" shows the reason for a FAIL.

Step 5. I ran the server scripts on DC01 as CORP\labadmin.
```powershell
cd C:\Users\labadmin\Desktop\red-team
Get-ChildItem .\*-windows-server.ps1 | ForEach-Object { "== $($_.Name)"; powershell -ExecutionPolicy Bypass -File $_.FullName -Details }
```

Step 6. Two scripts gave FAIL on DC01, so I fixed the problems.

| Script | Reason | What I did |
|---|---|---|
| 4.7 | Administrator was enabled again | Disabled it again |
| 5.2 | labadmin was allowed to have an empty password | Made the password required |

```powershell
Disable-ADAccount "$((Get-ADDomain).DomainSID.Value)-500"
Set-ADUser labadmin -PasswordNotRequired $false
```

Step 7. I ran the scripts again. Result: PASS.

Step 8. On lab-server I used a short check command.
```bash
if sudo ufw status verbose | grep -q "deny (incoming)"; then echo PASS; else echo FAIL; fi
```
Result: PASS.

Step 9. I took new snapshots. Why: to save the final state.

## What changed from my first version

| Control | First version | Now |
|---|---|---|
| 5.2 | Only the policy was checked | Policy and accounts are checked, labadmin is fixed |
| 7.3 | Configured, but not tested | Update is installed |
| 10.1 | Signatures from 2019 | Signatures are up to date |

## What I learned
"Enabled" does not mean "protected". Defender was on, but its signatures were old. Also, one check after hardening is not enough, because the scripts found two problems that I did not see before.

## Limits
The lab has no internet. Updates and antivirus signatures must be added by hand and repeated regularly.
