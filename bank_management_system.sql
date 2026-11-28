-- =====================================================================
-- 1. SCHEMA DEFINITION (TABLES & CONSTRAINTS)
-- =====================================================================

CREATE TABLE CUSTOMERS (
    customer_id NUMBER PRIMARY KEY,
    full_name VARCHAR2(100) NOT NULL,
    phone VARCHAR2(20) UNIQUE NOT NULL,
    email VARCHAR2(100) UNIQUE,
    created_at DATE DEFAULT CURRENT_DATE
);

CREATE TABLE ACCOUNTS (
    account_id NUMBER PRIMARY KEY,
    customer_id NUMBER NOT NULL,
    account_number VARCHAR2(30) UNIQUE NOT NULL,
    account_type VARCHAR2(20) DEFAULT 'CHECKING' NOT NULL,
    balance NUMBER(15, 2) DEFAULT 0.00 NOT NULL,
    status VARCHAR2(15) DEFAULT 'ACTIVE' NOT NULL,
    opened_at DATE DEFAULT SYSDATE,
    CONSTRAINT fk_acc_customer FOREIGN KEY (customer_id) REFERENCES CUSTOMERS(customer_id),
    CONSTRAINT chk_acc_type CHECK (account_type IN ('CHECKING', 'SAVINGS', 'DEPOSIT')),
    CONSTRAINT chk_acc_balance CHECK (balance >= 0),
    CONSTRAINT chk_acc_status CHECK (status IN ('ACTIVE', 'FROZEN', 'CLOSED'))
);

CREATE TABLE CARDS (
    card_id NUMBER PRIMARY KEY,
    account_id NUMBER NOT NULL,
    card_number VARCHAR2(20) UNIQUE NOT NULL,
    card_type VARCHAR2(20) DEFAULT 'DEBIT' NOT NULL,
    expiry_date DATE NOT NULL,
    cvv VARCHAR2(4) NOT NULL,
    status VARCHAR2(15) DEFAULT 'ACTIVE' NOT NULL,
    CONSTRAINT fk_card_account FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id),
    CONSTRAINT chk_card_type CHECK (card_type IN ('DEBIT', 'CREDIT', 'VIRTUAL')),
    CONSTRAINT chk_card_status CHECK (status IN ('ACTIVE', 'BLOCKED', 'EXPIRED'))
);

CREATE TABLE TRANSACTIONS (
    transaction_id NUMBER PRIMARY KEY,
    account_id NUMBER NOT NULL,
    tx_type VARCHAR2(20) NOT NULL,
    amount NUMBER(15, 2) NOT NULL,
    target_account_id NUMBER,
    tx_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    description VARCHAR2(255),
    CONSTRAINT fk_tx_account FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id),
    CONSTRAINT fk_tx_target FOREIGN KEY (target_account_id) REFERENCES ACCOUNTS(account_id),
    CONSTRAINT chk_tx_type CHECK (tx_type IN ('DEPOSIT', 'WITHDRAWAL', 'TRANSFER')),
    CONSTRAINT chk_tx_amount CHECK (amount > 0)
);

CREATE TABLE LOANS (
    loan_id NUMBER PRIMARY KEY,
    customer_id NUMBER NOT NULL,
    account_id NUMBER NOT NULL,
    principal_amount NUMBER(15, 2) NOT NULL,
    interest_rate NUMBER(5, 2) NOT NULL,
    term_months NUMBER NOT NULL,
    status VARCHAR2(15) DEFAULT 'PENDING' NOT NULL,
    CONSTRAINT fk_loan_customer FOREIGN KEY (customer_id) REFERENCES CUSTOMERS(customer_id),
    CONSTRAINT fk_loan_account FOREIGN KEY (account_id) REFERENCES ACCOUNTS(account_id),
    CONSTRAINT chk_loan_amount CHECK (principal_amount > 0),
    CONSTRAINT chk_loan_rate CHECK (interest_rate >= 0),
    CONSTRAINT chk_loan_term CHECK (term_months > 0),
    CONSTRAINT chk_loan_status CHECK (status IN ('PENDING', 'ACTIVE', 'PAID', 'DEFAULTED'))
);

-- =====================================================================
-- 2. SAMPLE DATA (CHARACTER PERSONAS)
-- =====================================================================

INSERT INTO CUSTOMERS (customer_id, full_name, phone, email)
VALUES (1, 'Thomas Anderson (Neo)', '+994501999001', 'neo.matrix@zion.net');

INSERT INTO CUSTOMERS (customer_id, full_name, phone, email)
VALUES (2, 'Trevor Reznik', '+994552004012', 'trevor.reznik@millshop.org');

INSERT INTO CUSTOMERS (customer_id, full_name, phone, email)
VALUES (3, 'Tony Montana', '+994703051983', 'tony.montana@babylon.co');

INSERT INTO CUSTOMERS (customer_id, full_name, phone, email)
VALUES (4, 'Sean Boswell', '+994514062006', 'sean.boswell@drift.jp');

INSERT INTO CUSTOMERS (customer_id, full_name, phone, email)
VALUES (5, 'Tyler Durden', '+994995091999', 'tyler.durden@paperstreet.club');

INSERT INTO ACCOUNTS (account_id, customer_id, account_number, account_type, balance, status)
VALUES (101, 1, 'AZ21NEOA0000000000001001', 'CHECKING', 9999.00, 'ACTIVE');

INSERT INTO ACCOUNTS (account_id, customer_id, account_number, account_type, balance, status)
VALUES (102, 2, 'AZ21TRVA0000000000001002', 'SAVINGS', 420.50, 'ACTIVE');

INSERT INTO ACCOUNTS (account_id, customer_id, account_number, account_type, balance, status)
VALUES (103, 3, 'AZ21TONA0000000000001003', 'CHECKING', 85000.00, 'ACTIVE');

INSERT INTO ACCOUNTS (account_id, customer_id, account_number, account_type, balance, status)
VALUES (104, 4, 'AZ21SEAN0000000000001004', 'SAVINGS', 3150.25, 'FROZEN');

INSERT INTO ACCOUNTS (account_id, customer_id, account_number, account_type, balance, status)
VALUES (105, 5, 'AZ21TYLA0000000000001005', 'CHECKING', 1337.00, 'ACTIVE');

INSERT INTO CARDS (card_id, account_id, card_number, card_type, expiry_date, cvv, status)
VALUES (201, 101, '4532019919990001', 'DEBIT', DATE '2029-12-31', '777', 'ACTIVE');

INSERT INTO CARDS (card_id, account_id, card_number, card_type, expiry_date, cvv, status)
VALUES (202, 102, '5412750020040002', 'DEBIT', DATE '2027-06-30', '101', 'ACTIVE');

INSERT INTO CARDS (card_id, account_id, card_number, card_type, expiry_date, cvv, status)
VALUES (203, 103, '4916801983000003', 'CREDIT', DATE '2030-03-31', '888', 'ACTIVE');

INSERT INTO CARDS (card_id, account_id, card_number, card_type, expiry_date, cvv, status)
VALUES (204, 104, '5123452006000004', 'DEBIT', DATE '2028-09-30', '240', 'BLOCKED');

INSERT INTO CARDS (card_id, account_id, card_number, card_type, expiry_date, cvv, status)
VALUES (205, 105, '4024001999000005', 'CREDIT', DATE '2029-11-30', '999', 'ACTIVE');

INSERT INTO TRANSACTIONS (transaction_id, account_id, tx_type, amount, target_account_id, description)
VALUES (301, 101, 'DEPOSIT', 1500.00, NULL, 'Qirmizi hebinden gelen mukafat');

INSERT INTO TRANSACTIONS (transaction_id, account_id, tx_type, amount, target_account_id, description)
VALUES (302, 102, 'WITHDRAWAL', 95.00, NULL, 'Gece yuxusuzluqdan sonra kafe xerci');

INSERT INTO TRANSACTIONS (transaction_id, account_id, tx_type, amount, target_account_id, description)
VALUES (303, 103, 'TRANSFER', 12500.00, 105, 'Mayami isleri uzre kocurme');

INSERT INTO TRANSACTIONS (transaction_id, account_id, tx_type, amount, target_account_id, description)
VALUES (304, 104, 'WITHDRAWAL', 450.00, NULL, 'Tokio drift muherrik ehtiyat hissesi');

INSERT INTO TRANSACTIONS (transaction_id, account_id, tx_type, amount, target_account_id, description)
VALUES (305, 105, 'DEPOSIT', 666.00, NULL, 'Sabun istehsalindan daxil olan mebleg');

INSERT INTO LOANS (loan_id, account_id, customer_id, principal_amount, interest_rate, term_months, status)
VALUES (401, 101, 1, 20000.00, 9.50, 12, 'ACTIVE');

INSERT INTO LOANS (loan_id, account_id, customer_id, principal_amount, interest_rate, term_months, status)
VALUES (402, 102, 2, 1800.00, 15.00, 6, 'PENDING');

INSERT INTO LOANS (loan_id, account_id, customer_id, principal_amount, interest_rate, term_months, status)
VALUES (403, 103, 3, 50000.00, 11.75, 24, 'ACTIVE');

INSERT INTO LOANS (loan_id, account_id, customer_id, principal_amount, interest_rate, term_months, status)
VALUES (404, 104, 4, 7500.00, 14.20, 12, 'DEFAULTED');

INSERT INTO LOANS (loan_id, account_id, customer_id, principal_amount, interest_rate, term_months, status)
VALUES (405, 105, 5, 12000.00, 10.00, 18, 'PAID');

COMMIT;

-- =====================================================================
-- 3. VERIFICATION QUERY
-- =====================================================================

SELECT
    c.customer_id,
    c.full_name,
    a.account_number,
    a.account_type,
    a.balance,
    a.status AS account_status,
    ca.card_number,
    ca.card_type,
    ca.status AS card_status,
    t.tx_type,
    t.amount AS tx_amount,
    t.description AS tx_description,
    l.loan_id,
    l.principal_amount AS loan_amount,
    l.status AS loan_status
FROM CUSTOMERS c
JOIN ACCOUNTS a
    ON c.customer_id = a.customer_id
LEFT JOIN CARDS ca
    ON a.account_id = ca.account_id
LEFT JOIN TRANSACTIONS t
    ON a.account_id = t.account_id
LEFT JOIN LOANS l
    ON a.account_id = l.account_id
   AND c.customer_id = l.customer_id
ORDER BY c.customer_id, t.transaction_id;
