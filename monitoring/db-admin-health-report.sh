#!/usr/bin/env bash
# Runs all checks and writes one dated report. Run manually or from cron (no external alerting is configured).
set -uo pipefail
DIR="$(cd "$(dirname "$0")" && pwd)"
LOG_DIR="${LOG_DIR:-/var/log/microfinance-monitoring}"
mkdir -p "$LOG_DIR"
REPORT="$LOG_DIR/db-admin-health-$(date +%F).txt"
{
  echo "Database administration health report - $(date '+%F %T') - $(hostname)"
  for s in system-health.sh disk-health.sh mysql-connections.sh replication-health.sh; do
    echo; echo "##### $s"; "$DIR/$s"
  done
} > "$REPORT" 2>&1
echo "Report written to $REPORT"
