# Troubleshooting: Domain Controller setup


| # | Problem | Cause / evidence | Solution |
|---|---|---|---|
| 1 | VM aborts on restart | "memory could not be written" | 1 CPU (workaround) |
| 2 | VM very slow with 2 CPUs | Hyper-V conflict (NEM) | 1 CPU (workaround) |
| 3 | iPXE screen | VM booted from the network | Re-attach ISO, fix boot order |

## Log evidence (VBox.log)
I checked the VirtualBox log to see whether the problem is related to Hyper-V.
```
# VirtualBox could not use the CPU virtualization (VT-x) directly,
# so it switched to the Windows hypervisor (NEM)
HM: HMR3Init: Attempting fall back to NEM: VT-x is not available

# Because of that the VM runs in a very slow mode
NEM: NEMR3Init: Snail execution mode is active!
```
This explains the slowness and is a likely cause of the aborts.

## Problems 1 and 2: aborts and slowness
**Solution** (VM powered off): set the VM to 1 CPU.
```powershell
# Save the path of the VirtualBox command-line tool in a variable
$vbox = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"

# Show all VMs and their names
& $vbox list vms

# Change the DC VM to use 1 CPU
& $vbox modifyvm "DC01" --cpus 1

# Check that the number of CPUs is now 1
& $vbox showvminfo "DC01" | Select-String "Number of CPUs"

# Start the VM
& $vbox startvm "DC01"
```

## Problem 3: iPXE network boot
The VM tried to boot from the network instead of the installer.

**Solution** (VM powered off): remove the ISO, attach it
again and change the boot order.
```powershell
# Path of the Windows Server ISO
$iso = "$env:USERPROFILE\OneDrive\Desktop\Cyber_Session B\17763.3650.221105-1748.rs5_release_svc_refresh_SERVER_EVAL_x64FRE_en-us.iso"

# Show the storage controllers and the boot order of the VM
& $vbox showvminfo "DC01" | Select-String "SATA","IDE","Boot"

# Remove the ISO: the DVD drive stays, but it is empty
# port 0 is the hard disk, port 1 is the DVD drive
& $vbox storageattach "DC01" --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium emptydrive

# Attach the ISO again
& $vbox storageattach "DC01" --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium $iso

# Boot order: 1) DVD/ISO, 2) hard disk, nothing from the network
& $vbox modifyvm "DC01" --boot1 dvd --boot2 disk --boot3 none --boot4 none
```
