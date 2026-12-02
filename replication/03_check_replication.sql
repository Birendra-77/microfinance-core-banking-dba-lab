-- Run on the replica. Healthy replication shows both threads running and no errors.
SHOW REPLICA STATUS\G
-- Fields to read:
--   Replica_IO_Running: Yes        Replica_SQL_Running: Yes
--   Seconds_Behind_Source: 0       Last_IO_Errno: 0     Last_SQL_Errno: 0
--   Retrieved_Gtid_Set / Executed_Gtid_Set    Auto_Position: 1
SELECT @@hostname, @@server_id, @@read_only, @@super_read_only;
