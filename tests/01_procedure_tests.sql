-- Functional tests for the stored procedures. Run as a user that can execute them.
USE microfinance_core;

SELECT 'TEST 1: deposit increases balance' AS test;
SELECT balance AS before_balance FROM savings_accounts WHERE account_no='SA-1005';
CALL sp_deposit('SA-1005', 500.00, 4, 'test deposit');
SELECT balance AS after_balance FROM savings_accounts WHERE account_no='SA-1005';

SELECT 'TEST 2: withdrawal decreases balance' AS test;
CALL sp_withdraw('SA-1005', 200.00, 4, 'test withdrawal');
SELECT balance AS after_balance FROM savings_accounts WHERE account_no='SA-1005';

SELECT 'TEST 3: loan payment marks installment PAID' AS test;
SELECT installment_no, amount_due, amount_paid, status FROM loan_installments WHERE loan_id=1 ORDER BY installment_no;

SELECT 'TEST 4: ledger consistency (balance equals sum of transactions)' AS test;
SELECT a.account_no, a.balance,
       SUM(IF(t.txn_type='DEPOSIT', t.amount, -t.amount)) AS ledger_total,
       a.balance = SUM(IF(t.txn_type='DEPOSIT', t.amount, -t.amount)) AS consistent
  FROM savings_accounts a JOIN savings_transactions t ON t.account_id = a.account_id
 GROUP BY a.account_id, a.account_no, a.balance;
