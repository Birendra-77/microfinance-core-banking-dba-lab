#!/usr/bin/env bash
# Restore a backup into a SEPARATE test database and verify it. Never restores over the live database.
# Usage: sudo restore-test.sh /opt/mysql-backups/microfinance_core_<stamp>.sql.gz
set -euo pipefail
BACKUP="${1:?usage: $0 <backup.sql.gz>}"
TEST_DB="${TEST_DB:-microfinance_restore_test}"
# Restoring needs CREATE/DROP DATABASE, which the backup account does not have.
# Run with sudo: the default is root login through the local socket. Override with DEFAULTS_FILE=<admin option file> if needed.
if [ -n "${DEFAULTS_FILE:-}" ]; then M=(mysql --defaults-extra-file="$DEFAULTS_FILE"); else M=(mysql); fi

"${M[@]}" -e "DROP DATABASE IF EXISTS \`${TEST_DB}\`; CREATE DATABASE \`${TEST_DB}\`;"
gunzip -c "$BACKUP" | "${M[@]}" "$TEST_DB"

echo "== Restore verification for ${TEST_DB} =="
"${M[@]}" -N -e "SELECT CONCAT('tables: ', COUNT(*)) FROM information_schema.tables
                 WHERE table_schema='${TEST_DB}' AND table_type='BASE TABLE';"
"${M[@]}" -N -e "SELECT CONCAT('stored procedures: ', COUNT(*)) FROM information_schema.routines
                 WHERE routine_schema='${TEST_DB}' AND routine_type='PROCEDURE';"
"${M[@]}" -N -e "SELECT CONCAT('approximate total rows (information_schema estimate): ', SUM(table_rows))
                 FROM information_schema.tables WHERE table_schema='${TEST_DB}' AND table_type='BASE TABLE';"
echo "Compare these numbers with the live database, then drop ${TEST_DB} when finished."
