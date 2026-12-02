# Completed work summary

| # | Milestone | Outcome |
|---|---|---|
| 1 | Infrastructure setup | Two Ubuntu VMs with NAT and host-only networking |
| 2 | Ubuntu administration | Static host-only IPs, SSH from PowerShell |
| 3 | MySQL install/config | MySQL 8.4.13 on both servers |
| 4 | Database design | `microfinance_core`, 10 tables, keys and constraints |
| 5 | Stored procedures | `sp_deposit`, `sp_withdraw`, `sp_loan_payment` |
| 6 | Security / RBAC | 5 roles, lab accounts, allowed and denied tests |
| 7 | GTID replication | Source-replica replication verified |
| 8 | Backup & recovery | Script, compression, daily schedule, 7-day retention, restore test (11 tables, 94 records, 3 stored procedures) |
| 9 | Performance | 10,000-row dataset, EXPLAIN ANALYZE, composite index, slow-query log |
| 10 | Monitoring | Bash scripts and reports under /var/log/microfinance-monitoring |
| 11 | DR / failover | Manual failover and reverse GTID replication |
