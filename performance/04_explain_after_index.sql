USE microfinance_core;
EXPLAIN SELECT * FROM performance_test_transactions
 WHERE account_id = 3 ORDER BY created_at DESC LIMIT 20;
EXPLAIN ANALYZE SELECT * FROM performance_test_transactions
 WHERE account_id = 3 ORDER BY created_at DESC LIMIT 20;
