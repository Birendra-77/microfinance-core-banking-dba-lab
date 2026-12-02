#!/usr/bin/env bash
set -uo pipefail
LOG_DIR="${LOG_DIR:-/var/log/microfinance-monitoring}"
DEFAULTS_FILE="${DEFAULTS_FILE:-/root/.microfinance-monitor.cnf}"
mkdir -p "$LOG_DIR"
STAMP="$(date '+%F %T')"
OUT="$LOG_DIR/system-health.log"
{
  echo "=== System health ${STAMP} on $(hostname) ==="
  echo "-- uptime";   uptime
  echo "-- memory";   free -h
  echo "-- mysql service"; systemctl is-active mysql
} >> "$OUT"
cat "$OUT" | tail -n 12
