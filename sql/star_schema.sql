-- WARNING: this drops the warehouse, including SCD2 history
DROP SCHEMA IF EXISTS dw CASCADE;
CREATE SCHEMA dw;

-- SCD Type 2 dimension: one row per customer version
CREATE TABLE dw.dim_customer (
    customer_key SERIAL PRIMARY KEY,  -- surrogate key
    customer_id  INT NOT NULL,
    full_name    TEXT NOT NULL,
    city         TEXT NOT NULL,
    segment      TEXT NOT NULL,
    valid_from   DATE NOT NULL,
    valid_to     DATE NOT NULL,
    is_current   BOOLEAN NOT NULL
);

INSERT INTO dw.dim_customer (customer_id, full_name, city, segment, valid_from, valid_to, is_current)
SELECT customer_id, full_name, city, segment, created_at, DATE '9999-12-31', TRUE
FROM customers;

CREATE TABLE dw.dim_account AS
SELECT account_id AS account_key, account_type, status, opened_at
FROM accounts;
ALTER TABLE dw.dim_account ADD PRIMARY KEY (account_key);

CREATE TABLE dw.dim_date AS
SELECT TO_CHAR(d, 'YYYYMMDD')::int AS date_key,
       d::date AS full_date,
       EXTRACT(YEAR FROM d)::int AS year,
       EXTRACT(MONTH FROM d)::int AS month
FROM generate_series(
    (SELECT MIN(txn_at)::date FROM transactions),
    (SELECT MAX(txn_at)::date FROM transactions),
    INTERVAL '1 day') AS d;
ALTER TABLE dw.dim_date ADD PRIMARY KEY (date_key);

-- Grain: one row per transaction
CREATE TABLE dw.fact_transactions AS
SELECT t.transaction_id,
       d.customer_key,
       t.account_id AS account_key,
       TO_CHAR(t.txn_at, 'YYYYMMDD')::int AS date_key,
       t.txn_type, t.channel, t.amount
FROM transactions t
JOIN accounts a ON a.account_id = t.account_id
JOIN dw.dim_customer d ON d.customer_id = a.customer_id
    -- pick the customer version valid on the transaction date
    AND t.txn_at::date >= d.valid_from
    AND t.txn_at::date < d.valid_to;
ALTER TABLE dw.fact_transactions ADD PRIMARY KEY (transaction_id);

SELECT COUNT(*) AS fact_rows FROM dw.fact_transactions;