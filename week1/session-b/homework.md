# Week 1 - Session B: Homework (Lab Setup)

**Goal:** build a small corporate network in VirtualBox to practise security.

| Machine | Role | RAM | CPU | Disk | Lab IP | 
|---|---|---|---|---|---|
| DC01 | Windows Server, Domain Controller, DNS | 4096 MB | 1 | 60 GB | 10.10.10.10 |
| Workstation | Windows client | 3072 MB | 2 | 50 GB | 10.10.10.20 |
| lab-server | Ubuntu Server | 2048 MB | 2 | 80 GB | 10.10.10.30 |

---

## 1. Windows workstation

**Step 1.** Created the VM in VirtualBox with an internal network adapter.
Why: the lab stays isolated from other networks.

**Step 2.** Installed Windows and set the account password.

**Step 3.** Set a static IP and used the DC as DNS server.
Why: the computer finds the domain through the DC's DNS.
```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" `
 -IPAddress 10.10.10.20 -PrefixLength 24
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" `
 -ServerAddresses 10.10.10.10
```
**Step 4.** Checked that DC01 is visible.
```powershell
Resolve-DnsName -Name corp.lab -Type SRV
Test-NetConnection 10.10.10.10 -Port 389
```

## 2. Linux server

**Step 1.** Created the VM with two adapters: internal (lab) and NAT (internet).

**Step 2.** Installed Ubuntu Server and OpenSSH.
Why: SSH allows managing the server remotely.

**Step 3.** Opened a new netplan file.
```bash
sudo nano /etc/netplan/mynewconfig.yaml
```
**Step 4.** Added the configuration, then saved (Ctrl+X, Y, Enter).
Why: the server should always have the same lab address.
```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      dhcp4: false
      addresses: [10.10.10.30/24]
    enp0s8:
      dhcp4: true
```
**Step 5.** Applied and verified.
```bash
sudo netplan apply
ip -brief address
```

## 3. Windows Server and Domain Controller

**Step 1.** Installed Windows Server, set the password and renamed the server.
```powershell
Rename-Computer -NewName "DC01" -Restart
```
**Step 2.** Set a static IP. Why: clients must always reach the DC.
```powershell
New-NetIPAddress -InterfaceAlias "Ethernet" `
 -IPAddress 10.10.10.10 -PrefixLength 24 -DefaultGateway 10.10.10.1
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" `
 -ServerAddresses 127.0.0.1
```
**Step 3.** Installed Active Directory Domain Services.
```powershell
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools
```
**Step 4.** Created the domain. Why: to manage users and computers centrally.
```powershell
Install-ADDSForest `
 -DomainName "corp.lab" `
 -DomainNetbiosName "CORP" `
 -InstallDns `
 -Force
```
**Step 5.** Checked the services.
```powershell
Get-ADDomain | Select-Object DNSRoot, NetBIOSName, DomainMode
Get-Service NTDS, DNS, Netlogon | Select-Object Name, Status
```
**Step 6.** Created fictional company users and groups.
Why: to simulate a real organization with departments.
The password below is an example, not a real one.
```powershell
$ou = "OU=CorpUsers,DC=corp,DC=lab"
New-ADOrganizationalUnit -Name "CorpUsers" -Path "DC=corp,DC=lab"
"Finance","IT","Sales","HR" | ForEach-Object {
 New-ADGroup -Name $_ -GroupScope Global -Path $ou
}
$people = @(
 @{N="a.hakobyan"; F="Anna"; L="Hakobyan"; D="Finance"},
 @{N="d.grigoryan";F="Davit"; L="Grigoryan";D="Finance"},
 @{N="s.petrosyan";F="Suren"; L="Petrosyan";D="IT"},
 @{N="m.avetisyan";F="Mariam"; L="Avetisyan";D="IT"},
 @{N="k.sargsyan"; F="Karen"; L="Sargsyan"; D="Sales"},
 @{N="n.harutyunyan";F="Nare"; L="Harutyunyan";D="Sales"},
 @{N="v.manukyan"; F="Vahe"; L="Manukyan"; D="Sales"},
 @{N="l.khachatryan";F="Lilit";L="Khachatryan";D="HR"},
 @{N="g.mkrtchyan";F="Gevorg"; L="Mkrtchyan"; D="HR"},
 @{N="svc-backup"; F="Service";L="Backup"; D="IT"}
)
foreach ($p in $people) {
 New-ADUser -Name $p.N -GivenName $p.F -Surname $p.L `
 -SamAccountName $p.N -UserPrincipalName "$($p.N)@corp.lab" `
 -Path $ou -Department $p.D `
 -AccountPassword (ConvertTo-SecureString "Ex4mple-Pass!2026" -AsPlainText -Force) `
 -Enabled $true
 Add-ADGroupMember -Identity $p.D -Members $p.N
}
```

## 4. GitHub
Created this repository with the homework and takeaways of each session.
Why: version control keeps the history of the work.

## 5. Risk list
Likelihood 1-3, Impact 1-4, Score = Likelihood x Impact.

| # | Risk | Likelihood | Impact | Score | Treatment |
|---|---|---|---|---|---|
| 1 | All lab users share the same initial password | 3 | 3 | 9 | Reduce: unique passwords, change at next logon |
| 2 | Outdated antivirus signatures on the workstation | 3 | 3 | 9 | Reduce: update signatures |
| 3 | Only one Domain Controller | 2 | 4 | 8 | Reduce: backups, a second DC |
