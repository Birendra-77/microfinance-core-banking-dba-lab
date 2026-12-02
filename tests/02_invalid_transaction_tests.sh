#!/usr/bin/env bash
# Each call below is EXPECTED to fail. The script prints the error MySQL returns.
# Usage: ./02_invalid_transaction_tests.sh [mysql options, e.g. -uroot]
M="mysql $* microfinance_core"
run() { echo "--- $1"; echo "$2" | $M 2>&1 | sed 's/^/    /'; }
run "withdraw more than balance"   "CALL sp_withdraw('SA-1001', 999999.00, 2, 'should fail');"
run "negative deposit"             "CALL sp_deposit('SA-1001', -50.00, 2, 'should fail');"
run "zero deposit"                 "CALL sp_deposit('SA-1001', 0, 2, 'should fail');"
run "unknown account"              "CALL sp_deposit('SA-9999', 100.00, 2, 'should fail');"
run "loan payment above installment" "CALL sp_loan_payment('LN-2002', 999999.00, 3);"
run "unknown loan"                 "CALL sp_loan_payment('LN-0000', 100.00, 3);"
