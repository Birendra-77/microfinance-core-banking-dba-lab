# Milestone 4: Database Design and Implementation

## Objective
Create the `microfinance_core` database with 10 related InnoDB tables, load sample data, and prove the keys and constraints work.

**Where to run:** SSH session on `mf-db-primary` (192.168.56.10), in the repository folder.

## Before you start
- Milestone 3 finished (MySQL running).
- Copy this repository to the server. From PowerShell: `scp -r .\microfinance-core-banking-dba-lab birendra@192.168.56.10:~/`

## Step 1: Open the repository on the server
Confirm the SQL files arrived.

```bash
cd ~/microfinance-core-banking-dba-lab
ls database/schema database/sample-data
wc -l database/schema/02_create_tables.sql
grep -c 'CREATE TABLE' database/schema/02_create_tables.sql
```

**Check:** Two schema files, one sample-data file, and 10 `CREATE TABLE` statements.

## Step 2: Read the design before running it
Know what you are creating; you will be asked to explain it.

```bash
cat database/schema/01_create_database.sql
less database/schema/02_create_tables.sql
```

**Check:** Press `q` to leave `less`.

## Step 3: Create the database, tables and sample data
Run once, in this order.

```bash
sudo mysql < database/schema/01_create_database.sql
sudo mysql < database/schema/02_create_tables.sql
sudo mysql < database/sample-data/01_sample_data.sql
```

**Check:** No error messages.

## Step 4: Verify the database
Check name, character set and collation.

```sql
sudo mysql -e "SHOW DATABASES;"
sudo mysql -e "SELECT schema_name, default_character_set_name, default_collation_name FROM information_schema.schemata WHERE schema_name='microfinance_core';"
```

**Check:** `microfinance_core` uses `utf8mb4`.

## Step 5: List the tables and engines
All tables should be InnoDB.

```sql
sudo mysql -e "USE microfinance_core; SHOW TABLES;"
sudo mysql -e "SELECT COUNT(*) AS table_count FROM information_schema.tables WHERE table_schema='microfinance_core' AND table_type='BASE TABLE';"
sudo mysql -e "SELECT table_name, engine FROM information_schema.tables WHERE table_schema='microfinance_core' ORDER BY table_name;"
```

**Check:** 10 tables, all `InnoDB`. If your server shows a different count, record the real number and the name of any extra table.

## Step 6: Inspect table structures
Show columns, types, keys and defaults.

```sql
sudo mysql -e "USE microfinance_core; DESCRIBE branches;"
sudo mysql -e "USE microfinance_core; DESCRIBE members;"
sudo mysql -e "USE microfinance_core; DESCRIBE savings_accounts;"
sudo mysql -e "USE microfinance_core; DESCRIBE loans;"
sudo mysql -e "USE microfinance_core; SHOW CREATE TABLE members\G"
```

**Check:** `PRI`, `UNI` and `MUL` keys are visible; `members` has a foreign key to `branches`.

## Step 7: List indexes, foreign keys and CHECK constraints
These enforce data integrity.

```sql
sudo mysql -e "USE microfinance_core; SHOW INDEX FROM savings_accounts;"
sudo mysql -e "SELECT table_name, column_name, referenced_table_name, referenced_column_name FROM information_schema.key_column_usage WHERE table_schema='microfinance_core' AND referenced_table_name IS NOT NULL ORDER BY table_name;"
sudo mysql -e "SELECT constraint_name, check_clause FROM information_schema.check_constraints WHERE constraint_schema='microfinance_core';"
```

**Check:** Foreign keys list parent tables; CHECK constraints include balance >= 0 and amount > 0.

## Step 8: Count rows per table
Record the sample-data size.

```sql
sudo mysql -e "USE microfinance_core; SELECT 'branches' AS tbl, COUNT(*) AS rows_count FROM branches UNION ALL SELECT 'employees', COUNT(*) FROM employees UNION ALL SELECT 'members', COUNT(*) FROM members UNION ALL SELECT 'savings_accounts', COUNT(*) FROM savings_accounts UNION ALL SELECT 'loans', COUNT(*) FROM loans UNION ALL SELECT 'loan_installments', COUNT(*) FROM loan_installments UNION ALL SELECT 'system_users', COUNT(*) FROM system_users;"
```

**Check:** Counts match your sample data.

## Step 9: Query across relationships
Joins prove the foreign keys connect the data.

```sql
sudo mysql -e "USE microfinance_core; SELECT m.member_no, m.full_name, b.branch_name FROM members m JOIN branches b ON b.branch_id = m.branch_id ORDER BY m.member_no;"
sudo mysql -e "USE microfinance_core; SELECT l.loan_no, m.full_name, l.principal, COUNT(i.installment_id) AS installments FROM loans l JOIN members m ON m.member_id = l.member_id JOIN loan_installments i ON i.loan_id = l.loan_id GROUP BY l.loan_id, m.full_name;"
```

**Check:** Each member shows their branch; each loan shows its installment count.

## Step 10: Prove the constraints reject bad data
Each command below is EXPECTED to fail. Capture the error messages.

```sql
sudo mysql -e "USE microfinance_core; INSERT INTO employees (branch_id, full_name, position, hire_date) VALUES (999, 'Test', 'Cashier', '2024-01-01');"
sudo mysql -e "USE microfinance_core; INSERT INTO branches (branch_code, branch_name) VALUES ('KTM01', 'Duplicate');"
sudo mysql -e "USE microfinance_core; UPDATE savings_accounts SET balance = -5 WHERE account_no = 'SA-1001';"
```

**Check:** Errors: foreign key failure (1452), duplicate entry (1062), CHECK constraint violated (3819).

## Step 11: Compare the live schema with the repository
Export the real structure and compare it with the file in Git.

```bash
sudo mysqldump --no-data --skip-comments microfinance_core > /tmp/live-schema.sql
grep -c 'CREATE TABLE' /tmp/live-schema.sql
sudo mysql -e "SELECT table_name, ROUND((data_length + index_length)/1024, 1) AS size_kb FROM information_schema.tables WHERE table_schema='microfinance_core' ORDER BY table_name;"
```

**Check:** Update `database/schema/02_create_tables.sql` if your live tables differ.

## Screenshots to capture
Save each as an unedited PNG in `screenshots/original/` with these names.

| File name | It must show |
|---|---|
| `04-show-tables-and-engines.png` | Step 5: table list, count and engines |
| `04-describe-tables.png` | Step 6: `DESCRIBE` output |
| `04-foreign-keys-and-checks.png` | Step 7: foreign keys and CHECK constraints |
| `04-row-counts.png` | Step 8: row counts |
| `04-join-queries.png` | Step 9: relationship queries |
| `04-constraint-violations.png` | Step 10: the three expected errors |

## Notes and common problems
- Run the three SQL files only once; running them again fails because the tables already exist. To start over: `sudo mysql -e "DROP DATABASE microfinance_core;"`.
- Your original server may differ in column names; update the repository files to match what `SHOW CREATE TABLE` returns.
