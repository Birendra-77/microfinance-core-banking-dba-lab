# Evidence checklist

Every screenshot below must be a genuine, unedited capture from your terminal. Tick them off as you take them and save them in `screenshots/original/`.

| Milestone | File | Must show | Status |
|---|---|---|---|
| Milestone 1 | `01-virtualbox-vm-resources.png` | PowerShell output of step 3 (memory and CPUs of both VMs) | to capture |
| Milestone 1 | `01-virtualbox-network-adapters.png` | Output of step 4 (NAT plus host-only adapters) | to capture |
| Milestone 1 | `01-vm-os-and-resources.png` | Output of step 6 inside the VM | to capture |
| Milestone 1 | `01-ip-br-addr-and-internet-ping.png` | Already captured: interfaces and internet ping | captured |
| Milestone 1 | `01-host-to-vm-connectivity.png` | Output of step 10 from Windows | to capture |
| Milestone 2 | `02-hostname-change-ssh-socket.png` | Already captured: hostname change and `ssh.socket` | captured |
| Milestone 2 | `02-netplan-host-only-static-ip.png` | Already captured: netplan with the static address | captured |
| Milestone 2 | `02-ping-192-168-56-10-from-vm.png` | Already captured: ping test | captured |
| Milestone 2 | `02-replica-ping-primary.png` | Already captured: ping from the replica | captured |
| Milestone 2 | `02-replica-netplan.png` | Netplan file on mf-db-replica (.11) | to capture |
| Milestone 2 | `02-powershell-ssh-key-login.png` | Step 8: key login from PowerShell with no password prompt | to capture |
| Milestone 2 | `02-etc-hosts.png` | Step 2: `getent hosts` output | to capture |
| Milestone 3 | `03-mysql-version-service-status.png` | Already captured: version and service status | captured |
| Milestone 3 | `03-mysql-user-table.png` | Already captured: default accounts | captured |
| Milestone 3 | `03-bind-address-listening.png` | Step 7: `ss -tlnp` showing 192.168.56.x:3306 | to capture |
| Milestone 3 | `03-dba-admin-login.png` | Step 8: login as `dba_admin` | to capture |
| Milestone 3 | `03-auto-cnf-uuid-both-servers.png` | Step 10 on both servers, showing different UUIDs | to capture |
| Milestone 4 | `04-show-tables-and-engines.png` | Step 5: table list, count and engines | to capture |
| Milestone 4 | `04-describe-tables.png` | Step 6: `DESCRIBE` output | to capture |
| Milestone 4 | `04-foreign-keys-and-checks.png` | Step 7: foreign keys and CHECK constraints | to capture |
| Milestone 4 | `04-row-counts.png` | Step 8: row counts | to capture |
| Milestone 4 | `04-join-queries.png` | Step 9: relationship queries | to capture |
| Milestone 4 | `04-constraint-violations.png` | Step 10: the three expected errors | to capture |
| Milestone 5 | `05-procedure-list.png` | Step 2: the three procedures | to capture |
| Milestone 5 | `05-show-create-procedure.png` | Step 3: one procedure definition | to capture |
| Milestone 5 | `05-deposit-before-after.png` | Step 5: deposit test | to capture |
| Milestone 5 | `05-loan-payment-partial-full.png` | Step 7: installment status changes | to capture |
| Milestone 5 | `05-audit-log.png` | Step 8: audit entries | to capture |
| Milestone 5 | `05-invalid-transactions.png` | Step 9: expected errors | to capture |
| Milestone 5 | `05-rollback-proof.png` | Step 10: balance unchanged after a failed call | to capture |
| Milestone 5 | `05-ledger-consistency.png` | Step 11: balance equals ledger total | to capture |
| Milestone 6 | `06-roles-and-accounts.png` | Step 4: accounts and role assignments | to capture |
| Milestone 6 | `06-show-grants-cashier.png` | Step 5: grants of one role (repeat for all five) | to capture |
| Milestone 6 | `06-show-grants-using-role.png` | Step 6: effective privileges of an account | to capture |
| Milestone 6 | `06-rbac-allowed-denied.png` | Step 8: output of the RBAC test script | to capture |
| Milestone 6 | `06-manual-denied-actions.png` | Step 9: denied errors | to capture |
| Milestone 6 | `06-revoke-and-regrant.png` | Step 10: revoke test | to capture |
| Milestone 6 | `06-dba-admin-show-grants.png` | Already captured: `dba_admin` grants (administrative account) | captured |
| Milestone 7 | `07-primary-replication-config.png` | Step 2: the config grep on mf-db-primary | to capture |
| Milestone 7 | `07-replica-replication-config.png` | Step 8: the config grep on mf-db-replica | to capture |
| Milestone 7 | `07-primary-binlog-status.png` | Step 3: GTID and binary log settings | to capture |
| Milestone 7 | `07-repl-user-grants.png` | Step 4: replication account grants | to capture |
| Milestone 7 | `07-replica-status-healthy.png` | Step 11: both threads Yes, lag 0, Auto_Position 1 (capture the full output, not cropped) | to capture |
| Milestone 7 | `07-replication-data-flow.png` | Step 12: same balance on both servers | to capture |
| Milestone 7 | `07-gtid-sets-match.png` | Step 13: GTID sets | to capture |
| Milestone 7 | `07-replica-write-rejected.png` | Step 16: read-only error | to capture |
| Milestone 8 | `08-backup-account-grants.png` | Step 1: `SHOW GRANTS` for `backup_user` | to capture |
| Milestone 8 | `08-backup-script-contents.png` | Step 3: script contents | to capture |
| Milestone 8 | `08-first-backup-run.png` | Step 5: run, file list and log | to capture |
| Milestone 8 | `08-backup-file-check.png` | Step 6: gzip test and contents | to capture |
| Milestone 8 | `08-cron-schedule.png` | Step 7: cron entry | to capture |
| Milestone 8 | `08-retention-test.png` | Step 8: before and after retention | to capture |
| Milestone 8 | `08-restore-verification.png` | Step 9: restore output | to capture |
| Milestone 8 | `08-live-vs-restored-counts.png` | Step 10: matching counts | to capture |
| Milestone 9 | `09-system-resources.png` | Step 1: uptime, memory, disk, top | to capture |
| Milestone 9 | `09-timezone-and-ufw.png` | Steps 2 and 3: time zone and firewall rules | to capture |
| Milestone 9 | `09-explain-before-index.png` | Step 6: full table scan plan | to capture |
| Milestone 9 | `09-create-index.png` | Step 7: index created | to capture |
| Milestone 9 | `09-explain-after-index.png` | Step 8: index lookup plan | to capture |
| Milestone 9 | `09-slow-query-log.png` | Step 9: slow query recorded | to capture |
| Milestone 10 | `10-monitor-account-grants.png` | Step 1: monitoring account grants | to capture |
| Milestone 10 | `10-scripts-installed.png` | Step 3: script list and syntax check | to capture |
| Milestone 10 | `10-system-health.png` | Step 4: system health run | to capture |
| Milestone 10 | `10-disk-warning-test.png` | Step 5: OK and WARNING runs | to capture |
| Milestone 10 | `10-replication-health-ok.png` | Step 7 on the replica | to capture |
| Milestone 10 | `10-replication-health-attention.png` | Step 8: detects stopped replication | to capture |
| Milestone 10 | `10-health-report.png` | Step 9: combined report | to capture |
| Milestone 10 | `10-log-listing.png` | Step 10: log files | to capture |
| Milestone 11 | `11-state-before-failover.png` | Step 1: both servers before the failover | to capture |
| Milestone 11 | `11-old-primary-read-only.png` | Step 4: writes stopped on the old primary | to capture |
| Milestone 11 | `11-wait-for-gtid.png` | Step 5: replica caught up | to capture |
| Milestone 11 | `11-new-primary-writable.png` | Step 6: promoted server settings | to capture |
| Milestone 11 | `11-failover-test-row.png` | Step 7: write test on the new primary | to capture |
| Milestone 11 | `11-reverse-replication-status.png` | Step 10: full replica status on mf-db-primary (not cropped) | to capture |
| Milestone 11 | `11-reverse-data-flow.png` | Step 11: same balance on both servers | to capture |
| Milestone 11 | `11-final-topology.png` | Step 12: both servers' final settings | to capture |
| Milestone 11 | `11-readonly-flags-mf-db-primary.png` | Already captured | captured |
| Milestone 11 | `11-replica-status-failover-test.png` | Already captured (retake uncropped if possible) | captured |

10 captured, 68 still to capture.
