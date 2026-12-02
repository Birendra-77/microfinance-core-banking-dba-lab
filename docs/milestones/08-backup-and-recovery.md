# Milestone 8: Backup and Recovery

## Objective
Create a least-privilege backup account, install the backup script, schedule it daily, keep 7 days of backups, and prove a backup restores into a separate test database.

**Where to run:** SSH session on `mf-db-primary`, in the repository folder (use sudo).

## Before you start
- Milestones 4 to 7 finished.
- Backups stay on the server and are not committed to Git (`.gitignore` excludes `*.sql.gz`).

## Step 1: Create the backup account
Only the privileges mysqldump needs.

```sql
sudo mysql -e "CREATE USER IF NOT EXISTS 'backup_user'@'localhost' IDENTIFIED BY 'ChangeMe!Backup01';"
sudo mysql -e "GRANT SELECT, SHOW VIEW, TRIGGER, EVENT, PROCESS, SHOW_ROUTINE ON *.* TO 'backup_user'@'localhost';"
sudo mysql -e "SHOW GRANTS FOR 'backup_user'@'localhost';"
```

**Check:** No write privileges are granted.

## Step 2: Store the credentials outside Git
An option file readable only by root keeps the password off the command line.

```bash
sudo bash -c 'printf "[client]\nuser=backup_user\npassword=ChangeMe!Backup01\n" > /root/.microfinance-backup.cnf'
sudo chmod 600 /root/.microfinance-backup.cnf
sudo ls -l /root/.microfinance-backup.cnf
```

**Check:** Mode `-rw-------`, owner root. Use your real password in place of the placeholder.

## Step 3: Install the backup script
Copy it to `/usr/local/sbin` and restrict it.

```bash
sudo cp backup-recovery/microfinance-backup.sh /usr/local/sbin/microfinance-backup.sh
sudo chown root:root /usr/local/sbin/microfinance-backup.sh
sudo chmod 750 /usr/local/sbin/microfinance-backup.sh
sudo cat /usr/local/sbin/microfinance-backup.sh
bash -n /usr/local/sbin/microfinance-backup.sh && echo syntax-ok
```

**Check:** `syntax-ok`. The script uses `mysqldump --single-transaction --routines --triggers --events --set-gtid-purged=OFF`.

## Step 4: Create the backup directory
Restricted to root.

```bash
sudo mkdir -p /opt/mysql-backups
sudo chmod 700 /opt/mysql-backups
sudo ls -ld /opt/mysql-backups
df -h /opt
```

**Check:** Mode `drwx------` and enough free space.

## Step 5: Run the first backup
Run it by hand once.

```bash
sudo /usr/local/sbin/microfinance-backup.sh
sudo ls -lh /opt/mysql-backups
sudo cat /var/log/microfinance-backup.log
```

**Check:** A `microfinance_core_<date>.sql.gz` file and `backup OK` in the log.

## Step 6: Check the backup file
Make sure it is valid and contains what you expect.

```bash
F=$(sudo ls -t /opt/mysql-backups/microfinance_core_*.sql.gz | head -n 1)
echo $F
sudo gzip -t $F && echo gzip-ok
sudo zcat $F | head -n 25
sudo zcat $F | grep -c '^CREATE TABLE'
sudo zcat $F | grep -E '^CREATE .*PROCEDURE'
sudo sha256sum $F
```

**Check:** 10 or more `CREATE TABLE` lines and the three `CREATE ... PROCEDURE` lines.

## Step 7: Schedule it daily
A cron entry runs it at 02:00.

```bash
sudo cp backup-recovery/cron-microfinance-backup /etc/cron.d/microfinance-backup
sudo chmod 644 /etc/cron.d/microfinance-backup
sudo cat /etc/cron.d/microfinance-backup
systemctl is-active cron
```

**Check:** The entry is shown and `cron` is `active`. This only schedules the run; check the log the next morning to prove it ran.

## Step 8: Test the 7-day retention
Create fake old files, run the script, and confirm the old ones are deleted.

```bash
sudo touch -d '10 days ago' /opt/mysql-backups/microfinance_core_old_test.sql.gz
sudo ls -l --time-style=long-iso /opt/mysql-backups
sudo /usr/local/sbin/microfinance-backup.sh
sudo ls -l --time-style=long-iso /opt/mysql-backups
```

**Check:** The 10-day-old test file is gone; recent backups remain.

## Step 9: Restore into a separate test database
Never restore over the live database.

```bash
F=$(sudo ls -t /opt/mysql-backups/microfinance_core_*.sql.gz | head -n 1)
sudo ./backup-recovery/restore-test.sh $F
```

**Check:** The script prints the table, procedure and row counts of `microfinance_restore_test`. It logs in as root through the local socket, because `backup_user` cannot create databases.

## Step 10: Compare the restore with the live database
The counts must match.

```sql
sudo mysql -N -e "SELECT 'live', COUNT(*) FROM information_schema.tables WHERE table_schema='microfinance_core' AND table_type='BASE TABLE';"
sudo mysql -N -e "SELECT 'restored', COUNT(*) FROM information_schema.tables WHERE table_schema='microfinance_restore_test' AND table_type='BASE TABLE';"
sudo mysql -N -e "SELECT 'live', COUNT(*) FROM information_schema.routines WHERE routine_schema='microfinance_core';"
sudo mysql -N -e "SELECT 'restored', COUNT(*) FROM information_schema.routines WHERE routine_schema='microfinance_restore_test';"
sudo mysql -e "SELECT (SELECT COUNT(*) FROM microfinance_core.members) AS live_members, (SELECT COUNT(*) FROM microfinance_restore_test.members) AS restored_members;"
```

**Check:** Table, procedure and row counts are equal. Record the real numbers (your earlier result was 11 tables, 94 records and 3 stored procedures).

## Step 11: Run a procedure on the restored copy
Proves the routines work after a restore.

```sql
sudo mysql -e "SELECT account_no, balance FROM microfinance_restore_test.savings_accounts WHERE account_no='SA-1003';"
sudo mysql -e "CALL microfinance_restore_test.sp_deposit('SA-1003', 1.00, 2, 'restore check');"
sudo mysql -e "SELECT account_no, balance FROM microfinance_restore_test.savings_accounts WHERE account_no='SA-1003';"
```

**Check:** Balance rises by 1.00 in the restored copy only.

## Step 12: Clean up the test database
Remove the copy once verified.

```sql
sudo mysql -e "DROP DATABASE microfinance_restore_test;"
sudo mysql -e "SHOW DATABASES;"
du -sh /opt/mysql-backups
```

**Check:** The test database is gone.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `08-backup-account-grants.png` | Step 1: `SHOW GRANTS` for `backup_user` |
| `08-backup-script-contents.png` | Step 3: script contents |
| `08-first-backup-run.png` | Step 5: run, file list and log |
| `08-backup-file-check.png` | Step 6: gzip test and contents |
| `08-cron-schedule.png` | Step 7: cron entry |
| `08-retention-test.png` | Step 8: before and after retention |
| `08-restore-verification.png` | Step 9: restore output |
| `08-live-vs-restored-counts.png` | Step 10: matching counts |

## Notes and common problems
- `Access denied; you need the PROCESS privilege`: re-run the `GRANT` in Step 1.
- Routines missing from the dump: the backup account needs `SHOW_ROUTINE` (MySQL 8.0.20 and later).
- `ERROR 1045` in the script: check the option file path and password.
- Backups on the same VM do not protect against losing the VM. For real use, copy them to another machine (3-2-1 rule).
