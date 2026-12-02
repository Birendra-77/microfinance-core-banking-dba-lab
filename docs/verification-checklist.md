# Verification checklist

Run these on the lab servers and compare with the files in this repository. Where the live server differs, update the repository file so the repository matches the real lab.

| Item | Command on the server | Repository file |
|---|---|---|
| Table list (10 application tables, plus any extra such as a test table) | `SHOW TABLES;` | `database/schema/02_create_tables.sql` |
| One table's structure | `SHOW CREATE TABLE members\G` | `database/schema/02_create_tables.sql` |
| Stored procedures | `SHOW CREATE PROCEDURE sp_deposit\G` (also `sp_withdraw`, `sp_loan_payment`) | `database/procedures/01_stored_procedures.sql` |
| Role privileges | `SHOW GRANTS FOR 'cashier';` (each role) | `security/01_roles_and_users.sql` |
| Replication settings | `sudo grep -nE '^(server-id\|bind-address\|log_bin\|gtid_mode\|enforce_gtid_consistency\|log_replica_updates\|read_only\|super_read_only)' /etc/mysql/mysql.conf.d/mysqld.cnf` | `server-config/*/mysqld.cnf.example` |
| Backup script | `sudo cat /usr/local/sbin/microfinance-backup.sh` | `backup-recovery/microfinance-backup.sh` |
| Cron schedule | `sudo crontab -l` or `cat /etc/cron.d/*` | `backup-recovery/cron-microfinance-backup` |
| Monitoring scripts | `ls -l /var/log/microfinance-monitoring` and your script folder | `monitoring/` |
| Replication state | `SHOW REPLICA STATUS\G` | `replication/03_check_replication.sql` |

Replace passwords in the repository with placeholders before committing anything copied from a server.
