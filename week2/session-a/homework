# Week 2 - Session A: Homework (Blue Team / Hardening)

## Lab environment
- VirtualBox
- Ubuntu Server (lab-server)
- Windows workstation
- No Domain Controller (I could not set it up)

I took a snapshot of both VMs before making changes, so I could roll back
if something broke.

---

## 1. CIS 4.4 - Firewall on Ubuntu Server

**Purpose:** a firewall decides which connections are allowed.
A server should accept only the connections it really needs.

**Before:** the firewall was inactive.

**What I did:**
```bash
sudo ufw default deny incoming     # block all incoming connections
sudo ufw default allow outgoing    # allow the server to connect out
sudo ufw allow from 10.10.10.0/24 to any port 22 proto tcp   # SSH only from the lab network
sudo ufw enable                    # turn the firewall on
sudo ufw status verbose            # verify
```

**Result:** status active, incoming denied. 

![Ubuntu firewall](ubuntu-firewall.png)

**Open ports check** (`sudo ss -tlnp`):
- Port 22 (SSH): reachable only from the lab network
- 127.0.0.53 and 127.0.0.54, port 53: internal DNS, not reachable from outside

![Ubuntu ports](ubuntu-ports.png)

---

## 2. CIS 4.5 - Firewall on Windows workstation

**Purpose:** block unwanted incoming connections and log what was blocked.

**Before:** the firewall was enabled, but DefaultInboundAction was
NotConfigured and LogBlocked was False.

![Before](windows-firewall-before.png)

**What I did:**
```powershell
Set-NetFirewallProfile -Profile Domain,Public,Private -Enabled True -DefaultInboundAction Block -DefaultOutboundAction Allow -LogBlocked True
```

**After:** Domain, Private and Public are Enabled True, Block, LogBlocked True. PASS

![After](windows-firewall-after.png)

---

## 3. CIS 4.7 - Default accounts

**Purpose:** everyone knows the names Administrator and Guest,
so attackers try them first.

**What I did:** checked the local users with `Get-LocalUser`.

**Result:** Administrator and Guest were already disabled,
so no change was needed. PASS

![Accounts](windows-accounts.png)

---

## 4. CIS 10.1 - Anti-malware

**Purpose:** detect and stop malicious software.

**What I did:** checked Microsoft Defender with `Get-MpComputerStatus`.

**Result:** AntivirusEnabled True, RealTimeProtectionEnabled True. PASS

**Problem:** the virus signatures are from 24/09/2019. `Update-MpSignature`
failed because the VM had no internet connection (no IP from DHCP).

![Antivirus](windows-antivirus.png)

---

## Not done
I did not do 4.4, 4.7, 5.2 and 7.3 for Windows Server,
because I could not set up the Domain Controller.
