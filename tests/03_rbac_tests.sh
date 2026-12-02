#!/usr/bin/env bash
# Tests allowed and denied operations per lab account (least privilege).
# Run on the database server (optional: MYSQL_OPTS='-S /path/to/socket'). Passwords are the lab placeholders from security/01_roles_and_users.sql.
t() { # user password label sql
  echo "--- [$1] $3"
  mysql ${MYSQL_OPTS} -u"$1" -p"$2" microfinance_core -e "$4" 2>&1 | grep -v 'Using a password' | sed 's/^/    /'
}
t lab_cashier       'ChangeMe!Cash01'  "ALLOWED  deposit"                   "CALL sp_deposit('SA-1003',100,2,'rbac test');"
t lab_cashier       'ChangeMe!Cash01'  "DENIED   read loans"                "SELECT * FROM loans LIMIT 1;"
t lab_cashier       'ChangeMe!Cash01'  "DENIED   delete members"            "DELETE FROM members WHERE member_id=1;"
t lab_loan_officer  'ChangeMe!Loan01'  "ALLOWED  read loans"                "SELECT loan_no,status FROM loans LIMIT 2;"
t lab_loan_officer  'ChangeMe!Loan01'  "DENIED   deposit"                   "CALL sp_deposit('SA-1003',100,2,'rbac test');"
t lab_auditor       'ChangeMe!Audit01' "ALLOWED  read audit_logs"           "SELECT COUNT(*) AS audit_rows FROM audit_logs;"
t lab_auditor       'ChangeMe!Audit01' "DENIED   update balance"            "UPDATE savings_accounts SET balance=0;"
t lab_manager       'ChangeMe!Mgr01'   "ALLOWED  read everything"           "SELECT COUNT(*) AS members FROM members;"
t lab_manager       'ChangeMe!Mgr01'   "DENIED   drop table"                "DROP TABLE audit_logs;"
