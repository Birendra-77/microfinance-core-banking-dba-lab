# Milestone 1: Infrastructure Setup

## Objective
Prepare the Windows 11 host and two Ubuntu Server virtual machines (`mf-db-primary`, `mf-db-replica`) with internet access (NAT) and a private host-only network (192.168.56.0/24).

**Where to run:** Windows PowerShell on the host for steps 1 to 5, then the VM console or SSH for steps 6 to 9.

## Before you start
- Oracle VirtualBox installed, two Ubuntu Server VMs created (about 3 GB RAM each).
- Adapter 1 = NAT, Adapter 2 = Host-only network.
- Replace VM names below with the names shown by `vbm list vms`.

## Step 1: Record the host computer
Evidence of the host specification (Windows 11, 16 GB RAM).

```powershell
systeminfo | Select-String "OS Name","OS Version","Total Physical Memory"
Get-ComputerInfo | Select-Object OsName, CsProcessors, CsTotalPhysicalMemory
Get-PSDrive C | Select-Object Used, Free
```

**Check:** OS name shows Windows 11 and physical memory is about 16 GB.

## Step 2: Check VirtualBox from the command line
Create a short alias for `VBoxManage` and confirm the version.

```powershell
Set-Alias vbm "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
vbm --version
vbm list vms
vbm list runningvms
```

**Check:** Both VMs appear in `list vms`.

## Step 3: Inspect VM resources
Show RAM, CPU and disk allocated to each VM. Repeat for `mf-db-replica`.

```powershell
vbm showvminfo mf-db-primary --machinereadable | Select-String "^memory=","^cpus=","^ostype="
vbm showvminfo mf-db-replica --machinereadable | Select-String "^memory=","^cpus=","^ostype="
vbm list hdds
```

**Check:** `memory=` is about 3072 for each VM.

## Step 4: Inspect the network adapters
Confirm NAT on adapter 1 and host-only on adapter 2, and list the host-only network.

```powershell
vbm showvminfo mf-db-primary --machinereadable | Select-String "^nic1=","^nic2=","^hostonlyadapter2="
vbm showvminfo mf-db-replica --machinereadable | Select-String "^nic1=","^nic2=","^hostonlyadapter2="
vbm list hostonlyifs
Get-NetIPAddress -AddressFamily IPv4 | Where-Object InterfaceAlias -like "*VirtualBox*" | Select-Object InterfaceAlias, IPAddress
```

**Check:** `nic1="nat"`, `nic2="hostonly"` and the host-only adapter is in 192.168.56.0/24.

## Step 5: Start the VMs and snapshot a clean state
Snapshots let you return to this point if a later step goes wrong.

```powershell
vbm startvm mf-db-primary --type headless
vbm startvm mf-db-replica --type headless
vbm list runningvms
vbm snapshot mf-db-primary take "m1-clean-ubuntu"
vbm snapshot mf-db-replica take "m1-clean-ubuntu"
vbm snapshot mf-db-primary list
```

**Check:** Both VMs are listed as running and the snapshot appears in the list. (Start them from the VirtualBox window instead if you prefer a console.)

## Step 6: Identify the operating system inside the VM
Log in on `mf-db-primary` and record the OS, kernel and resources.

```bash
cat /etc/os-release
lsb_release -a
uname -r
hostnamectl
free -h
lscpu | head -n 15
```

**Check:** Ubuntu Server release and kernel are shown; memory is about 3 GB.

## Step 7: Check storage
Show disk layout and free space.

```bash
lsblk
df -h
sudo fdisk -l | head -n 20
```

**Check:** The root filesystem has free space for MySQL data and backups.

## Step 8: Check the network interfaces
Interface 1 (enp0s3) is NAT and interface 2 (enp0s8) is host-only.

```bash
ip -br link
ip -br addr
ip route
resolvectl status | head -n 20
```

**Check:** enp0s3 has a 10.0.2.x address and enp0s8 has 192.168.56.x.

## Step 9: Test internet access through NAT
Needed to install packages in later milestones.

```bash
ping -c 4 google.com
sudo apt update
apt list --upgradable 2>/dev/null | head -n 10
```

**Check:** 4 packets received with 0% loss, and `apt update` finishes without errors.

## Step 10: Test host-to-VM connectivity
From Windows, confirm the host-only network reaches each VM.

```powershell
ping 192.168.56.10
ping 192.168.56.11
Test-NetConnection 192.168.56.10 -Port 22
Test-NetConnection 192.168.56.11 -Port 22
```

**Check:** `TcpTestSucceeded : True` for both.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `01-virtualbox-vm-resources.png` | PowerShell output of step 3 (memory and CPUs of both VMs) |
| `01-virtualbox-network-adapters.png` | Output of step 4 (NAT plus host-only adapters) |
| `01-vm-os-and-resources.png` | Output of step 6 inside the VM |
| `01-ip-br-addr-and-internet-ping.png` | Already captured: interfaces and internet ping |
| `01-host-to-vm-connectivity.png` | Output of step 10 from Windows |

## Notes and common problems
- If `vbm` is not found, check the VirtualBox install path.
- If the host-only adapter has no address, create or enable it in VirtualBox (File, Tools, Network Manager).

## Original screenshots

**`ip -br addr` and `ping -c 4 google.com` on mf-db-primary: NAT interface enp0s3 (10.0.2.15/24) and host-only interface enp0s8 (192.168.56.10/24) are up; internet ping 4/4 received, 0% loss.**

![`ip -br addr` and `ping -c 4 google.com` on mf-db-primary: N](../../screenshots/original/01-ip-br-addr-and-internet-ping.png)

> More original screenshots for this milestone are still to be added.
