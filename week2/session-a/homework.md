# Week 2 - Session A: Homework (Blue Team / Hardening)

**Lab:** DC01 (Windows Server, Domain Controller, corp.lab), Windows workstation,
lab-server (Ubuntu). Hardening means reducing the ways an attacker can get in.

| Control | Asset | Result |
|---|---|---|
| 4.4 Firewall | Windows Server, lab-server | PASS |
| 4.5 Firewall | Workstation | PASS |
| 4.7 Default accounts | Windows Server, workstation | PASS |
| 5.2 Passwords | Windows Server | PASS (password policy) |
| 7.3 Patch management | Windows Server | PASS (configured) |
| 10.1 Anti-malware | Workstation | PASS (signatures old) |

---

## 1. CIS 4.4 - Firewall on lab-server
A firewall controls which network connections are allowed.

**Step 1. Took a snapshot.** Why: to roll back if something breaks.

**Step 2. Checked the state (it was inactive).** Why: to know the starting point.
```bash
sudo ufw status verbose
```
**Step 3. Set default rules.** Why: everything incoming is closed unless I allow it;
the server can still connect out.
```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
```
**Step 4. Allowed SSH only from the lab.** Why: to manage the server remotely,
without exposing SSH to other networks.
```bash
sudo ufw allow from 10.10.10.0/24 to any port 22 proto tcp
```
**Step 5. Enabled and verified.** Why: to apply the rules and prove they work.
```bash
sudo ufw enable
sudo ufw status verbose
systemctl is-enabled ufw   # starts after reboot
sudo ss -tlnp              # which ports are listening
```

## 2. CIS 4.4 and 4.5 - Windows firewall (Server and workstation)
**Step 1. Checked the state.** On the workstation it was enabled, but inbound was
NotConfigured and logging was off.
```powershell
Get-NetFirewallProfile | Select Name,Enabled,DefaultInboundAction,LogBlocked
```
**Step 2. Applied the settings on both machines.** Why: block connections that have
no allow rule, and keep a log of what was blocked, to detect attempts.
```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow -LogBlocked True
```
**Step 3. Verified** with the command from step 1: Enabled True, Block, True.

## 3. CIS 4.7 - Default accounts on Windows Server
Attackers know the names Administrator and Guest and try them first.

**Step 1. Created a new admin.** Why: to have another admin before disabling the old one.
```powershell
$p = Read-Host "Password" -AsSecureString
New-LocalUser -Name "labadmin" -Password $p   # domain account on a DC
```
**Step 2. Gave it admin rights.** Why: it must be able to manage the domain.
```powershell
Add-ADGroupMember "Domain Admins" labadmin
```
**Step 3. Signed in as CORP\labadmin.** Why: to avoid locking myself out.

**Step 4. Disabled the built-in accounts and verified.** Why: known names can no
longer be used to log in.
```powershell
Disable-ADAccount Administrator
Disable-ADAccount Guest
Get-ADUser -Filter * | Select Name,Enabled
```

## 4. CIS 4.7 - Default accounts on workstation
**Step 1. Checked local users.** Administrator and Guest were already disabled,
so no change was needed.
```powershell
Get-LocalUser | Select Name,Enabled
```

## 5. CIS 5.2 - Passwords on Windows Server
Weak and reused passwords are easy to break.

**Step 1.** Opened `gpmc.msc` > corp.lab > Default Domain Policy > Edit.

**Step 2.** Computer Configuration > Policies > Windows Settings > Security
Settings > Account Policies > Password Policy.

**Step 3.** Checked the values, which were already set:
- Length 14: long passwords are harder to guess
- History 24: old passwords cannot be reused
- Complexity enabled: different character types are required

Note: the policy does not check whether existing passwords are unique.

## 6. CIS 7.3 - Automated patching on Windows Server
Updates fix known vulnerabilities.

**Step 1. Set automatic updates.** Why: patches are installed without waiting for a person.
```powershell
$k = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
New-Item -Path $k -Force
Set-ItemProperty $k NoAutoUpdate 0 -Type DWord           # updates on
Set-ItemProperty $k AUOptions 4 -Type DWord              # download and install
Set-ItemProperty $k ScheduledInstallDay 0 -Type DWord    # every day
Set-ItemProperty $k ScheduledInstallTime 3 -Type DWord   # at 03:00
```
**Step 2. Verified.** An actual update download was not tested.
```powershell
Get-ItemProperty $k
```

## 7. CIS 10.1 - Anti-malware on workstation
**Step 1. Checked Defender.** Why: it detects and stops malicious software.
Antivirus and real-time protection are enabled.
```powershell
Get-MpComputerStatus | Select AntivirusEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated
```
**Step 2. Tried to update the signatures.** Why: old signatures miss new malware.
```powershell
Update-MpSignature
```
**Open issue:** signatures are still from 24/09/2019. The update failed without
internet, and after switching to NAT the download did not finish.
