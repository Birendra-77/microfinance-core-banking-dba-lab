# Milestone 11: Disaster Recovery and Manual Failover

## Objective
Rehearse a planned manual failover: promote `mf-db-replica` to primary, prove it accepts writes, rebuild `mf-db-primary` as a replica of it with GTID auto-position, and verify replication in the new direction.

**Where to run:** SSH sessions on both servers. Each step says which server.

## Before you start
- Milestone 7 healthy: both replication threads `Yes`, lag 0.
- Take snapshots of both VMs in VirtualBox before you start.
- This is a manual exercise, not automatic failover or high availability. There is no guarantee against data loss or split brain.
- Before: primary = `mf-db-primary` (.10), replica = `mf-db-replica` (.11).

## Step 1: Record the starting state (both servers)
The 'before' evidence.

```sql
sudo mysql -e "SELECT @@hostname, @@server_id, @@read_only, @@super_read_only;"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Source_Host|Replica_IO_Running|Replica_SQL_Running|Seconds_Behind_Source|Last_IO_Errno|Last_SQL_Errno|Auto_Position'
sudo mysql -e "SELECT @@gtid_executed\G"
```

**Check:** Primary: read_only 0, no replica status. Replica: read_only 1, both threads Yes, lag 0.

## Step 2: Take a pre-failover backup (primary)
A restore point before any change.

```bash
sudo /usr/local/sbin/microfinance-backup.sh
sudo ls -lh /opt/mysql-backups | tail -n 3
```

**Check:** A fresh backup file exists.

## Step 3: Record data to compare later (both servers)
Row counts should be identical after the failover.

```sql
sudo mysql -e "SELECT (SELECT COUNT(*) FROM microfinance_core.members) AS members, (SELECT COUNT(*) FROM microfinance_core.savings_transactions) AS transactions, (SELECT SUM(balance) FROM microfinance_core.savings_accounts) AS total_balance;"
```

**Check:** Same three numbers on both servers.

## Step 4: Stop writes on the old primary
Prevents new data appearing only on the old primary. Run on `mf-db-primary`.

```sql
sudo mysql -e "SET GLOBAL read_only=ON; SET GLOBAL super_read_only=ON;"
sudo mysql -e "SELECT @@read_only, @@super_read_only;"
sudo mysql -e "SELECT @@gtid_executed\G"
```

**Check:** Both flags are 1. Copy the `gtid_executed` value for the next step.

## Step 5: Wait until the replica has caught up
Run on `mf-db-replica`; replace the quoted text with the value from Step 4.

```sql
sudo mysql -e "SELECT WAIT_FOR_EXECUTED_GTID_SET('<paste gtid_executed from the old primary>', 30);"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Seconds_Behind_Source|Executed_Gtid_Set'
```

**Check:** `WAIT_FOR_EXECUTED_GTID_SET` returns 0 (caught up); 1 means it timed out, so do not continue.

## Step 6: Promote the replica (mf-db-replica)
Stop replicating, forget the old source, allow writes.

```sql
sudo mysql -e "STOP REPLICA;"
sudo mysql -e "RESET REPLICA ALL;"
sudo mysql -e "SET GLOBAL super_read_only=OFF; SET GLOBAL read_only=OFF;"
sudo mysql -e "SELECT @@hostname, @@server_id, @@read_only, @@super_read_only;"
sudo mysql -e "SHOW REPLICA STATUS\G"
```

**Check:** read_only and super_read_only are 0, and `SHOW REPLICA STATUS` prints nothing.

## Step 7: Prove the new primary accepts writes
Run on `mf-db-replica`.

```sql
sudo mysql -e "CREATE TABLE IF NOT EXISTS microfinance_core.failover_test (id INT AUTO_INCREMENT PRIMARY KEY, test_message VARCHAR(100), created_at DATETIME DEFAULT CURRENT_TIMESTAMP);"
sudo mysql -e "INSERT INTO microfinance_core.failover_test (test_message) VALUES ('Failover test: Replica successfully promoted to Primary');"
sudo mysql -e "SELECT * FROM microfinance_core.failover_test;"
sudo mysql -e "CALL microfinance_core.sp_deposit('SA-1002', 10.00, 2, 'post-failover write');"
```

**Check:** The row is stored and the deposit succeeds.

## Step 8: Confirm the replication account exists (mf-db-replica)
It should have arrived through replication.

```sql
sudo mysql -e "SELECT user, host FROM mysql.user WHERE user='repl_user';"
sudo ufw allow from 192.168.56.0/24 to any port 3306 proto tcp
```

**Check:** `repl_user` is listed (created in Milestone 7, Step 9). If it is missing, create it with `SET sql_log_bin=0` as shown there.

## Step 9: Rebuild the old primary as a replica (mf-db-primary)
Keep it read-only, then point it at the new primary using GTID auto-position.

```sql
sudo mysql -e "SET GLOBAL read_only=ON; SET GLOBAL super_read_only=ON;"
sudo mysql -e "STOP REPLICA;"
sudo mysql -e "CHANGE REPLICATION SOURCE TO SOURCE_HOST='192.168.56.11', SOURCE_USER='repl_user', SOURCE_PASSWORD='ChangeMe!Repl01', SOURCE_AUTO_POSITION=1, GET_SOURCE_PUBLIC_KEY=1;"
sudo mysql -e "START REPLICA;"
```

**Check:** No errors. These statements are also in `replication/04_manual_failover.sql`.

## Step 10: Verify reverse replication (mf-db-primary)
The final health check.

```sql
sudo mysql -e "SHOW REPLICA STATUS\G"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Source_Host|Replica_IO_Running|Replica_SQL_Running|Seconds_Behind_Source|Last_IO_Errno|Last_SQL_Errno|Auto_Position'
sudo mysql -e "SELECT * FROM microfinance_core.failover_test;"
```

**Check:** Source_Host 192.168.56.11, both threads Yes, lag 0, errno 0, Auto_Position 1, and the failover test row is visible.

## Step 11: Write on the new primary and read on the old one
Proves data flows in the new direction.

```sql
sudo mysql -e "CALL microfinance_core.sp_deposit('SA-1002', 5.00, 2, 'reverse replication test');"
sudo mysql -e "SELECT account_no, balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1002';"
```

**Check:** Run the first command on `mf-db-replica` (new primary) and the second on BOTH servers; the balances match.

## Step 12: Check the final topology (both servers)
The 'after' evidence.

```sql
sudo mysql -e "SELECT @@hostname, @@server_id, @@read_only, @@super_read_only;"
ip -br addr show enp0s8
sudo mysql -e "SELECT @@gtid_executed\G"
```

**Check:** `mf-db-replica` (id 2) read-write; `mf-db-primary` (id 1) read-only.

## Step 13: Compare data after the failover
Same counts as Step 3, plus the extra test rows.

```sql
sudo mysql -e "SELECT (SELECT COUNT(*) FROM microfinance_core.members) AS members, (SELECT COUNT(*) FROM microfinance_core.savings_transactions) AS transactions, (SELECT SUM(balance) FROM microfinance_core.savings_accounts) AS total_balance;"
sudo mysql -e "SELECT COUNT(*) AS failover_rows FROM microfinance_core.failover_test;"
```

**Check:** Both servers return identical numbers.

## Step 14: Run the monitoring checks in the new roles
Run on both servers.

```bash
sudo /usr/local/sbin/microfinance-monitoring/replication-health.sh
sudo /usr/local/sbin/microfinance-monitoring/db-admin-health-report.sh
```

**Check:** The new replica reports healthy replication; the new primary reports that it is not a replica.

## Step 15: Handle a duplicate-index replication error (if it occurs)
If `Replica_SQL_Running: No` appears after reconfiguration, inspect before acting. Run on the replica (`mf-db-primary`).

```sql
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Replica_SQL_Running|Last_SQL_Errno|Last_SQL_Error:'
sudo mysql -e "SHOW INDEX FROM microfinance_core.performance_test_transactions;"
sudo mysql -e "START REPLICA SQL_THREAD;"
sudo mysql -e "SHOW REPLICA STATUS\G" | grep -E 'Replica_IO_Running|Replica_SQL_Running|Last_SQL_Errno'
```

**Check:** Only restart the SQL thread after confirming the index already exists on this server (see `replication/05_duplicate_index_error.md`). Replace the table name with the table in your error message.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `11-state-before-failover.png` | Step 1: both servers before the failover |
| `11-old-primary-read-only.png` | Step 4: writes stopped on the old primary |
| `11-wait-for-gtid.png` | Step 5: replica caught up |
| `11-new-primary-writable.png` | Step 6: promoted server settings |
| `11-failover-test-row.png` | Step 7: write test on the new primary |
| `11-reverse-replication-status.png` | Step 10: full replica status on mf-db-primary (not cropped) |
| `11-reverse-data-flow.png` | Step 11: same balance on both servers |
| `11-final-topology.png` | Step 12: both servers' final settings |
| `11-readonly-flags-mf-db-primary.png` | Already captured |
| `11-replica-status-failover-test.png` | Already captured (retake uncropped if possible) |

## Notes and common problems
- If `WAIT_FOR_EXECUTED_GTID_SET` returns 1, stop and investigate before promoting.
- Never leave both servers writable at the same time. If that happens, treat it as a split-brain problem and stop.
- To fail back, repeat the same steps with the server roles swapped.

## Original screenshots

**On mf-db-primary after failover: `@@hostname`, `@@global.read_only = 1`, `@@global.super_read_only = 1`.**

![On mf-db-primary after failover: `@@hostname`, `@@global.rea](../../screenshots/original/11-readonly-flags-mf-db-primary.png)

**Replica status (Auto_Position: 1, Retrieved/Executed GTID sets) and `SELECT * FROM microfinance_core.failover_test;` showing the failover test row.**

![Replica status (Auto_Position: 1, Retrieved/Executed GTID se](../../screenshots/original/11-replica-status-failover-test.png)

> More original screenshots for this milestone are still to be added.
