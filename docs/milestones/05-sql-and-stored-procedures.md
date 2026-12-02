# Milestone 5: SQL and Stored Procedures

## Objective
Create and test `sp_deposit`, `sp_withdraw` and `sp_loan_payment`, which validate input, change balances inside transactions, and write to `audit_logs`.

**Where to run:** SSH session on `mf-db-primary`, in the repository folder.

## Before you start
- Milestone 4 finished.
- Run `database/transactions/01_opening_deposits.sql` only once. Running it again adds the deposits a second time.

## Step 1: Create the procedures
Load the three procedures.

```bash
sudo mysql < database/procedures/01_stored_procedures.sql
```

**Check:** No errors.

## Step 2: List the procedures
Two ways to see them.

```sql
sudo mysql -e "SHOW PROCEDURE STATUS WHERE Db='microfinance_core';"
sudo mysql -e "SELECT routine_name, routine_type FROM information_schema.routines WHERE routine_schema='microfinance_core' ORDER BY routine_name;"
```

**Check:** Three procedures: `sp_deposit`, `sp_loan_payment`, `sp_withdraw`.

## Step 3: Read a procedure definition
Show the stored code.

```sql
sudo mysql -e "SHOW CREATE PROCEDURE microfinance_core.sp_deposit\G"
sudo mysql -e "SHOW CREATE PROCEDURE microfinance_core.sp_withdraw\G"
sudo mysql -e "SHOW CREATE PROCEDURE microfinance_core.sp_loan_payment\G"
```

**Check:** The full code of each procedure is printed.

## Step 4: Post the opening deposits (once only)
Creates starting balances through the procedure.

```sql
sudo mysql < database/transactions/01_opening_deposits.sql
sudo mysql -e "SELECT account_no, balance FROM microfinance_core.savings_accounts ORDER BY account_no;"
```

**Check:** All six accounts have balances.

## Step 5: Test a deposit
Check the balance before and after.

```sql
sudo mysql -e "SELECT balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1005';"
sudo mysql -e "CALL microfinance_core.sp_deposit('SA-1005', 500.00, 4, 'deposit test');"
sudo mysql -e "SELECT balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1005';"
sudo mysql -e "SELECT txn_id, txn_type, amount, balance_after FROM microfinance_core.savings_transactions ORDER BY txn_id DESC LIMIT 3;"
```

**Check:** Balance rises by 500.00 and a `DEPOSIT` row appears.

## Step 6: Test a withdrawal
Same pattern for withdrawals.

```sql
sudo mysql -e "CALL microfinance_core.sp_withdraw('SA-1005', 200.00, 4, 'withdraw test');"
sudo mysql -e "SELECT balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1005';"
sudo mysql -e "SELECT txn_id, txn_type, amount, balance_after FROM microfinance_core.savings_transactions ORDER BY txn_id DESC LIMIT 3;"
```

**Check:** Balance falls by 200.00 and a `WITHDRAWAL` row appears.

## Step 7: Test loan payments (partial, then full)
LN-2002 installment 1 is 21000.00. Pay part, then the rest.

```sql
sudo mysql -e "SELECT installment_no, amount_due, amount_paid, status FROM microfinance_core.loan_installments WHERE loan_id=2 ORDER BY installment_no;"
sudo mysql -e "CALL microfinance_core.sp_loan_payment('LN-2002', 10000.00, 3);"
sudo mysql -e "SELECT installment_no, amount_due, amount_paid, status FROM microfinance_core.loan_installments WHERE loan_id=2 ORDER BY installment_no;"
sudo mysql -e "CALL microfinance_core.sp_loan_payment('LN-2002', 11000.00, 3);"
sudo mysql -e "SELECT installment_no, amount_due, amount_paid, status FROM microfinance_core.loan_installments WHERE loan_id=2 ORDER BY installment_no;"
sudo mysql -e "SELECT payment_id, loan_id, installment_id, amount FROM microfinance_core.loan_payments ORDER BY payment_id;"
```

**Check:** Installment 1 goes `PENDING`, `PARTIAL`, then `PAID`.

## Step 8: Review the audit log
Every procedure call is logged.

```sql
sudo mysql -e "SELECT log_id, db_user, action, record_id, details FROM microfinance_core.audit_logs ORDER BY log_id DESC LIMIT 10;"
```

**Check:** Deposit, withdrawal and loan-payment entries.

## Step 9: Run the invalid-transaction tests
Each call is EXPECTED to fail; the script prints MySQL's error.

```bash
./tests/02_invalid_transaction_tests.sh
sudo mysql -e "CALL microfinance_core.sp_withdraw('SA-1001', 999999.00, 2, 'must fail');"
sudo mysql -e "CALL microfinance_core.sp_deposit('SA-1001', -50.00, 2, 'must fail');"
```

**Check:** Errors such as `Insufficient balance` and `Deposit amount must be greater than zero`. Add `-uroot -p` to the script if your login needs it.

## Step 10: Prove a failed call changes nothing
Rollback check: the balance must be identical before and after a failed withdrawal.

```sql
sudo mysql -e "SELECT balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1001';"
sudo mysql -e "CALL microfinance_core.sp_withdraw('SA-1001', 999999.00, 2, 'rollback test');"
sudo mysql -e "SELECT balance FROM microfinance_core.savings_accounts WHERE account_no='SA-1001';"
```

**Check:** Both SELECTs show the same balance.

## Step 11: Check ledger consistency and run reports
The balance must equal deposits minus withdrawals.

```sql
sudo mysql < tests/01_procedure_tests.sql
sudo mysql -e "SELECT a.account_no, a.balance, SUM(IF(t.txn_type='DEPOSIT', t.amount, -t.amount)) AS ledger_total FROM microfinance_core.savings_accounts a JOIN microfinance_core.savings_transactions t ON t.account_id = a.account_id GROUP BY a.account_id, a.account_no, a.balance;"
sudo mysql -e "SELECT b.branch_name, SUM(a.balance) AS total_savings FROM microfinance_core.savings_accounts a JOIN microfinance_core.members m ON m.member_id = a.member_id JOIN microfinance_core.branches b ON b.branch_id = m.branch_id GROUP BY b.branch_name;"
sudo mysql -e "SELECT l.loan_no, i.installment_no, i.due_date, i.amount_due - i.amount_paid AS outstanding FROM microfinance_core.loan_installments i JOIN microfinance_core.loans l ON l.loan_id = i.loan_id WHERE i.status <> 'PAID' ORDER BY i.due_date;"
```

**Check:** `balance` equals `ledger_total` for every account.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `05-procedure-list.png` | Step 2: the three procedures |
| `05-show-create-procedure.png` | Step 3: one procedure definition |
| `05-deposit-before-after.png` | Step 5: deposit test |
| `05-loan-payment-partial-full.png` | Step 7: installment status changes |
| `05-audit-log.png` | Step 8: audit entries |
| `05-invalid-transactions.png` | Step 9: expected errors |
| `05-rollback-proof.png` | Step 10: balance unchanged after a failed call |
| `05-ledger-consistency.png` | Step 11: balance equals ledger total |

## Notes and common problems
- If `CREATE PROCEDURE` fails with a delimiter error, run the file with `sudo mysql < file`, not by pasting into the shell.
- Procedure code in this repository is the reference version; if yours differs, replace the file with the output of `SHOW CREATE PROCEDURE`.
