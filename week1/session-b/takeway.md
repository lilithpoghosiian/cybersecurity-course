# Week 1 - Session B: Takeaway

## 1. Virtualization
Running several virtual computers on one physical computer.
- **Host** - the physical computer
- **Hypervisor** - the software that creates and runs virtual machines (VirtualBox)
- **VM (Guest)** - a virtual computer running on the host

## 2. Domain Controller
A Windows Server that manages the users and computers of a network.
Its layers:
- **Windows Server** - the operating system
- **Services** - Active Directory Domain Services and DNS
- **Forest** - the top level of the Active Directory structure, containing domains

## 3. Simple corporate model
A Domain Controller, servers and user workstations.
Users and devices are managed centrally, from one place.

## 4. Version control
- **Purpose** - keep the history of changes and go back when needed
- **Commit** - a saved set of changes with a short message
- **For beginners** - change a file, commit, write what changed
- It helps to reduce chaos when code is generated with AI

## 5. Small architecture setup
- Domain Controller with a static IP and DNS
- Windows workstation connected to the DC over the network
- Linux server

## 6. Snapshot
A saved state of a virtual machine that can be restored later.
It keeps both:
- **Non-volatile** data - the disk, which stays after power off
- **Volatile** data - the memory (RAM), if the VM was running
