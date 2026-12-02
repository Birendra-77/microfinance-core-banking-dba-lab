# Milestone 9: Linux Administration and Performance Optimization

## Objective
Check server resources and the firewall, then find and fix a slow query with `EXPLAIN`, `EXPLAIN ANALYZE`, a composite index and the slow-query log.

**Where to run:** SSH session on `mf-db-primary`, in the repository folder.

## Before you start
- Milestones 3 to 8 finished.
- The performance test table is separate from the banking tables and can be dropped afterwards.

## Step 1: Check system resources
Baseline before testing.

```bash
uptime
free -h
df -h
top -bn1 | head -n 15
vmstat 1 5
```

**Check:** Load is low and disk space is available.

## Step 2: Check and set the time zone
Log timestamps should use the right local time. Pick your zone.

```bash
timedatectl
timedatectl list-timezones | grep -i kathmandu
sudo timedatectl set-timezone Asia/Kathmandu
timedatectl
```

**Check:** `Time zone: Asia/Kathmandu`. Skip the change if you want to keep UTC; record whichever you use.

## Step 3: Configure the firewall
Allow SSH and MySQL only from the host-only network. The script keeps your SSH session working.

```bash
sudo ufw status verbose
cat server-config/firewall/ufw-rules.sh
sudo ./server-config/firewall/ufw-rules.sh
sudo ufw status numbered
```

**Check:** Default deny incoming; rules for 22 and 3306 from 192.168.56.0/24. Check SSH still works from a second window.

## Step 4: Check listening services and MySQL
Confirm what is exposed.

```bash
sudo ss -tlnp
sudo systemctl status mysql
sudo mysql -e "SELECT @@version, @@innodb_buffer_pool_size;"
```

**Check:** Only SSH and MySQL listen on the network.

## Step 5: Create the 10,000-row test table
Synthetic transactions across 6 accounts.

```sql
sudo mysql < performance/01_create_test_data.sql
sudo mysql -e "SELECT COUNT(*) FROM microfinance_core.performance_test_transactions;"
sudo mysql -e "SELECT * FROM microfinance_core.performance_test_transactions LIMIT 5;"
```

**Check:** The count is 10000.

## Step 6: Measure the query without an index
Latest 20 transactions of one account.

```sql
sudo mysql < performance/02_explain_before_index.sql
sudo mysql -e "SHOW INDEX FROM microfinance_core.performance_test_transactions;"
```

**Check:** `type: ALL` (full table scan), `rows: 10000`, `Using filesort`. `EXPLAIN ANALYZE` shows a table scan.

## Step 7: Add the composite index
Matches the filter and the sort order.

```sql
sudo mysql < performance/03_create_index.sql
sudo mysql -e "SHOW INDEX FROM microfinance_core.performance_test_transactions;"
```

**Check:** `idx_perf_account_created` on `(account_id, created_at DESC)`.

## Step 8: Measure the query with the index
Compare with Step 6.

```sql
sudo mysql < performance/04_explain_after_index.sql
sudo mysql -e "EXPLAIN FORMAT=TREE SELECT * FROM microfinance_core.performance_test_transactions WHERE account_id = 3 ORDER BY created_at DESC LIMIT 20\G"
```

**Check:** `type: ref`, key `idx_perf_account_created`, and no filesort. The actual time falls sharply.

## Step 9: Enable and check the slow-query log
Queries over 1 second are recorded.

```sql
sudo mysql < performance/05_slow_query_log.sql
sudo mysql -e "SELECT SLEEP(2);"
sudo mysql -e "SHOW GLOBAL STATUS LIKE 'Slow_queries';"
sudo tail -n 12 /var/lib/mysql/mf-db-primary-slow.log
```

**Check:** `Slow_queries` increases and the log contains the `SELECT SLEEP(2)` entry. If the log file is missing, check the path with `SHOW VARIABLES LIKE 'slow_query_log_file'`.

## Step 10: Make the slow-log settings permanent
`SET GLOBAL` is lost at restart.

```bash
sudo grep -nE '^(slow_query_log|long_query_time|slow_query_log_file)' /etc/mysql/mysql.conf.d/mysqld.cnf
sudo nano /etc/mysql/mysql.conf.d/mysqld.cnf
sudo systemctl restart mysql
sudo mysql -e "SHOW VARIABLES LIKE 'slow_query_log%'; SHOW VARIABLES LIKE 'long_query_time';"
```

**Check:** Settings are present after a restart (see `server-config/primary/mysqld.cnf.example`).

## Step 11: Inspect the slow log with a tool
Summarise entries by total time, if the tool is installed.

```bash
which mysqldumpslow
sudo mysqldumpslow -s t -t 5 /var/lib/mysql/mf-db-primary-slow.log
sudo wc -l /var/lib/mysql/mf-db-primary-slow.log
```

**Check:** If `which` prints nothing, skip the summary and use `tail` instead.

## Step 12: Clean up the test table
Optional; keeps the banking database tidy.

```sql
sudo mysql -e "DROP TABLE microfinance_core.performance_test_transactions;"
sudo mysql -e "SHOW TABLES FROM microfinance_core;"
```

**Check:** Do this only after you have captured all screenshots, and note that Milestone 8's restore count includes this table if it exists.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `09-system-resources.png` | Step 1: uptime, memory, disk, top |
| `09-timezone-and-ufw.png` | Steps 2 and 3: time zone and firewall rules |
| `09-explain-before-index.png` | Step 6: full table scan plan |
| `09-create-index.png` | Step 7: index created |
| `09-explain-after-index.png` | Step 8: index lookup plan |
| `09-slow-query-log.png` | Step 9: slow query recorded |

## Notes and common problems
- Table sizes this small run fast either way; compare the plan type and rows examined, not only the time.
- If you lock yourself out with UFW, use the VirtualBox console to run `sudo ufw disable` and fix the rules.
- Run `EXPLAIN ANALYZE` on both servers' data only if the replica has the same table (it receives it through replication).
