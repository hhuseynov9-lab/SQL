# Bank Management System (Oracle SQL & ERD)

Relational database design and test data implementation for a **Bank Management System** built in **Oracle SQL** and visualized as an Entity-Relationship Diagram (ERD) in **draw.io**.

## Overview

The system models core banking operations across five interconnected tables:
- **Customers** (`CUSTOMERS`)
- **Accounts** (`ACCOUNTS`)
- **Cards** (`CARDS`)
- **Transactions** (`TRANSACTIONS`)
- **Loans** (`LOANS`)

## Entity-Relationship Diagram (ERD)

The visual schema (`bank_erd.drawio.png`) defines primary keys (`PK`), foreign keys (`FK`), data types, and default/not-null constraints across all entities.

### Key Relationships
- `CUSTOMERS.customer_id` (PK) $\rightarrow$ `ACCOUNTS.customer_id` (FK)
- `ACCOUNTS.account_id` (PK) $\rightarrow$ `CARDS.account_id` (FK)
- `ACCOUNTS.account_id` (PK) $\rightarrow$ `TRANSACTIONS.account_id` (FK)
- `ACCOUNTS.account_id` (PK) & `CUSTOMERS.customer_id` (PK) $\rightarrow$ `LOANS.account_id` (FK) & `LOANS.customer_id` (FK)

## Schema Summary

| Table | Primary Key | Foreign Keys | Key Constraints & Notes |
| :--- | :--- | :--- | :--- |
| `CUSTOMERS` | `customer_id` | — | `phone` and `email` marked `UNIQUE`; `full_name` and `phone` `NOT NULL` |
| `ACCOUNTS` | `account_id` | `customer_id` | `account_number` `UNIQUE`; defaults for `account_type`, `balance`, `status`, `opened_at` |
| `CARDS` | `card_id` | `account_id` | `card_number` `UNIQUE`; tracks `card_type`, `expiry_date`, `cvv`, `status` |
| `TRANSACTIONS` | `transaction_id` | `account_id` | Tracks `tx_type`, `amount`, optional `target_account_id`, `tx_date`, `description` |
| `LOANS` | `loan_id` | `account_id`, `customer_id` | `chk_loan_status` enforces `status IN ('PENDING', 'ACTIVE', 'PAID', 'DEFAULTED')` |

## Test Data & Validation

Sample records were inserted in dependency order (`CUSTOMERS` $\rightarrow$ `ACCOUNTS` $\rightarrow$ `CARDS`, `TRANSACTIONS`, `LOANS`) using character personas for realistic scenario testing, followed by `COMMIT;` and multi-table `LEFT JOIN` verification queries to confirm relational integrity and constraint enforcement.

### Verification Query

```sql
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
