-- Run on the REPLICA (mf-db-replica, 192.168.56.11).
-- The replica must start from the same data as the source (restore a dump taken with --single-transaction).
-- The dump does not contain accounts. Create the replication account here WITHOUT writing it to the binary log,
-- so this server can later act as the source (see docs/milestones/07-gtid-replication.md, step 9):
--   SET sql_log_bin=0; CREATE USER IF NOT EXISTS 'repl_user'@'192.168.56.%' IDENTIFIED BY '...'; GRANT REPLICATION SLAVE ON *.* TO 'repl_user'@'192.168.56.%';
STOP REPLICA;
CHANGE REPLICATION SOURCE TO
  SOURCE_HOST = '192.168.56.10',
  SOURCE_USER = 'repl_user',
  SOURCE_PASSWORD = 'ChangeMe!Repl01',
  SOURCE_AUTO_POSITION = 1,
  GET_SOURCE_PUBLIC_KEY = 1;
START REPLICA;
SHOW REPLICA STATUS\G
