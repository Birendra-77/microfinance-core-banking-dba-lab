# Duplicate-index replication error: how to inspect it

Symptom: `Replica_SQL_Running: No` and `Last_SQL_Error` mentions a duplicate key name for an index.

1. Read the error: `SHOW REPLICA STATUS\G` (`Last_SQL_Errno`, `Last_SQL_Error`).
2. Confirm the index already exists on the replica: `SHOW INDEX FROM <table>;`
3. Only if the index is present and identical, restart the SQL thread: `START REPLICA SQL_THREAD;` (or `START REPLICA;`).
4. Verify `Replica_IO_Running: Yes`, `Replica_SQL_Running: Yes`, `Last_SQL_Errno: 0`.

Never skip a transaction without first checking that the data on both servers is the same.
