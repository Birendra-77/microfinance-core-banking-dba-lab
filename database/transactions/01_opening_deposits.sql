USE microfinance_core;
-- Opening balances and a few sample transactions, posted through the procedures.
CALL sp_deposit('SA-1001', 5000.00, 2, 'Opening deposit');
CALL sp_deposit('SA-1002', 7500.00, 2, 'Opening deposit');
CALL sp_deposit('SA-1003', 3000.00, 2, 'Opening deposit');
CALL sp_deposit('SA-1004', 12000.00, 4, 'Opening deposit');
CALL sp_deposit('SA-1005', 2500.00, 4, 'Opening deposit');
CALL sp_deposit('SA-1006', 9000.00, 4, 'Opening deposit');
CALL sp_withdraw('SA-1002', 1500.00, 2, 'Cash withdrawal');
CALL sp_loan_payment('LN-2001', 10500.00, 3);
