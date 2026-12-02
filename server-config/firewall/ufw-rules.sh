#!/usr/bin/env bash
# UFW baseline for the lab database servers. Run as root on each VM.
set -euo pipefail
ufw default deny incoming
ufw default allow outgoing
ufw allow from 192.168.56.0/24 to any port 22 proto tcp    comment 'SSH from host-only network'
ufw allow from 192.168.56.0/24 to any port 3306 proto tcp  comment 'MySQL from host-only network'
ufw --force enable
ufw status verbose
