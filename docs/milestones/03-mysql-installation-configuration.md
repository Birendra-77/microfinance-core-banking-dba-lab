# Milestone 3: MySQL Installation and Configuration

## Objective
Install MySQL 8.4 on both servers, confirm the service, review the configuration, allow the host-only network to connect, and create an administrative account.

**Where to run:** SSH session on each server.

## Before you start
- Milestones 1 and 2 finished.
- Replace passwords with your own. Never commit them to Git.

## Step 1: Install MySQL
Run on both servers.

```bash
sudo apt update
sudo apt install -y mysql-server
```

**Check:** Installation finishes without errors.

## Step 2: Verify the version
Expect 8.4.x.

```bash
mysql --version
mysqld --version
sudo mysql -e "SELECT VERSION();"
```

**Check:** Version starts with 8.4.

## Step 3: Verify the service
MySQL should be running and start at boot.

```bash
sudo systemctl status mysql
systemctl is-enabled mysql
systemctl is-active mysql
```

**Check:** `active (running)` and `enabled`.

## Step 4: Check the listening port
By default MySQL listens on localhost only.

```bash
sudo ss -tlnp | grep 3306
```

**Check:** Before step 7 it shows 127.0.0.1:3306.

## Step 5: Log in and inspect defaults
Root uses socket authentication on Ubuntu.

```bash
sudo mysql -e "SHOW DATABASES;"
sudo mysql -e "SELECT user, host, plugin FROM mysql.user;"
sudo mysql -e "SELECT @@datadir, @@port, @@socket;"
sudo mysql -e "SELECT @@server_id, @@server_uuid;"
```

**Check:** Default accounts are listed; `root` uses `auth_socket`.

## Step 6: Inspect the configuration files
Know where settings live before changing anything.

```bash
ls /etc/mysql/ /etc/mysql/mysql.conf.d/
sudo grep -v -E '^\s*(#|$)' /etc/mysql/mysql.conf.d/mysqld.cnf
sudo cp /etc/mysql/mysql.conf.d/mysqld.cnf /etc/mysql/mysql.conf.d/mysqld.cnf.bak
```

**Check:** The active settings are listed and a backup copy exists.

## Step 7: Allow connections on the host-only address
Set the server's own IP (`.10` on the primary, `.11` on the replica).

```bash
sudo sed -i 's/^bind-address.*/bind-address = 192.168.56.10/' /etc/mysql/mysql.conf.d/mysqld.cnf
sudo grep -n '^bind-address' /etc/mysql/mysql.conf.d/mysqld.cnf
sudo systemctl restart mysql
sudo ss -tlnp | grep 3306
sudo mysql -e "SELECT @@bind_address;"
```

**Check:** MySQL now listens on 192.168.56.10:3306.

## Step 8: Create the administrative account
Used for the lab instead of root. Replace the placeholder password.

```sql
sudo mysql -e "CREATE USER 'dba_admin'@'localhost' IDENTIFIED BY 'ChangeMe!Dba01';"
sudo mysql -e "GRANT ALL PRIVILEGES ON *.* TO 'dba_admin'@'localhost' WITH GRANT OPTION;"
sudo mysql -e "SHOW GRANTS FOR 'dba_admin'@'localhost'\G"
mysql -u dba_admin -p -e "SELECT CURRENT_USER(), @@hostname;"
```

**Check:** The login prints `dba_admin@localhost`. Use `\G` so the long grant list stays readable.

## Step 9: Check logs
Know where errors appear.

```bash
sudo ls -l /var/log/mysql/
sudo tail -n 20 /var/log/mysql/error.log
sudo journalctl -u mysql --no-pager -n 20
```

**Check:** No ERROR lines after the restart.

## Step 10: Check the data directory
Record size and ownership.

```bash
sudo du -sh /var/lib/mysql
sudo ls -ld /var/lib/mysql
sudo cat /var/lib/mysql/auto.cnf
```

**Check:** `auto.cnf` holds this server's UUID. The two servers must have different UUIDs; if they match (cloned VM), see the notes.

## Step 11: Test restart behaviour
Confirm the service recovers.

```bash
sudo systemctl stop mysql
sudo systemctl status mysql
sudo systemctl start mysql
sudo systemctl status mysql
```

**Check:** Stopped, then active again.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `03-mysql-version-service-status.png` | Already captured: version and service status |
| `03-mysql-user-table.png` | Already captured: default accounts |
| `03-bind-address-listening.png` | Step 7: `ss -tlnp` showing 192.168.56.x:3306 |
| `03-dba-admin-login.png` | Step 8: login as `dba_admin` |
| `03-auto-cnf-uuid-both-servers.png` | Step 10 on both servers, showing different UUIDs |

## Notes and common problems
- If both servers show the same `server_uuid`, stop MySQL on the replica, run `sudo rm /var/lib/mysql/auto.cnf`, then start it; MySQL creates a new UUID. Do this before replication.
- If MySQL will not restart after editing the config, restore the `.bak` file and read `journalctl -u mysql`.

## Original screenshots

**`mysql --version` (8.4.13-0ubuntu0.26.04.2) and `systemctl status mysql`: active (running), status "Server is operational".**

![`mysql --version` (8.4.13-0ubuntu0.26.04.2) and `systemctl s](../../screenshots/original/03-mysql-version-service-status.png)

**`SELECT user, host, plugin FROM mysql.user;` showing the default accounts after installation.**

![`SELECT user, host, plugin FROM mysql.user;` showing the def](../../screenshots/original/03-mysql-user-table.png)

> More original screenshots for this milestone are still to be added.
