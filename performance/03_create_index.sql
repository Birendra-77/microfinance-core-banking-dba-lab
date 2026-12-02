USE microfinance_core;
CREATE INDEX idx_perf_account_created
  ON performance_test_transactions (account_id, created_at DESC);
SHOW INDEX FROM performance_test_transactions;
