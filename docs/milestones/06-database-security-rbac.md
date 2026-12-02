# Milestone 6: Database Security and Role-Based Access Control

## Objective
Create five roles and five lab accounts with least-privilege grants, then prove what each account can and cannot do.

**Where to run:** SSH session on `mf-db-primary`, in the repository folder.

## Before you start
- Milestones 4 and 5 finished.
- Edit the placeholder passwords in `security/01_roles_and_users.sql` first, and update the same passwords in `tests/03_rbac_tests.sh` while testing. Never commit real passwords.

## Step 1: Read the role design
Know each role's purpose before applying.

```bash
cat security/01_roles_and_users.sql
```

**Check:** Five roles and five lab accounts.

## Step 2: Change the lab passwords
Replace every `ChangeMe!` value.

```bash
cp security/01_roles_and_users.sql /tmp/roles-local.sql
nano /tmp/roles-local.sql
grep -c 'ChangeMe' /tmp/roles-local.sql
```

**Check:** The last command prints 0 once all placeholders are replaced. Run the local copy, not the repository file.

## Step 3: Create the roles and accounts
Apply the edited file.

```bash
sudo mysql < /tmp/roles-local.sql
```

**Check:** No errors.

## Step 4: List accounts and role assignments
Show who exists and which role each account holds.

```sql
sudo mysql -e "SELECT user, host, account_locked, password_expired FROM mysql.user WHERE user LIKE 'lab\_%';"
sudo mysql -e "SELECT from_user AS role, to_user AS account FROM mysql.role_edges;"
sudo mysql -e "SELECT user AS default_role_account, default_role_user FROM mysql.default_roles;"
```

**Check:** Five `lab_` accounts; each is linked to one role with a default role set.

## Step 5: Show the grants of every role
These are the privileges you will explain.

```sql
sudo mysql -e "SHOW GRANTS FOR 'microfinance_admin';"
sudo mysql -e "SHOW GRANTS FOR 'branch_manager';"
sudo mysql -e "SHOW GRANTS FOR 'cashier';"
sudo mysql -e "SHOW GRANTS FOR 'loan_officer';"
sudo mysql -e "SHOW GRANTS FOR 'auditor';"
```

**Check:** The privileges match the table in the milestone summary.

## Step 6: Show an account's effective privileges
`USING` expands the role's privileges.

```sql
sudo mysql -e "SHOW GRANTS FOR 'lab_cashier'@'localhost' USING 'cashier';"
```

**Check:** Lists the cashier role's privileges as applied to the account.

## Step 7: Log in as each account
Confirm the active user and role. Enter the password when asked.

```bash
mysql -u lab_admin -p -e "SELECT CURRENT_USER(), CURRENT_ROLE();"
mysql -u lab_manager -p -e "SELECT CURRENT_USER(), CURRENT_ROLE();"
mysql -u lab_cashier -p -e "SELECT CURRENT_USER(), CURRENT_ROLE();"
mysql -u lab_loan_officer -p -e "SELECT CURRENT_USER(), CURRENT_ROLE();"
mysql -u lab_auditor -p -e "SELECT CURRENT_USER(), CURRENT_ROLE();"
```

**Check:** Each shows its own role.

## Step 8: Test allowed and denied operations
The script runs nine tests; it uses the lab passwords inside the file, so update them first.

```bash
./tests/03_rbac_tests.sh
```

**Check:** Allowed calls succeed; denied calls return `ERROR 1142` or `ERROR 1370`.

## Step 9: Try manual denied actions
Capture a few errors by hand. Each is EXPECTED to fail.

```bash
mysql -u lab_cashier -p microfinance_core -e "SELECT * FROM loans;"
mysql -u lab_loan_officer -p microfinance_core -e "CALL sp_deposit('SA-1001', 10, 2, 'denied');"
mysql -u lab_auditor -p microfinance_core -e "DELETE FROM audit_logs;"
mysql -u lab_manager -p microfinance_core -e "DROP TABLE audit_logs;"
```

**Check:** Each prints `command denied`.

## Step 10: Change a privilege and test it
Revoke, prove it is denied, then restore.

```sql
sudo mysql -e "REVOKE EXECUTE ON PROCEDURE microfinance_core.sp_withdraw FROM 'cashier';"
mysql -u lab_cashier -p microfinance_core -e "CALL sp_withdraw('SA-1003', 10, 2, 'after revoke');"
sudo mysql -e "GRANT EXECUTE ON PROCEDURE microfinance_core.sp_withdraw TO 'cashier';"
mysql -u lab_cashier -p microfinance_core -e "CALL sp_withdraw('SA-1003', 10, 2, 'after re-grant');"
```

**Check:** Denied after the revoke, allowed after the re-grant (open a new connection each time; roles apply at login).

## Step 11: Lock and unlock an account
Show how to disable an account without deleting it.

```sql
sudo mysql -e "ALTER USER 'lab_auditor'@'localhost' ACCOUNT LOCK;"
mysql -u lab_auditor -p -e "SELECT 1;"
sudo mysql -e "ALTER USER 'lab_auditor'@'localhost' ACCOUNT UNLOCK;"
```

**Check:** The locked login fails with `Account is locked`.

## Step 12: Create and remove a temporary account
Show the full account lifecycle.

```sql
sudo mysql -e "CREATE USER 'tmp_user'@'localhost' IDENTIFIED BY 'ChangeMe!Tmp01';"
sudo mysql -e "GRANT SELECT ON microfinance_core.branches TO 'tmp_user'@'localhost';"
sudo mysql -e "SHOW GRANTS FOR 'tmp_user'@'localhost';"
sudo mysql -e "DROP USER 'tmp_user'@'localhost';"
```

**Check:** The grant appears, then the user is gone.

## Step 13: Check that actions were audited
Calls made as lab users were logged by the procedures.

```sql
sudo mysql -e "SELECT db_user, action, record_id FROM microfinance_core.audit_logs ORDER BY log_id DESC LIMIT 8;"
```

**Check:** Rows show `lab_cashier@localhost`.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `06-roles-and-accounts.png` | Step 4: accounts and role assignments |
| `06-show-grants-cashier.png` | Step 5: grants of one role (repeat for all five) |
| `06-show-grants-using-role.png` | Step 6: effective privileges of an account |
| `06-rbac-allowed-denied.png` | Step 8: output of the RBAC test script |
| `06-manual-denied-actions.png` | Step 9: denied errors |
| `06-revoke-and-regrant.png` | Step 10: revoke test |
| `06-dba-admin-show-grants.png` | Already captured: `dba_admin` grants (administrative account) |

## Notes and common problems
- `ERROR 1045 Access denied` means the password is wrong.
- If a role privilege does not seem to apply, make sure the account has a default role (`SET DEFAULT ROLE ALL TO ...`) and reconnect.
- Passwords on the command line (`-p'secret'`) appear in the process list; use the interactive `-p` prompt where you can.

## Original screenshots

**`SHOW GRANTS FOR 'dba_admin'@'localhost';` for the administrative account. (The five microfinance roles still need their own `SHOW GRANTS` screenshots.)**

![`SHOW GRANTS FOR 'dba_admin'@'localhost';` for the administr](../../screenshots/original/06-dba-admin-show-grants.png)

> More original screenshots for this milestone are still to be added.
