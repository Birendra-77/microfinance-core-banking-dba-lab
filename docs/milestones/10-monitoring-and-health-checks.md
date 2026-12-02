# Milestone 10: Database and Server Monitoring

## Objective
Create a monitoring account and Bash scripts that record system, disk, connection and replication health into `/var/log/microfinance-monitoring`, and test that they notice a problem.

**Where to run:** SSH session on each server, in the repository folder. Run the scripts with sudo.

## Before you start
- Milestones 3 to 9 finished.
- Monitoring here is local scripts and logs. There is no external alerting; do not describe it as more than that.

## Step 1: Create a monitoring account
`PROCESS` and `REPLICATION CLIENT` are enough to read status.

```sql
sudo mysql -e "CREATE USER IF NOT EXISTS 'monitor_user'@'localhost' IDENTIFIED BY 'ChangeMe!Monitor01';"
sudo mysql -e "GRANT PROCESS, REPLICATION CLIENT ON *.* TO 'monitor_user'@'localhost';"
sudo mysql -e "SHOW GRANTS FOR 'monitor_user'@'localhost';"
```

**Check:** No write privileges. The account is created on the primary and arrives on the replica through replication.

## Step 2: Store its credentials outside Git
Option file readable only by root.

```bash
sudo bash -c 'printf "[client]\nuser=monitor_user\npassword=ChangeMe!Monitor01\n" > /root/.microfinance-monitor.cnf'
sudo chmod 600 /root/.microfinance-monitor.cnf
sudo ls -l /root/.microfinance-monitor.cnf
```

**Check:** Mode `-rw-------`. Use your real password in place of the placeholder.

## Step 3: Install the scripts and the log directory
Scripts in `/usr/local/sbin`, logs under `/var/log`.

```bash
sudo mkdir -p /usr/local/sbin/microfinance-monitoring /var/log/microfinance-monitoring
sudo cp monitoring/*.sh /usr/local/sbin/microfinance-monitoring/
sudo chmod 750 /usr/local/sbin/microfinance-monitoring/*.sh
sudo chmod 750 /var/log/microfinance-monitoring
ls -l /usr/local/sbin/microfinance-monitoring/
for f in /usr/local/sbin/microfinance-monitoring/*.sh; do bash -n "$f" && echo "$f syntax-ok"; done
```

**Check:** Five scripts, all `syntax-ok`.

## Step 4: Run the system health check
Uptime, memory and service state.

```bash
sudo /usr/local/sbin/microfinance-monitoring/system-health.sh
```

**Check:** Uptime, memory and `active` for MySQL.

## Step 5: Run the disk health check
Disk usage with a warning threshold (default 80%).

```bash
sudo /usr/local/sbin/microfinance-monitoring/disk-health.sh
sudo THRESHOLD=1 /usr/local/sbin/microfinance-monitoring/disk-health.sh
```

**Check:** The first run says `OK`; the second (threshold 1%) prints a `WARNING`, proving the check can fail.

## Step 6: Run the connection check
Connections and slow-query counters.

```bash
sudo /usr/local/sbin/microfinance-monitoring/mysql-connections.sh
```

**Check:** `Threads_connected`, `Threads_running`, `Max_used_connections`, `max_connections`, `Slow_queries`.

## Step 7: Run the replication check on both servers
On the primary it reports that it is not a replica; on the replica it prints the status fields.

```bash
sudo /usr/local/sbin/microfinance-monitoring/replication-health.sh
```

**Check:** Replica: `RESULT: replication threads running`.

## Step 8: Prove the replication check detects a problem
On the REPLICA only: stop replication, run the check, then start it again.

```sql
sudo mysql -e "STOP REPLICA;"
sudo /usr/local/sbin/microfinance-monitoring/replication-health.sh
sudo mysql -e "START REPLICA;"
sudo /usr/local/sbin/microfinance-monitoring/replication-health.sh
```

**Check:** `RESULT: ATTENTION` while stopped, then `replication threads running` after the restart.

## Step 9: Generate the combined report
Runs every check into one dated file.

```bash
sudo /usr/local/sbin/microfinance-monitoring/db-admin-health-report.sh
ls -l /var/log/microfinance-monitoring/
sudo cat /var/log/microfinance-monitoring/db-admin-health-$(date +%F).txt
```

**Check:** A report file named with today's date.

## Step 10: Review the logs
Logs grow with every run.

```bash
sudo ls -lh /var/log/microfinance-monitoring/
sudo tail -n 20 /var/log/microfinance-monitoring/replication-health.log
sudo grep -c '===' /var/log/microfinance-monitoring/system-health.log
sudo du -sh /var/log/microfinance-monitoring
```

**Check:** Each log contains one block per run.

## Step 11: Rotate the logs
Stops the logs growing forever.

```bash
sudo cp monitoring/logrotate-microfinance-monitoring /etc/logrotate.d/microfinance-monitoring
sudo logrotate -d /etc/logrotate.d/microfinance-monitoring
cat /etc/logrotate.d/microfinance-monitoring
```

**Check:** The debug run shows no errors (`-d` changes nothing).

## Step 12: Optionally schedule the report
Only do this if you want it. Do not claim scheduled monitoring in the README unless you enable it.

```bash
cat monitoring/cron-microfinance-monitoring.example
sudo cp monitoring/cron-microfinance-monitoring.example /etc/cron.d/microfinance-monitoring
sudo chmod 644 /etc/cron.d/microfinance-monitoring
systemctl is-active cron
```

**Check:** Skip these commands if you prefer manual runs.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `10-monitor-account-grants.png` | Step 1: monitoring account grants |
| `10-scripts-installed.png` | Step 3: script list and syntax check |
| `10-system-health.png` | Step 4: system health run |
| `10-disk-warning-test.png` | Step 5: OK and WARNING runs |
| `10-replication-health-ok.png` | Step 7 on the replica |
| `10-replication-health-attention.png` | Step 8: detects stopped replication |
| `10-health-report.png` | Step 9: combined report |
| `10-log-listing.png` | Step 10: log files |

## Notes and common problems
- `Access denied` in the replication or connection check: confirm the option file path and password.
- The replication check prints nothing special on the primary because it is not a replica; that is expected.
- Keep the scripts' names and behaviour in the README consistent with what you actually installed.
