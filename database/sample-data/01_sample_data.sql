USE microfinance_core;

INSERT INTO branches (branch_code, branch_name, address, phone) VALUES
 ('KTM01','Kathmandu Main Branch','Kathmandu','01-5550101'),
 ('LTP01','Lalitpur Branch','Lalitpur','01-5550102');

INSERT INTO employees (branch_id, full_name, position, hire_date) VALUES
 (1,'Sita Sharma','Branch Manager','2022-01-10'),
 (1,'Ram Thapa','Cashier','2022-03-15'),
 (1,'Hari Karki','Loan Officer','2022-06-01'),
 (2,'Gita Rai','Cashier','2023-02-20');

INSERT INTO members (branch_id, member_no, full_name, phone, address, join_date) VALUES
 (1,'M-0001','Anita Gurung','9800000001','Kathmandu-14','2023-01-05'),
 (1,'M-0002','Bikash Tamang','9800000002','Kathmandu-10','2023-02-11'),
 (1,'M-0003','Chandra Magar','9800000003','Kathmandu-32','2023-03-18'),
 (2,'M-0004','Dipa Shrestha','9800000004','Lalitpur-05','2023-04-02'),
 (2,'M-0005','Eshan Adhikari','9800000005','Lalitpur-09','2023-05-21'),
 (2,'M-0006','Farida Khatun','9800000006','Lalitpur-03','2023-06-30');

INSERT INTO savings_accounts (member_id, account_no, balance) VALUES
 (1,'SA-1001',0),(2,'SA-1002',0),(3,'SA-1003',0),
 (4,'SA-1004',0),(5,'SA-1005',0),(6,'SA-1006',0);

INSERT INTO loans (member_id, loan_no, principal, interest_rate, term_months, disbursed_on, officer_id) VALUES
 (1,'LN-2001',30000.00,12.00,3,'2024-01-01',3),
 (4,'LN-2002',60000.00,13.50,3,'2024-01-15',3);

INSERT INTO loan_installments (loan_id, installment_no, due_date, amount_due) VALUES
 (1,1,'2024-02-01',10500.00),(1,2,'2024-03-01',10500.00),(1,3,'2024-04-01',10500.00),
 (2,1,'2024-02-15',21000.00),(2,2,'2024-03-15',21000.00),(2,3,'2024-04-15',21000.00);

INSERT INTO system_users (username, role_name, employee_id) VALUES
 ('lab_admin','microfinance_admin',NULL),
 ('lab_manager','branch_manager',1),
 ('lab_cashier','cashier',2),
 ('lab_loan_officer','loan_officer',3),
 ('lab_auditor','auditor',NULL);

-- Opening deposits go through the stored procedure (see database/procedures).
