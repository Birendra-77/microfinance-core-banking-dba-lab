# Tests

| File | Purpose |
|---|---|
| `01_procedure_tests.sql` | Deposit, withdrawal, loan payment and ledger-consistency checks |
| `02_invalid_transaction_tests.sh` | Calls that must fail (overdraw, negative amount, unknown account/loan) |
| `03_rbac_tests.sh` | Allowed and denied operations for each lab account |
| `sandbox-validation-output.txt` | Output of running these files, see the header of that file for the environment |

Run order on a fresh server: schema, sample data, procedures, opening deposits, roles (see the top-level README), then the tests.
