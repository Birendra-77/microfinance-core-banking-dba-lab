-- Run on the SOURCE (mf-db-primary, 192.168.56.10). Requires log_bin, gtid_mode=ON, enforce_gtid_consistency=ON
-- (see server-config/primary/mysqld.cnf.example).
CREATE USER IF NOT EXISTS 'repl_user'@'192.168.56.%' IDENTIFIED BY 'ChangeMe!Repl01';
GRANT REPLICATION SLAVE ON *.* TO 'repl_user'@'192.168.56.%';

SHOW BINARY LOG STATUS;
SELECT @@server_id, @@gtid_mode, @@enforce_gtid_consistency, @@log_bin;
