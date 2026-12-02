# Microfinance Core Banking – MySQL Database Administration Lab

A hands-on **MySQL DBA and Linux system administration lab** built around a simulated microfinance core-banking database. It is a practical learning project, **not a production banking system**.

## What this project demonstrates

| Area | What was done |
|---|---|
| Infrastructure | Two Ubuntu Server VMs on Oracle VirtualBox (NAT + host-only network 192.168.56.0/24), SSH from Windows PowerShell |
| Database design | `microfinance_core` with 10 InnoDB tables, primary/foreign keys and constraints |
| SQL programming | Stored procedures `sp_deposit`, `sp_withdraw`, `sp_loan_payment` |
| Security | Roles `microfinance_admin`, `branch_manager`, `cashier`, `loan_officer`, `auditor` with least-privilege grants |
| Replication | MySQL 8.4 GTID source–replica replication |
| Backup & recovery | `mysqldump` backup script, compression, daily schedule, 7-day retention, restore test into a separate database |
| Performance | 10,000-row test table, `EXPLAIN` / `EXPLAIN ANALYZE`, composite index, slow-query log |
| Monitoring | Bash health-check scripts for system, replication, connections and disk |
| Disaster recovery | Manual failover and reverse GTID replication |

## Environment

- Host: Windows 11, 16 GB RAM, SSD, Oracle VirtualBox
- Guests: 2 × Ubuntu Server (about 3 GB RAM each), MySQL 8.4.13

## Architecture

**Original topology**

| Host | IP | server-id | Role |
|---|---|---|---|
| mf-db-primary | 192.168.56.10 | 1 | Primary |
| mf-db-replica | 192.168.56.11 | 2 | Replica |

**After manual failover**

| Host | IP | server-id | Role | read_only / super_read_only |
|---|---|---|---|---|
| mf-db-replica | 192.168.56.11 | 2 | Active primary | OFF / OFF |
| mf-db-primary | 192.168.56.10 | 1 | Replica | ON / ON |

Details: [docs/architecture.md](docs/architecture.md)

## Milestones

1. [Infrastructure setup](docs/milestones/01-infrastructure-setup.md)
2. [Ubuntu Server administration](docs/milestones/02-ubuntu-server-administration.md)
3. [MySQL installation and configuration](docs/milestones/03-mysql-installation-configuration.md)
4. [Database design and implementation](docs/milestones/04-database-design-implementation.md)
5. [SQL and stored procedures](docs/milestones/05-sql-and-stored-procedures.md)
6. [Database security and RBAC](docs/milestones/06-database-security-rbac.md)
7. [GTID replication](docs/milestones/07-gtid-replication.md)
8. [Backup and recovery](docs/milestones/08-backup-and-recovery.md)
9. [Performance optimization](docs/milestones/09-performance-optimization.md)
10. [Monitoring and health checks](docs/milestones/10-monitoring-and-health-checks.md)
11. [Disaster recovery and manual failover](docs/milestones/11-disaster-recovery-failover.md)

## Repository layout

| Folder | Contents |
|---|---|
| `database/` | Schema, sample data, stored procedures, opening transactions |
| `security/` | Roles, lab accounts and grants |
| `replication/` | GTID setup, health checks, manual failover |
| `backup-recovery/` | Backup script, restore test, cron entry |
| `performance/` | 10,000-row test data, EXPLAIN scripts, composite index, slow-query log |
| `monitoring/` | Bash health-check scripts |
| `server-config/` | `mysqld.cnf` examples, netplan, UFW rules |
| `tests/` | Procedure, invalid-transaction and RBAC tests |
| `docs/` | Milestone write-ups, runbooks, architecture, verification checklist |
| `screenshots/original/` | Unedited screenshots from the lab VMs |

## Reproduce the database

```bash
mysql -u root -p < database/schema/01_create_database.sql
mysql -u root -p < database/schema/02_create_tables.sql
mysql -u root -p < database/sample-data/01_sample_data.sql
mysql -u root -p < database/procedures/01_stored_procedures.sql
mysql -u root -p < database/transactions/01_opening_deposits.sql
mysql -u root -p < security/01_roles_and_users.sql   # change the placeholder passwords first
```

Then run the files in `tests/`. Passwords in this repository are placeholders; use your own and never commit real ones.

## Limitations (stated honestly)

- Lab environment on virtual machines, not production hardware.
- Failover was **manual**. There is no automatic failover or high-availability tooling.
- Replication is asynchronous; no zero-data-loss guarantee and no split-brain protection.
- Monitoring uses local Bash scripts and logs; there is no external alerting.

See [docs/limitations-and-future-work.md](docs/limitations-and-future-work.md).

## Evidence policy

Terminal evidence in `screenshots/original/` consists of genuine, unedited screenshots captured during the lab. Where a milestone has no screenshot yet, it is marked as still to be added. Command text is never edited or embellished.

## Author

Birendra Bist, BE Information Technology, NEC-registered engineer.
