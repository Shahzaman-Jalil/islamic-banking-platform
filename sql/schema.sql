DROP TABLE IF EXISTS transactions, financing, accounts, customers;

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    full_name     TEXT NOT NULL,
    date_of_birth DATE NOT NULL,
    city          TEXT NOT NULL,
    segment       TEXT NOT NULL CHECK (segment IN ('Retail', 'SME')),
    created_at    DATE NOT NULL,
    updated_at    DATE NOT NULL
);

CREATE TABLE accounts (
    account_id   INT PRIMARY KEY,
    customer_id  INT NOT NULL REFERENCES customers,
    account_type TEXT NOT NULL CHECK (account_type IN ('Current', 'Savings')),
    status       TEXT NOT NULL CHECK (status IN ('Active', 'Closed')),
    opened_at    DATE NOT NULL,
    updated_at   DATE NOT NULL
);

CREATE TABLE transactions (
    transaction_id INT PRIMARY KEY,
    account_id     INT NOT NULL REFERENCES accounts,
    txn_type       TEXT NOT NULL CHECK (txn_type IN ('Deposit', 'Withdrawal')),
    amount         NUMERIC(14,2) NOT NULL CHECK (amount > 0),
    channel        TEXT NOT NULL,
    txn_at         TIMESTAMP NOT NULL
);

CREATE TABLE financing (
    financing_id   INT PRIMARY KEY,
    customer_id    INT NOT NULL REFERENCES customers,
    contract_type  TEXT NOT NULL CHECK (contract_type IN ('Murabaha', 'Ijarah')),
    asset_type     TEXT NOT NULL,
    asset_cost     NUMERIC(14,2) NOT NULL,
    tenure_months  INT NOT NULL,
    profit_amount  NUMERIC(14,2),
    total_price    NUMERIC(14,2),
    monthly_rental NUMERIC(14,2),
    start_date     DATE NOT NULL
);