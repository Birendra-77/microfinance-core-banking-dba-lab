# Manual failover

Follow `replication/04_manual_failover.sql` in order:
1. Stop writes on the old primary and confirm the replica is caught up (`Seconds_Behind_Source: 0`).
2. On the replica: `STOP REPLICA; RESET REPLICA ALL;`, turn off `super_read_only` and `read_only`, run a write test.
3. On the old primary: turn on `read_only` and `super_read_only`, point it at the new primary with `SOURCE_AUTO_POSITION = 1`, `START REPLICA;`.
4. Verify both threads are running with no errors.

This is a manual procedure, not automatic failover or high availability.
