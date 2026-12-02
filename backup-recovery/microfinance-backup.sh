#!/usr/bin/env bash
# Daily compressed logical backup of microfinance_core.
# Install to: /usr/local/sbin/microfinance-backup.sh   (chmod 750, owner root)
# Credentials: read from an option file that is NOT stored in Git (see docs/runbooks/backup-procedure.md).
set -euo pipefail

DB_NAME="microfinance_core"
BACKUP_DIR="${BACKUP_DIR:-/opt/mysql-backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
DEFAULTS_FILE="${DEFAULTS_FILE:-/root/.microfinance-backup.cnf}"
LOG_FILE="${LOG_FILE:-/var/log/microfinance-backup.log}"
STAMP="$(date +%F_%H%M%S)"
OUT="${BACKUP_DIR}/${DB_NAME}_${STAMP}.sql.gz"

mkdir -p "$BACKUP_DIR"
umask 077

echo "$(date '+%F %T') backup start: ${OUT}" >> "$LOG_FILE"

mysqldump --defaults-extra-file="$DEFAULTS_FILE" \
  --single-transaction --routines --triggers --events \
  --set-gtid-purged=OFF "$DB_NAME" | gzip -9 > "$OUT"

# Fail loudly if the archive is not a valid gzip file.
gzip -t "$OUT"

# Retention: delete backups older than RETENTION_DAYS.
find "$BACKUP_DIR" -name "${DB_NAME}_*.sql.gz" -type f -mtime +"$RETENTION_DAYS" -delete

echo "$(date '+%F %T') backup OK: $(du -h "$OUT" | cut -f1) ${OUT}" >> "$LOG_FILE"
