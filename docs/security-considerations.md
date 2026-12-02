# Security considerations

- Five roles implement least-privilege access: `microfinance_admin`, `branch_manager`, `cashier`, `loan_officer`, `auditor`.
- UFW firewall configured on the servers.
- Replication and backup accounts are lab accounts. Do not publish real passwords; the `.gitignore` excludes credential files.
- Data is sample data only.
