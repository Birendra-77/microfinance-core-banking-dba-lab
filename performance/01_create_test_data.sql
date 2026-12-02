USE microfinance_core;
DROP TABLE IF EXISTS performance_test_transactions;
CREATE TABLE performance_test_transactions (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id  INT UNSIGNED NOT NULL,
  txn_type    ENUM('DEPOSIT','WITHDRAWAL') NOT NULL,
  amount      DECIMAL(14,2) NOT NULL,
  created_at  DATETIME NOT NULL,
  PRIMARY KEY (id)
) ENGINE=InnoDB;

-- 10,000 synthetic rows spread across 6 accounts and about 200 days.
SET SESSION cte_max_recursion_depth = 10000;
INSERT INTO performance_test_transactions (account_id, txn_type, amount, created_at)
WITH RECURSIVE seq AS (
  SELECT 1 AS n UNION ALL SELECT n + 1 FROM seq WHERE n < 10000
)
SELECT 1 + (n MOD 6),
       IF(n MOD 3 = 0, 'WITHDRAWAL', 'DEPOSIT'),
       ROUND(100 + (n * 37 MOD 9900), 2),
       TIMESTAMP('2024-01-01 00:00:00') + INTERVAL (n * 17 MOD 17280) MINUTE
FROM seq;

SELECT COUNT(*) AS performance_rows FROM performance_test_transactions;
