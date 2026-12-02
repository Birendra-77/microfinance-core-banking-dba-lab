# Milestone 2: Ubuntu Server Administration

## Objective
Set the hostnames, give the host-only adapter a static IP, enable key-based SSH from Windows PowerShell, and practise basic Linux administration (users, permissions, services, logs, time).

**Where to run:** Run in an SSH session on each VM unless a step says PowerShell. IPs: primary 192.168.56.10, replica 192.168.56.11.

## Before you start
- Milestone 1 finished and both VMs reachable on the host-only network.
- If you cloned the replica from the primary, do steps 1 to 3 on the clone before anything else.

## Step 1: Set and verify the hostname
Replica shown; use `mf-db-primary` on the primary.

```bash
hostname
sudo hostnamectl set-hostname mf-db-replica
hostnamectl
```

**Check:** The new name appears. Log out and back in to see it in the prompt.

## Step 2: Make the name resolvable
Add both servers to `/etc/hosts` on both VMs.

```bash
sudo cp /etc/hosts /etc/hosts.bak
echo "192.168.56.10 mf-db-primary" | sudo tee -a /etc/hosts
echo "192.168.56.11 mf-db-replica" | sudo tee -a /etc/hosts
getent hosts mf-db-primary mf-db-replica
```

**Check:** Both names resolve to the right addresses.

## Step 3: Give a cloned VM a new machine ID
Only needed if the replica was cloned from the primary; duplicate IDs cause network and DHCP problems.

```bash
cat /etc/machine-id
sudo rm /etc/machine-id
sudo systemd-machine-id-setup
cat /etc/machine-id
```

**Check:** The machine ID differs from the primary's. Skip this step if the VM was installed separately.

## Step 4: Configure the static host-only address
Back up the netplan file, edit the `enp0s8` address (`.10` or `.11`), test, then apply.

```bash
sudo cp /etc/netplan/00-installer-config.yaml /etc/netplan/00-installer-config.yaml.bak
sudo cat /etc/netplan/00-installer-config.yaml
sudo nano /etc/netplan/00-installer-config.yaml
sudo netplan try
sudo netplan apply
```

**Check:** `netplan try` is accepted without losing the SSH session. See `server-config/networking/` for the layout.

## Step 5: Verify the network
Confirm the addresses, routes and peer connectivity.

```bash
ip -br addr
ip route
ping -c 4 192.168.56.10
ping -c 4 192.168.56.11
ping -c 4 google.com
```

**Check:** Each ping shows 0% loss.

## Step 6: Check the SSH service
Ubuntu starts SSH through a socket unit.

```bash
sudo systemctl status ssh.socket
sudo systemctl status ssh
sudo ss -tlnp | grep ':22'
sudo journalctl -u ssh --no-pager -n 20
```

**Check:** SSH listens on port 22.

## Step 7: Connect by SSH from Windows
Run in PowerShell on the host.

```powershell
ssh birendra@192.168.56.10
ssh birendra@192.168.56.11
```

**Check:** You get a shell with the correct host name in the prompt.

## Step 8: Set up key-based login from Windows
Create a key once, then copy the public key to each server.

```powershell
ssh-keygen -t ed25519 -C "birendra-lab"
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh birendra@192.168.56.10 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
type $env:USERPROFILE\.ssh\id_ed25519.pub | ssh birendra@192.168.56.11 "mkdir -p ~/.ssh && chmod 700 ~/.ssh && cat >> ~/.ssh/authorized_keys && chmod 600 ~/.ssh/authorized_keys"
ssh birendra@192.168.56.10 "hostname"
```

**Check:** The last command prints the host name without asking for a password.

## Step 9: Review the SSH daemon settings
Read the active configuration; do not disable password login until key login works on both servers.

```bash
sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication)'
ls -ld ~/.ssh
ls -l ~/.ssh/authorized_keys
```

**Check:** `permitrootlogin` is not `yes`, `pubkeyauthentication yes`.

## Step 10: Practise user and group administration
Create a test user and inspect accounts; this does not affect MySQL.

```bash
id
whoami
sudo adduser --disabled-password --gecos "" labtest
id labtest
sudo usermod -aG sudo labtest
groups labtest
sudo chage -l labtest
```

**Check:** `labtest` exists and belongs to the `sudo` group.

## Step 11: Practise permissions
Show ownership and permission changes.

```bash
mkdir -p ~/permtest && cd ~/permtest
touch note.txt
ls -l note.txt
chmod 600 note.txt
ls -l note.txt
sudo chown labtest:labtest note.txt
ls -l note.txt
cd ~ && rm -r ~/permtest
```

**Check:** The mode changes from `-rw-r--r--` to `-rw-------` and the owner changes to `labtest`.

## Step 12: Remove the test user
Leave the server clean.

```bash
sudo deluser --remove-home labtest
getent passwd labtest
```

**Check:** `getent` prints nothing.

## Step 13: Manage services and view logs
Basic service control and log reading.

```bash
systemctl list-units --type=service --state=running | head -n 15
sudo journalctl -p err -b --no-pager | tail -n 10
last -n 5
w
```

**Check:** Service list and your login history are shown.

## Step 14: Update the system
Apply security updates.

```bash
sudo apt update
sudo apt upgrade -y
sudo reboot
```

**Check:** After the reboot, SSH back in and run `uptime`.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `02-hostname-change-ssh-socket.png` | Already captured: hostname change and `ssh.socket` |
| `02-netplan-host-only-static-ip.png` | Already captured: netplan with the static address |
| `02-ping-192-168-56-10-from-vm.png` | Already captured: ping test |
| `02-replica-ping-primary.png` | Already captured: ping from the replica |
| `02-replica-netplan.png` | Netplan file on mf-db-replica (.11) |
| `02-powershell-ssh-key-login.png` | Step 8: key login from PowerShell with no password prompt |
| `02-etc-hosts.png` | Step 2: `getent hosts` output |

## Notes and common problems
- Keep the `.bak` copy of netplan until the new file works.
- Use `netplan try` before `netplan apply` so a mistake reverts automatically.

## Original screenshots

**Hostname check and `hostnamectl set-hostname`, `ip -br addr`, and `systemctl status ssh.socket` (listening on port 22).**

![Hostname check and `hostnamectl set-hostname`, `ip -br addr`](../../screenshots/original/02-hostname-change-ssh-socket.png)

**`/etc/netplan/00-installer-config.yaml`: enp0s3 on DHCP, enp0s8 with static address 192.168.56.10/24.**

![`/etc/netplan/00-installer-config.yaml`: enp0s3 on DHCP, enp](../../screenshots/original/02-netplan-host-only-static-ip.png)

**`ping -c 4 192.168.56.10`: 4 transmitted, 4 received, 0% packet loss.**

![`ping -c 4 192.168.56.10`: 4 transmitted, 4 received, 0% pac](../../screenshots/original/02-ping-192-168-56-10-from-vm.png)

**From mf-db-replica: `ping -c 4 192.168.56.10`: 4 received, 0% packet loss.**

![From mf-db-replica: `ping -c 4 192.168.56.10`: 4 received, 0](../../screenshots/original/02-replica-ping-primary.png)

> More original screenshots for this milestone are still to be added.
