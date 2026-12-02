# Restore procedure

1. Pick a file in `/opt/mysql-backups`.
2. Run `sudo backup-recovery/restore-test.sh <file>` (it logs in as root through the local socket, because the backup account cannot create databases); it restores into the separate database `microfinance_restore_test`, never over the live data.
3. Compare the table, procedure and row counts with the live database.
4. Drop the test database when finished: `DROP DATABASE microfinance_restore_test;`
