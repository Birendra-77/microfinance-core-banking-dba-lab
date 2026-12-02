USE microfinance_core;
DROP PROCEDURE IF EXISTS sp_deposit;
DROP PROCEDURE IF EXISTS sp_withdraw;
DROP PROCEDURE IF EXISTS sp_loan_payment;

DELIMITER $$

CREATE PROCEDURE sp_deposit(
  IN p_account_no  VARCHAR(20),
  IN p_amount      DECIMAL(14,2),
  IN p_employee_id INT UNSIGNED,
  IN p_remarks     VARCHAR(200)
)
BEGIN
  DECLARE v_account_id INT UNSIGNED;
  DECLARE v_balance    DECIMAL(14,2);
  DECLARE v_status     VARCHAR(10);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN ROLLBACK; RESIGNAL; END;

  IF p_amount IS NULL OR p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deposit amount must be greater than zero';
  END IF;

  START TRANSACTION;
  SELECT account_id, balance, status INTO v_account_id, v_balance, v_status
    FROM savings_accounts WHERE account_no = p_account_no FOR UPDATE;

  IF v_account_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account not found';
  END IF;
  IF v_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account is not active';
  END IF;

  SET v_balance = v_balance + p_amount;
  UPDATE savings_accounts SET balance = v_balance WHERE account_id = v_account_id;
  INSERT INTO savings_transactions (account_id, txn_type, amount, balance_after, employee_id, remarks)
    VALUES (v_account_id, 'DEPOSIT', p_amount, v_balance, p_employee_id, p_remarks);
  INSERT INTO audit_logs (db_user, action, table_name, record_id, details)
    VALUES (CURRENT_USER(), 'DEPOSIT', 'savings_accounts', p_account_no, CONCAT('amount=', p_amount));
  COMMIT;
END$$

CREATE PROCEDURE sp_withdraw(
  IN p_account_no  VARCHAR(20),
  IN p_amount      DECIMAL(14,2),
  IN p_employee_id INT UNSIGNED,
  IN p_remarks     VARCHAR(200)
)
BEGIN
  DECLARE v_account_id INT UNSIGNED;
  DECLARE v_balance    DECIMAL(14,2);
  DECLARE v_status     VARCHAR(10);

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN ROLLBACK; RESIGNAL; END;

  IF p_amount IS NULL OR p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Withdrawal amount must be greater than zero';
  END IF;

  START TRANSACTION;
  SELECT account_id, balance, status INTO v_account_id, v_balance, v_status
    FROM savings_accounts WHERE account_no = p_account_no FOR UPDATE;

  IF v_account_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account not found';
  END IF;
  IF v_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Account is not active';
  END IF;
  IF v_balance < p_amount THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient balance';
  END IF;

  SET v_balance = v_balance - p_amount;
  UPDATE savings_accounts SET balance = v_balance WHERE account_id = v_account_id;
  INSERT INTO savings_transactions (account_id, txn_type, amount, balance_after, employee_id, remarks)
    VALUES (v_account_id, 'WITHDRAWAL', p_amount, v_balance, p_employee_id, p_remarks);
  INSERT INTO audit_logs (db_user, action, table_name, record_id, details)
    VALUES (CURRENT_USER(), 'WITHDRAWAL', 'savings_accounts', p_account_no, CONCAT('amount=', p_amount));
  COMMIT;
END$$

-- Applies a payment to the earliest unpaid installment of a loan.
CREATE PROCEDURE sp_loan_payment(
  IN p_loan_no     VARCHAR(20),
  IN p_amount      DECIMAL(14,2),
  IN p_employee_id INT UNSIGNED
)
BEGIN
  DECLARE v_loan_id        INT UNSIGNED;
  DECLARE v_loan_status    VARCHAR(10);
  DECLARE v_installment_id INT UNSIGNED;
  DECLARE v_due            DECIMAL(14,2);
  DECLARE v_paid           DECIMAL(14,2);
  DECLARE v_remaining      DECIMAL(14,2);
  DECLARE v_unpaid_count   INT;

  DECLARE EXIT HANDLER FOR SQLEXCEPTION
  BEGIN ROLLBACK; RESIGNAL; END;

  IF p_amount IS NULL OR p_amount <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment amount must be greater than zero';
  END IF;

  START TRANSACTION;
  SELECT loan_id, status INTO v_loan_id, v_loan_status
    FROM loans WHERE loan_no = p_loan_no FOR UPDATE;

  IF v_loan_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan not found';
  END IF;
  IF v_loan_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Loan is not active';
  END IF;

  SELECT installment_id, amount_due, amount_paid
    INTO v_installment_id, v_due, v_paid
    FROM loan_installments
   WHERE loan_id = v_loan_id AND status <> 'PAID'
   ORDER BY installment_no LIMIT 1 FOR UPDATE;

  IF v_installment_id IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'No unpaid installment found';
  END IF;

  SET v_remaining = v_due - v_paid;
  IF p_amount > v_remaining THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Payment exceeds the installment balance';
  END IF;

  UPDATE loan_installments
     SET amount_paid = amount_paid + p_amount,
         status = IF(amount_paid = amount_due, 'PAID', 'PARTIAL')  -- MySQL evaluates SET left to right
   WHERE installment_id = v_installment_id;

  INSERT INTO loan_payments (loan_id, installment_id, amount, employee_id)
    VALUES (v_loan_id, v_installment_id, p_amount, p_employee_id);

  SELECT COUNT(*) INTO v_unpaid_count
    FROM loan_installments WHERE loan_id = v_loan_id AND status <> 'PAID';
  IF v_unpaid_count = 0 THEN
    UPDATE loans SET status = 'CLOSED' WHERE loan_id = v_loan_id;
  END IF;

  INSERT INTO audit_logs (db_user, action, table_name, record_id, details)
    VALUES (CURRENT_USER(), 'LOAN_PAYMENT', 'loan_installments', p_loan_no, CONCAT('amount=', p_amount));
  COMMIT;
END$$

DELIMITER ;
