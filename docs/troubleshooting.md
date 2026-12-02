# Troubleshooting

## Duplicate-index replication error (Milestone 11)
After reconfiguring the former primary as a replica, replication stopped on a duplicate-index error. The index was verified to already exist, the error was resolved, replication was restarted and both threads were verified running.

## Slow-query log pointed to a replica-named file
On the original primary the slow log initially pointed to a file named after the replica. It was corrected to `/var/lib/mysql/mf-db-primary-slow.log`, `long_query_time=1` was set and slow-query logging was enabled.

> **Evidence status:** _Original screenshots from the lab VMs still to be added for this item (see `screenshots/original/`). Test results from running the repository files are in `tests/sandbox-validation-output.txt`._
