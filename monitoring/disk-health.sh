#!/usr/bin/env bash
set -uo pipefail
LOG_DIR="${LOG_DIR:-/var/log/microfinance-monitoring}"
DEFAULTS_FILE="${DEFAULTS_FILE:-/root/.microfinance-monitor.cnf}"
mkdir -p "$LOG_DIR"
STAMP="$(date '+%F %T')"
OUT="$LOG_DIR/disk-health.log"
THRESHOLD="${THRESHOLD:-80}"
{
  echo "=== Disk health ${STAMP} on $(hostname) ==="
  df -h /
  USED=$(df --output=pcent / | tail -1 | tr -dc '0-9')
  if [ "$USED" -ge "$THRESHOLD" ]; then echo "WARNING: / is ${USED}% full (threshold ${THRESHOLD}%)"; else echo "OK: / is ${USED}% full"; fi
  [ -d /opt/mysql-backups ] && { echo "-- backup directory"; du -sh /opt/mysql-backups; ls -1 /opt/mysql-backups | tail -n 8; }
} >> "$OUT"
tail -n 14 "$OUT"
