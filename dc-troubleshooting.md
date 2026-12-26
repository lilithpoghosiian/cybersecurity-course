# How I solved my Domain Controller problem

I could not install Windows Server for my Domain Controller for several days.
Here is what happened and how I solved it.

## What went wrong
1. The VM crashed on restart with "memory could not be written".
2. With 2 CPUs it sometimes worked, but it was very slow.
3. Sometimes I only saw the iPXE screen: the VM was trying to boot from the network.

## What I found in the log
I opened VBox.log to check whether the problem was related to Hyper-V.
```
HM: HMR3Init: Attempting fall back to NEM: VT-x is not available
NEM: NEMR3Init: Snail execution mode is active!
```
This means VirtualBox could not use VT-x directly. It was running through
the Windows hypervisor, in a slow mode. I think this also caused the crashes.

## How I fixed the crashes and slowness
I gave the VM 1 CPU. These are the PowerShell commands:
```powershell
# the VirtualBox command tool
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
# list my VMs
& $vbox list vms
# give DC01 one CPU (the VM must be off)
& $vbox modifyvm "DC01" --cpus 1
# check the change
& $vbox showvminfo "DC01" | Select-String "Number of CPUs"
# start the VM
& $vbox startvm "DC01"
```

## How I fixed the iPXE screen
I removed the ISO, added it again and changed the boot order.
The same steps can be done with PowerShell:
```powershell
# the Windows Server ISO
$iso = "$env:USERPROFILE\OneDrive\Desktop\Cyber_Session B\17763.3650.221105-1748.rs5_release_svc_refresh_SERVER_EVAL_x64FRE_en-us.iso"
# remove the ISO
& $vbox storageattach "DC01" --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium emptydrive
# add it again
& $vbox storageattach "DC01" --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $iso
# boot from the ISO first, then from the disk, not from the network
& $vbox modifyvm "DC01" --boot1 dvd --boot2 disk --boot3 none --boot4 none
```
