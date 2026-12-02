# Linux administration notes

Checks used during the lab (run on each VM):

| Purpose | Command |
|---|---|
| Hostname and network | `hostname`, `ip -br addr`, `ip route` |
| Connectivity | `ping -c 4 192.168.56.10` / `ping -c 4 192.168.56.11` |
| SSH service | `sudo systemctl status ssh.socket` |
| MySQL service | `sudo systemctl status mysql` |
| Disk space | `df -h` |
| Uptime and load | `uptime` |
| Time zone | `timedatectl` |
| Firewall | `sudo ufw status verbose` (rules: `../server-config/firewall/ufw-rules.sh`) |
