# One-week plan

Each milestone guide has about 20 to 60 commands. Run them in order, take the screenshots listed at the end of each guide, and paste any output you want checked.

| Day | Milestones | Time | End-of-day checks |
|---|---|---|---|
| 1 | 1 Infrastructure, 2 Ubuntu administration | 3 to 4 h | Both VMs reachable by SSH key; snapshots taken |
| 2 | 3 MySQL installation, 4 Database design | 3 to 4 h | `SHOW TABLES` matches the repo; constraint errors captured |
| 3 | 5 Stored procedures, 6 Security and RBAC | 4 h | Rollback proof and allowed/denied tests captured |
| 4 | 7 GTID replication | 4 h | Both threads `Yes`, lag 0, data visible on the replica |
| 5 | 8 Backup and recovery | 3 h | Restore counts match the live database; retention test captured |
| 6 | 9 Performance, 10 Monitoring | 4 h | Plans before and after the index; ATTENTION test captured |
| 7 | 11 Failover, then review and publish | 4 h | Final topology captured; passwords removed; `evidence-checklist.md` complete |

Rules:
- Take a VirtualBox snapshot before Milestones 7 and 11.
- Use the same terminal font and window size for every screenshot, with the full prompt visible.
- Compare each live result with the files in this repository (`verification-checklist.md`) and update the repository if your server differs.
- Never commit real passwords or backup files.
