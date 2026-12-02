#!/usr/bin/env bash
set -uo pipefail
LOG_DIR="${LOG_DIR:-/var/log/microfinance-monitoring}"
DEFAULTS_FILE="${DEFAULTS_FILE:-/root/.microfinance-monitor.cnf}"
mkdir -p "$LOG_DIR"
STAMP="$(date '+%F %T')"
OUT="$LOG_DIR/replication-health.log"
M=(mysql --defaults-extra-file="$DEFAULTS_FILE")
{
  echo "=== Replication health ${STAMP} on $(hostname) ==="
  "${M[@]}" -e "SELECT @@hostname AS host, @@server_id AS server_id, @@read_only AS read_only, @@super_read_only AS super_read_only;"
  STATUS="$("${M[@]}" -e "SHOW REPLICA STATUS\\G")"
  if [ -z "$STATUS" ]; then
    echo "This server is not configured as a replica (expected on the primary)."
  else
    echo "$STATUS" | grep -E 'Source_Host|Replica_IO_Running|Replica_SQL_Running|Seconds_Behind_Source|Last_IO_Errno|Last_SQL_Errno|Last_IO_Error:|Last_SQL_Error:|Auto_Position'
    echo "$STATUS" | grep -q 'Replica_IO_Running: Yes' && echo "$STATUS" | grep -q 'Replica_SQL_Running: Yes' \
      && echo "RESULT: replication threads running" || echo "RESULT: ATTENTION - a replication thread is not running"
  fi
} >> "$OUT"
tail -n 14 "$OUT"
