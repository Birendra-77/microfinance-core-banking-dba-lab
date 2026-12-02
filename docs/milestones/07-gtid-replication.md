# Milestone 7: GTID Source-Replica Replication

## Objective
Configure `mf-db-primary` (192.168.56.10, server-id 1) as the source and `mf-db-replica` (192.168.56.11, server-id 2) as a read-only replica using GTID auto-positioning, then prove data flows and learn to read the health fields.

**Where to run:** SSH sessions on both servers. Each step says which server.

## Before you start
- Milestones 3 to 6 finished on the primary; MySQL 8.4 installed on the replica (Milestone 3).
- The two servers must have different `server_uuid` values (Step 1).
- Replace `ChangeMe!Repl01` with your own password.

## Step 1: Check server identity (both servers)
Replication fails if both servers share a UUID, which happens when a VM is cloned after MySQL was installed.

```sql
sudo cat /var/lib/mysql/auto.cnf
sudo mysql -e "SELECT @@hostname, @@server_id, @@server_uuid;"
ip -br addr show enp0s8
```

**Check:** Different `server_uuid` on each server. If equal: on the replica run `sudo systemctl stop mysql`, `sudo rm /var/lib/mysql/auto.cnf`, `sudo systemctl start mysql`.

## Step 2: Configure the primary
Back up the config, then set the replication options. `bind-address` was set in Milestone 3.

```bash
sudo cp /etc/mysql/mysql.conf.d/mysqld.cnf /etc/mysql/mysql.conf.d/mysqld.cnf.pre-repl
sudo nano /etc/mysql/mysql.conf.d/mysqld.cnf
sudo grep -nE '^(server-id|bind-address|log_bin|gtid_mode|enforce_gtid_consistency|log_replica_updates|read_only|super_read_only)' /etc/mysql/mysql.conf.d/mysqld.cnf
```

**Check:** Compare with `server-config/primary/mysqld.cnf.example`. Server-id 1, `log_bin`, `gtid_mode = ON`, `enforce_gtid_consistency = ON`.

## Step 3: Restart the primary and verify the settings
Settings apply after a restart.

```sql
sudo systemctl restart mysql
sudo systemctl status mysql
sudo mysql -e "SELECT @@server_id, @@gtid_mode, @@enforce_gtid_consistency, @@log_bin, @@log_replica_updates;"
sudo mysql -e "SHOW BINARY LOG STATUS;"
```

**Check:** `gtid_mode` is ON and the binary log status shows a file and position.

## Step 4: Create the replication account (primary)
Account the replica uses to connect.

```sql
sudo mysql -e "CREATE USER IF NOT EXISTS 'repl_user'@'192.168.56.%' IDENTIFIED BY 'ChangeMe!Repl01';"
sudo mysql -e "GRANT REPLICATION SLAVE ON *.* TO 'repl_user'@'192.168.56.%';"
sudo mysql -e "SHOW GRANTS FOR 'repl_user'@'192.168.56.%';"
```

**Check:** Only `REPLICATION SLAVE` is granted.

## Step 5: Open the firewall for MySQL (primary)
Allow only the host-only network to reach port 3306.

```bash
sudo ufw status verbose
sudo ufw allow from 192.168.56.0/24 to any port 3306 proto tcp
sudo ufw status numbered
```

**Check:** A rule for 3306 from 192.168.56.0/24. (If UFW is inactive, enabling it is covered in Milestone 9.)

## Step 6: Take a consistent dump of the primary
The replica starts from the same data. `--source-data` is not needed because GTID auto-positioning is used.

```bash
sudo mysqldump --single-transaction --routines --triggers --events --set-gtid-purged=ON --databases microfinance_core | gzip > /tmp/seed.sql.gz
ls -lh /tmp/seed.sql.gz
gzip -t /tmp/seed.sql.gz && echo dump-ok
```

**Check:** `dump-ok`. `--set-gtid-purged=ON` writes the GTID state into the dump so the replica knows what it already has.

## Step 7: Copy the dump to the replica
Run on the primary.

```bash
scp /tmp/seed.sql.gz birendra@192.168.56.11:/tmp/
ssh birendra@192.168.56.11 "ls -lh /tmp/seed.sql.gz"
```

**Check:** The same file size appears on the replica.

## Step 8: Configure the replica
Run on the replica. It is read-only so nobody can write to it by mistake.

```bash
sudo cp /etc/mysql/mysql.conf.d/mysqld.cnf /etc/mysql/mysql.conf.d/mysqld.cnf.pre-repl
sudo nano /etc/mysql/mysql.conf.d/mysqld.cnf
sudo grep -nE '^(server-id|bind-address|log_bin|gtid_mode|enforce_gtid_consistency|log_replica_updates|read_only|super_read_only)' /etc/mysql/mysql.conf.d/mysqld.cnf
sudo systemctl restart mysql
```

**Check:** Compare with `server-config/replica/mysqld.cnf.example`. Server-id 2, `read_only = ON`, `super_read_only = ON`.

## Step 9: Load the dump on the replica
Read-only must be lifted briefly for the restore, then restored.

```sql
sudo mysql -e "SET GLOBAL super_read_only=OFF; SET GLOBAL read_only=OFF;"
gunzip -c /tmp/seed.sql.gz | sudo mysql
sudo mysql -e "SET sql_log_bin=0; CREATE USER IF NOT EXISTS 'repl_user'@'192.168.56.%' IDENTIFIED BY 'ChangeMe!Repl01'; GRANT REPLICATION SLAVE ON *.* TO 'repl_user'@'192.168.56.%';"
sudo mysql -e "SET GLOBAL read_only=ON; SET GLOBAL super_read_only=ON;"
sudo mysql -e "SELECT @@read_only, @@super_read_only;"
sudo mysql -e "SELECT COUNT(*) AS tables_loaded FROM information_schema.tables WHERE table_schema='microfinance_core';"
```

**Check:** Read-only flags are back to 1; the table count equals the primary's. The dump does not include user accounts, so the replication account is created here too; `sql_log_bin=0` keeps that change out of the binary log so it does not create a GTID that exists only on the replica. This also lets this server act as the source after a failover.

## Step 10: Point the replica at the primary
`SOURCE_AUTO_POSITION = 1` lets GTIDs decide where to continue.

```sql
sudo mysql -e "STOP REPLICA;"
sudo mysql -e "CHANGE REPLICATION SOURCE TO SOURCE_HOST='192.168.56.10', SOURCE_USER='repl_user', SOURCE_PASSWORD='ChangeMe!Repl01', SOURCE_AUTO_POSITION=1, GET_SOURCE_PUBLIC_KEY=1;"
sudo mysql -e "START REPLICA;"
```

**Check:** No errors. The same statements are in `replication/02_replica_setup.sql`.

## Step 11: Read the replica status
The key health fields.

```sql
sudo mysql -e "SHOW REPLICA STATUS\G"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Source_Host|Replica_IO_Running|Replica_SQL_Running|Seconds_Behind_Source|Last_IO_Errno|Last_SQL_Errno|Auto_Position'
```

**Check:** `Replica_IO_Running: Yes`, `Replica_SQL_Running: Yes`, `Seconds_Behind_Source: 0`, errno 0, `Auto_Position: 1`.

## Step 12: Prove data flows (write on primary, read on replica)
Run the deposit on the primary, then check the balance on the replica.

```sql
sudo mysql -e "CALL microfinance_core.sp_deposit('SA-1001', 111.00, 2, 'replication test');"
sudo mysql -e "SELECT account_no, balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1001';"
```

**Check:** Run the second command on BOTH servers; the balances match.

## Step 13: Compare GTID sets
The replica's executed set should equal the primary's.

```sql
sudo mysql -e "SELECT @@gtid_executed\G"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Retrieved_Gtid_Set|Executed_Gtid_Set'
```

**Check:** The first command (primary) and the `Executed_Gtid_Set` line (replica) show the same set.

## Step 14: Show the replication connection from both sides
The primary lists the replica's connection; the replica shows its two threads.

```sql
sudo mysql -e "SHOW PROCESSLIST;"
sudo mysql -e "SELECT channel_name, service_state FROM performance_schema.replication_connection_status;"
sudo mysql -e "SELECT channel_name, service_state FROM performance_schema.replication_applier_status;"
```

**Check:** Primary: a `Binlog Dump GTID` thread. Replica: both services `ON`.

## Step 15: Check binary logs
See what the primary has written.

```sql
sudo mysql -e "SHOW BINARY LOGS;"
sudo ls -lh /var/log/mysql/
```

**Check:** Binary log files are listed on the primary.

## Step 16: Confirm the replica rejects writes
Run on the replica; this is EXPECTED to fail.

```sql
sudo mysql -e "INSERT INTO microfinance_core.branches (branch_code, branch_name) VALUES ('TST01', 'Should fail');"
sudo mysql -e "SELECT @@hostname, @@read_only, @@super_read_only;"
```

**Check:** Error 1290: the server is running with `--super-read-only`.

## Step 17: Stop and restart replication
Know how to pause and resume.

```sql
sudo mysql -e "STOP REPLICA;"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Replica_IO_Running|Replica_SQL_Running'
sudo mysql -e "START REPLICA;"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Replica_IO_Running|Replica_SQL_Running'
```

**Check:** Both threads `No` after the stop and `Yes` after the start.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `07-primary-replication-config.png` | Step 2: the config grep on mf-db-primary |
| `07-replica-replication-config.png` | Step 8: the config grep on mf-db-replica |
| `07-primary-binlog-status.png` | Step 3: GTID and binary log settings |
| `07-repl-user-grants.png` | Step 4: replication account grants |
| `07-replica-status-healthy.png` | Step 11: both threads Yes, lag 0, Auto_Position 1 (capture the full output, not cropped) |
| `07-replication-data-flow.png` | Step 12: same balance on both servers |
| `07-gtid-sets-match.png` | Step 13: GTID sets |
| `07-replica-write-rejected.png` | Step 16: read-only error |

## Notes and common problems
- `Replica_IO_Running: Connecting`: check the password, the firewall rule, `bind-address`, and that `repl_user` exists with the right host pattern.
- `Last_SQL_Error` about a missing table or row: the replica was not seeded from a consistent dump; restart from Step 6.
- Error about duplicate `server_uuid`: see Step 1.

## Evidence

**Text transcript from the lab chat** (an original screenshot of this command still needs to be captured and added to `screenshots/original/`):

```
birendra@mf-db-primary:~$ sudo grep -nE '^(server-id|bind-address|log_bin|gtid_mode|enforce_gtid_consistency|log_replica_updates|read_only|super_read_only)' /etc/mysql/mysql.conf.d/mysqld.cnf
31:bind-address         = 192.168.56.10
80:server-id = 1
81:log_bin = /var/log/mysql/mysql-bin.log
83:gtid_mode = ON
84:enforce_gtid_consistency = ON
birendra@mf-db-primary:~$
```
