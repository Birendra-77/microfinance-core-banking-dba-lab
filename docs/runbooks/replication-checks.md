# Replication checks

Run `replication/03_check_replication.sql` on the replica, or `monitoring/replication-health.sh`.

Healthy: `Replica_IO_Running: Yes`, `Replica_SQL_Running: Yes`, `Seconds_Behind_Source: 0`, `Last_IO_Errno: 0`, `Last_SQL_Errno: 0`, `Auto_Position: 1`.
