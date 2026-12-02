-- Role-based access control for microfinance_core (least privilege).
-- Lab passwords below are placeholders. Change them and never commit real ones.

CREATE ROLE IF NOT EXISTS
  'microfinance_admin','branch_manager','cashier','loan_officer','auditor';

-- Administrator: full control of the application database only.
GRANT ALL PRIVILEGES ON microfinance_core.* TO 'microfinance_admin';

-- Branch manager: read everything, maintain members and accounts, run procedures.
GRANT SELECT ON microfinance_core.* TO 'branch_manager';
GRANT INSERT, UPDATE ON microfinance_core.members TO 'branch_manager';
GRANT INSERT, UPDATE ON microfinance_core.savings_accounts TO 'branch_manager';
GRANT EXECUTE ON PROCEDURE microfinance_core.sp_deposit TO 'branch_manager';
GRANT EXECUTE ON PROCEDURE microfinance_core.sp_withdraw TO 'branch_manager';
GRANT EXECUTE ON PROCEDURE microfinance_core.sp_loan_payment TO 'branch_manager';

-- Cashier: look up members and accounts, post deposits and withdrawals.
GRANT SELECT ON microfinance_core.members TO 'cashier';
GRANT SELECT ON microfinance_core.savings_accounts TO 'cashier';
GRANT SELECT ON microfinance_core.savings_transactions TO 'cashier';
GRANT EXECUTE ON PROCEDURE microfinance_core.sp_deposit TO 'cashier';
GRANT EXECUTE ON PROCEDURE microfinance_core.sp_withdraw TO 'cashier';

-- Loan officer: manage loans and installments, post loan payments.
GRANT SELECT ON microfinance_core.members TO 'loan_officer';
GRANT SELECT, INSERT, UPDATE ON microfinance_core.loans TO 'loan_officer';
GRANT SELECT, INSERT, UPDATE ON microfinance_core.loan_installments TO 'loan_officer';
GRANT SELECT ON microfinance_core.loan_payments TO 'loan_officer';
GRANT EXECUTE ON PROCEDURE microfinance_core.sp_loan_payment TO 'loan_officer';

-- Auditor: read-only, including the audit log.
GRANT SELECT ON microfinance_core.* TO 'auditor';

-- Lab accounts (one per role).
CREATE USER IF NOT EXISTS 'lab_admin'@'localhost'        IDENTIFIED BY 'ChangeMe!Admin01';
CREATE USER IF NOT EXISTS 'lab_manager'@'localhost'      IDENTIFIED BY 'ChangeMe!Mgr01';
CREATE USER IF NOT EXISTS 'lab_cashier'@'localhost'      IDENTIFIED BY 'ChangeMe!Cash01';
CREATE USER IF NOT EXISTS 'lab_loan_officer'@'localhost' IDENTIFIED BY 'ChangeMe!Loan01';
CREATE USER IF NOT EXISTS 'lab_auditor'@'localhost'      IDENTIFIED BY 'ChangeMe!Audit01';

GRANT 'microfinance_admin' TO 'lab_admin'@'localhost';
GRANT 'branch_manager'     TO 'lab_manager'@'localhost';
GRANT 'cashier'            TO 'lab_cashier'@'localhost';
GRANT 'loan_officer'       TO 'lab_loan_officer'@'localhost';
GRANT 'auditor'            TO 'lab_auditor'@'localhost';

SET DEFAULT ROLE ALL TO
  'lab_admin'@'localhost','lab_manager'@'localhost','lab_cashier'@'localhost',
  'lab_loan_officer'@'localhost','lab_auditor'@'localhost';
