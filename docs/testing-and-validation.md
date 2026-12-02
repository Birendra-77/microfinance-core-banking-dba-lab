# Testing and validation

Verified results recorded so far:

- Backup restore test: restored into a separate test database; verified **11 tables, 94 records and 3 stored procedures**.
- Final replication check after failover: `Replica_IO_Running: Yes`, `Replica_SQL_Running: Yes`, `Seconds_Behind_Source: 0`, `Last_IO_Errno: 0`, `Last_SQL_Errno: 0`, `Auto_Position: 1`.
- RBAC: allowed and restricted operations were tested per role.

> **Evidence status:** _Original screenshots from the lab VMs still to be added for this item (see `screenshots/original/`). Test results from running the repository files are in `tests/sandbox-validation-output.txt`._
