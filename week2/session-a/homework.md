# Week 2 - Session A: Homework (Blue Team / Hardening)

## Lab
- VirtualBox
- Windows Server, Domain Controller (DC01, domain corp.lab)
- Windows workstation
- Ubuntu Server (lab-server)

Hardening means reducing the ways an attacker can get into a system.
All commands were run inside the virtual machines.

## Summary
| Control | Asset | Result |
|---|---|---|
| 4.4 Firewall | Windows Server, lab-server | PASS |
| 4.5 Firewall | Windows workstation | PASS |
| 4.7 Default accounts | Windows Server, workstation | PASS |
| 5.2 Passwords | Windows Server | PASS (password policy) |
| 7.3 Patch management | Windows Server | PASS (configured) |
| 10.1 Anti-malware | Windows workstation | PASS (signatures old) |

---

## CIS 4.4 - Firewall on lab-server (Ubuntu)
**Why:** a firewall decides which network connections are allowed. A server
should accept only what it really needs.

**Before:** the firewall (ufw) was inactive.

```bash
sudo ufw default deny incoming     # block all incoming connections
sudo ufw default allow outgoing    # the server can still connect out
sudo ufw allow from 10.10.10.0/24 to any port 22 proto tcp   # SSH from lab only
sudo ufw enable                    # start now and at every boot
sudo ufw status verbose            # verify
```
**After:** status active. The only allowed incoming connection is SSH (remote
management) from the lab network.


## CIS 4.4 - Firewall on Windows Server
**Why:** the Domain Controller holds all accounts, so it is the most valuable target.

```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow -LogBlocked True
```
- `-DefaultInboundAction Block`: incoming traffic without an allow rule is blocked
- `-DefaultOutboundAction Allow`: the server can connect out
- `-LogBlocked True`: blocked connections are recorded

**After:** Domain, Private and Public profiles are Enabled, Block, logging on.
Existing allow rules for domain services stay in place.

## CIS 4.5 - Firewall on Windows workstation
**Why:** a user's computer should not be open to connections from the network.

**Before:** firewall enabled, inbound action NotConfigured, LogBlocked False.

I ran the same command as on the server.

**After:** all three profiles are Enabled, Block, LogBlocked True.

![Workstation firewall](windows-firewall-after.png)

---

## CIS 4.7 - Default accounts on Windows Server
**Why:** every attacker knows the names Administrator and Guest, so they try
them first.

1. Created a new administrator account, labadmin
2. Added it to Domain Admins
3. Logged in with it to make sure it works
4. Only then disabled the built-in accounts

```powershell
Add-ADGroupMember "Domain Admins" labadmin   # give admin rights
Disable-ADAccount Administrator              # disable built-in admin
Disable-ADAccount Guest                      # disable guest
Get-ADUser -Filter * | Select Name,Enabled   # verify
```
**After:** Administrator and Guest are disabled, labadmin is enabled.



## CIS 4.7 - Default accounts on Windows workstation
Checked with `Get-LocalUser`. Administrator and Guest were already disabled,
so no change was needed.

---

## CIS 5.2 - Passwords on Windows Server
**Why:** short or reused passwords are easy to guess.

I checked the Default Domain Policy in Group Policy Management. It was already set:
- Minimum password length: 14 characters
- Password history: the last 24 passwords cannot be reused
- Complexity: enabled (a mix of character types)

Note: the policy applies when a password is set or changed. It does not check
that existing passwords are unique between users.



---

## CIS 7.3 - Automated patch management on Windows Server
**Why:** updates fix known vulnerabilities that attackers use.

```powershell
$k = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU"
New-Item -Path $k -Force
Set-ItemProperty $k NoAutoUpdate 0 -Type DWord           # automatic updates on
Set-ItemProperty $k AUOptions 4 -Type DWord              # download and install
Set-ItemProperty $k ScheduledInstallDay 0 -Type DWord    # every day
Set-ItemProperty $k ScheduledInstallTime 3 -Type DWord   # at 03:00
Get-ItemProperty $k                                      # verify
```
**After:** the setting is in place. I did not test an actual update download.

---

## CIS 10.1 - Anti-malware on Windows workstation
**Why:** anti-malware detects and stops malicious software.

```powershell
Get-MpComputerStatus | Select AntivirusEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated
```
**Result:** Defender and real-time protection are enabled.

**Open issue:** the signatures (the list of known malware) are from 24/09/2019.
The first updates failed because the VM had no internet. After switching the
adapter to NAT, the download still did not finish.
