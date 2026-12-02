# Backup procedure

1. Create the backup account and an option file outside Git (mode 600):
   ```
   [client]
   user=backup_user
   password=<your password>
   ```
   Grant the account only what mysqldump needs (SELECT, SHOW VIEW, TRIGGER, EVENT, LOCK TABLES, PROCESS as required).
2. Install `backup-recovery/microfinance-backup.sh` to `/usr/local/sbin/` (`chmod 750`).
3. Install `backup-recovery/cron-microfinance-backup` to `/etc/cron.d/microfinance-backup` (daily at 02:00).
4. Run it once by hand and check `/opt/mysql-backups` and `/var/log/microfinance-backup.log`.

Retention is 7 days (`find ... -mtime +7 -delete`).
