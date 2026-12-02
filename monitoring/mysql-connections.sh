#!/usr/bin/env bash
set -uo pipefail
LOG_DIR="${LOG_DIR:-/var/log/microfinance-monitoring}"
DEFAULTS_FILE="${DEFAULTS_FILE:-/root/.microfinance-monitor.cnf}"
mkdir -p "$LOG_DIR"
STAMP="$(date '+%F %T')"
OUT="$LOG_DIR/mysql-connections.log"
M=(mysql --defaults-extra-file="$DEFAULTS_FILE" -N)
{
  echo "=== MySQL connections ${STAMP} on $(hostname) ==="
  "${M[@]}" -e "SHOW GLOBAL STATUS LIKE 'Threads_connected';"
  "${M[@]}" -e "SHOW GLOBAL STATUS LIKE 'Threads_running';"
  "${M[@]}" -e "SHOW GLOBAL STATUS LIKE 'Max_used_connections';"
  "${M[@]}" -e "SHOW VARIABLES LIKE 'max_connections';"
  "${M[@]}" -e "SHOW GLOBAL STATUS LIKE 'Slow_queries';"
} >> "$OUT"
tail -n 8 "$OUT"
