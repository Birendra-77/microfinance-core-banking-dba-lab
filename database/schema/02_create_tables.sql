USE microfinance_core;

CREATE TABLE branches (
  branch_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  branch_code  VARCHAR(10)  NOT NULL,
  branch_name  VARCHAR(100) NOT NULL,
  address      VARCHAR(200) NULL,
  phone        VARCHAR(20)  NULL,
  created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (branch_id),
  UNIQUE KEY uq_branches_code (branch_code)
) ENGINE=InnoDB;

CREATE TABLE employees (
  employee_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  branch_id    INT UNSIGNED NOT NULL,
  full_name    VARCHAR(100) NOT NULL,
  position     VARCHAR(50)  NOT NULL,
  hire_date    DATE         NOT NULL,
  status       ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (employee_id),
  KEY idx_employees_branch (branch_id),
  CONSTRAINT fk_employees_branch FOREIGN KEY (branch_id) REFERENCES branches (branch_id)
) ENGINE=InnoDB;

CREATE TABLE members (
  member_id    INT UNSIGNED NOT NULL AUTO_INCREMENT,
  branch_id    INT UNSIGNED NOT NULL,
  member_no    VARCHAR(20)  NOT NULL,
  full_name    VARCHAR(100) NOT NULL,
  phone        VARCHAR(20)  NULL,
  address      VARCHAR(200) NULL,
  join_date    DATE         NOT NULL,
  status       ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  PRIMARY KEY (member_id),
  UNIQUE KEY uq_members_no (member_no),
  KEY idx_members_branch (branch_id),
  CONSTRAINT fk_members_branch FOREIGN KEY (branch_id) REFERENCES branches (branch_id)
) ENGINE=InnoDB;

CREATE TABLE savings_accounts (
  account_id   INT UNSIGNED NOT NULL AUTO_INCREMENT,
  member_id    INT UNSIGNED NOT NULL,
  account_no   VARCHAR(20)  NOT NULL,
  balance      DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  status       ENUM('ACTIVE','FROZEN','CLOSED') NOT NULL DEFAULT 'ACTIVE',
  opened_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (account_id),
  UNIQUE KEY uq_savings_account_no (account_no),
  KEY idx_savings_member (member_id),
  CONSTRAINT fk_savings_member FOREIGN KEY (member_id) REFERENCES members (member_id),
  CONSTRAINT chk_savings_balance CHECK (balance >= 0)
) ENGINE=InnoDB;

CREATE TABLE savings_transactions (
  txn_id        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  account_id    INT UNSIGNED NOT NULL,
  txn_type      ENUM('DEPOSIT','WITHDRAWAL') NOT NULL,
  amount        DECIMAL(14,2) NOT NULL,
  balance_after DECIMAL(14,2) NOT NULL,
  employee_id   INT UNSIGNED NULL,
  remarks       VARCHAR(200) NULL,
  created_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (txn_id),
  KEY idx_sav_txn_account (account_id, created_at),
  CONSTRAINT fk_sav_txn_account  FOREIGN KEY (account_id)  REFERENCES savings_accounts (account_id),
  CONSTRAINT fk_sav_txn_employee FOREIGN KEY (employee_id) REFERENCES employees (employee_id),
  CONSTRAINT chk_sav_txn_amount CHECK (amount > 0)
) ENGINE=InnoDB;

CREATE TABLE loans (
  loan_id        INT UNSIGNED NOT NULL AUTO_INCREMENT,
  member_id      INT UNSIGNED NOT NULL,
  loan_no        VARCHAR(20)  NOT NULL,
  principal      DECIMAL(14,2) NOT NULL,
  interest_rate  DECIMAL(5,2)  NOT NULL,
  term_months    SMALLINT UNSIGNED NOT NULL,
  status         ENUM('ACTIVE','CLOSED','DEFAULTED') NOT NULL DEFAULT 'ACTIVE',
  disbursed_on   DATE NOT NULL,
  officer_id     INT UNSIGNED NULL,
  PRIMARY KEY (loan_id),
  UNIQUE KEY uq_loans_no (loan_no),
  KEY idx_loans_member (member_id),
  CONSTRAINT fk_loans_member  FOREIGN KEY (member_id)  REFERENCES members (member_id),
  CONSTRAINT fk_loans_officer FOREIGN KEY (officer_id) REFERENCES employees (employee_id),
  CONSTRAINT chk_loans_principal CHECK (principal > 0)
) ENGINE=InnoDB;

CREATE TABLE loan_installments (
  installment_id  INT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_id         INT UNSIGNED NOT NULL,
  installment_no  SMALLINT UNSIGNED NOT NULL,
  due_date        DATE NOT NULL,
  amount_due      DECIMAL(14,2) NOT NULL,
  amount_paid     DECIMAL(14,2) NOT NULL DEFAULT 0.00,
  status          ENUM('PENDING','PARTIAL','PAID') NOT NULL DEFAULT 'PENDING',
  PRIMARY KEY (installment_id),
  UNIQUE KEY uq_installment (loan_id, installment_no),
  CONSTRAINT fk_installments_loan FOREIGN KEY (loan_id) REFERENCES loans (loan_id),
  CONSTRAINT chk_installment_paid CHECK (amount_paid >= 0 AND amount_paid <= amount_due)
) ENGINE=InnoDB;

CREATE TABLE loan_payments (
  payment_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  loan_id         INT UNSIGNED NOT NULL,
  installment_id  INT UNSIGNED NOT NULL,
  amount          DECIMAL(14,2) NOT NULL,
  employee_id     INT UNSIGNED NULL,
  paid_at         TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (payment_id),
  KEY idx_payments_loan (loan_id),
  CONSTRAINT fk_payments_loan        FOREIGN KEY (loan_id)        REFERENCES loans (loan_id),
  CONSTRAINT fk_payments_installment FOREIGN KEY (installment_id) REFERENCES loan_installments (installment_id),
  CONSTRAINT fk_payments_employee    FOREIGN KEY (employee_id)    REFERENCES employees (employee_id),
  CONSTRAINT chk_payments_amount CHECK (amount > 0)
) ENGINE=InnoDB;

CREATE TABLE system_users (
  user_id      INT UNSIGNED NOT NULL AUTO_INCREMENT,
  username     VARCHAR(50)  NOT NULL,
  role_name    ENUM('microfinance_admin','branch_manager','cashier','loan_officer','auditor') NOT NULL,
  employee_id  INT UNSIGNED NULL,
  is_active    TINYINT(1)   NOT NULL DEFAULT 1,
  created_at   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (user_id),
  UNIQUE KEY uq_system_users_username (username),
  CONSTRAINT fk_system_users_employee FOREIGN KEY (employee_id) REFERENCES employees (employee_id)
) ENGINE=InnoDB;

CREATE TABLE audit_logs (
  log_id      BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  db_user     VARCHAR(100) NOT NULL,
  action      VARCHAR(50)  NOT NULL,
  table_name  VARCHAR(64)  NULL,
  record_id   VARCHAR(40)  NULL,
  details     VARCHAR(255) NULL,
  created_at  TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (log_id),
  KEY idx_audit_created (created_at)
) ENGINE=InnoDB;
