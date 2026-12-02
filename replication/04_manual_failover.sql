-- MANUAL failover (no automation). Original: primary=mf-db-primary (192.168.56.10), replica=mf-db-replica (192.168.56.11).
-- Pre-check: on the replica, replication is healthy and Seconds_Behind_Source = 0, and writes on the old primary are stopped.

-- === STEP 0: on mf-db-primary (old primary): stop writes, note the GTID set ===
SET GLOBAL read_only = ON;
SET GLOBAL super_read_only = ON;
SELECT @@gtid_executed;
-- On mf-db-replica, wait until it has applied everything (replace the quoted value with the set above):
-- SELECT WAIT_FOR_EXECUTED_GTID_SET('<paste @@gtid_executed from the old primary>', 30);   -- returns 0 when caught up

-- === STEP 1: on mf-db-replica (becomes the new primary) ===
STOP REPLICA;
RESET REPLICA ALL;
SET GLOBAL super_read_only = OFF;
SET GLOBAL read_only = OFF;
-- Write test
CREATE TABLE IF NOT EXISTS microfinance_core.failover_test (
  id INT AUTO_INCREMENT PRIMARY KEY,
  test_message VARCHAR(100),
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO microfinance_core.failover_test (test_message)
  VALUES ('Failover test: Replica successfully promoted to Primary');
SELECT * FROM microfinance_core.failover_test;

-- === STEP 2: on mf-db-primary (becomes a replica of 192.168.56.11) ===
SET GLOBAL read_only = ON;
SET GLOBAL super_read_only = ON;
STOP REPLICA;
CHANGE REPLICATION SOURCE TO
  SOURCE_HOST = '192.168.56.11',
  SOURCE_USER = 'repl_user',
  SOURCE_PASSWORD = 'ChangeMe!Repl01',
  SOURCE_AUTO_POSITION = 1,
  GET_SOURCE_PUBLIC_KEY = 1;
START REPLICA;
SHOW REPLICA STATUS\G

-- Note: repl_user must also exist on mf-db-replica (it replicates from the original source, so it normally does).
