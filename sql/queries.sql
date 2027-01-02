-- Q1: Customers and their accounts
SELECT c.customer_id, c.full_name, a.account_id, a.account_type
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
ORDER BY c.customer_id
LIMIT 10;

-- Q2: Number of accounts per city
SELECT c.city, COUNT(*) AS total_accounts
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
GROUP BY c.city
ORDER BY total_accounts DESC;

-- Q3: Number of customers without any financing
SELECT COUNT(*) AS without_financing
FROM customers c
LEFT JOIN financing f ON f.customer_id = c.customer_id
WHERE f.financing_id IS NULL;

-- Q4: Total deposits per customer segment (3-table join)
SELECT c.segment, SUM(t.amount) AS total_deposit
FROM customers c
JOIN accounts a ON a.customer_id = c.customer_id
JOIN transactions t ON t.account_id = a.account_id
WHERE t.txn_type = 'Deposit'
GROUP BY c.segment;

-- Q5: Financing contracts by city and contract type
SELECT c.city, f.contract_type, COUNT(*) AS contracts, SUM(f.asset_cost) AS total_cost
FROM financing f
JOIN customers c ON c.customer_id = f.customer_id
GROUP BY c.city, f.contract_type
ORDER BY c.city, f.contract_type;

-- Q6: Top 10 customers by total balance
WITH balances AS (
    SELECT account_id,
           SUM(CASE WHEN txn_type = 'Deposit' THEN amount ELSE -amount END) AS balance
    FROM transactions
    GROUP BY account_id
)
SELECT c.customer_id, c.full_name, SUM(b.balance) AS total_balance
FROM balances b
JOIN accounts a ON a.account_id = b.account_id
JOIN customers c ON c.customer_id = a.customer_id
GROUP BY c.customer_id, c.full_name
ORDER BY total_balance DESC
LIMIT 10;

-- Q7: Customers whose total deposits are above the average
WITH deposits AS (
    SELECT a.customer_id, SUM(t.amount) AS total_deposit
    FROM accounts a
    JOIN transactions t ON t.account_id = a.account_id
    WHERE t.txn_type = 'Deposit'
    GROUP BY a.customer_id
)
SELECT customer_id, total_deposit
FROM deposits
WHERE total_deposit > (SELECT AVG(total_deposit) FROM deposits)
ORDER BY total_deposit DESC
LIMIT 10;

-- Q8: Monthly deposits and withdrawals
WITH monthly AS (
    SELECT DATE_TRUNC('month', txn_at)::date AS month, txn_type, amount
    FROM transactions
)
SELECT month,
       SUM(amount) FILTER (WHERE txn_type = 'Deposit') AS deposits,
       SUM(amount) FILTER (WHERE txn_type = 'Withdrawal') AS withdrawals
FROM monthly
GROUP BY month
ORDER BY month;

-- Q9: Active accounts with no transaction in the last 90 days of the dataset
WITH recent AS (
    SELECT DISTINCT account_id
    FROM transactions
    WHERE txn_at >= DATE '2026-12-01' - 90
)
SELECT COUNT(*) AS inactive_accounts
FROM accounts a
LEFT JOIN recent r ON r.account_id = a.account_id
WHERE a.status = 'Active' AND r.account_id IS NULL;

-- Q10: Accounts and financing per customer (two CTEs avoid double counting)
WITH acc AS (
    SELECT customer_id, COUNT(*) AS accounts
    FROM accounts
    GROUP BY customer_id
),
fin AS (
    SELECT customer_id, SUM(asset_cost) AS financed_amount
    FROM financing
    GROUP BY customer_id
)
SELECT acc.customer_id, acc.accounts, fin.financed_amount
FROM acc
JOIN fin ON fin.customer_id = acc.customer_id
ORDER BY fin.financed_amount DESC
LIMIT 10;

-- Q11: Latest transaction of each account
WITH ranked AS (
    SELECT *, ROW_NUMBER() OVER (
        PARTITION BY account_id ORDER BY txn_at DESC, transaction_id DESC) AS rn
    FROM transactions
)
SELECT account_id, txn_type, amount, txn_at
FROM ranked
WHERE rn = 1
ORDER BY account_id
LIMIT 10;

-- Q12: Top 3 depositors in each city
WITH deposits AS (
    SELECT c.city, c.customer_id, SUM(t.amount) AS total_deposit
    FROM customers c
    JOIN accounts a ON a.customer_id = c.customer_id
    JOIN transactions t ON t.account_id = a.account_id
    WHERE t.txn_type = 'Deposit'
    GROUP BY c.city, c.customer_id
),
ranked AS (
    SELECT *, RANK() OVER (PARTITION BY city ORDER BY total_deposit DESC) AS city_rank
    FROM deposits
)
SELECT * FROM ranked
WHERE city_rank <= 3
ORDER BY city, city_rank;

-- Q13: Running balance of one account
SELECT account_id, txn_at, txn_type, amount,
       SUM(CASE WHEN txn_type = 'Deposit' THEN amount ELSE -amount END)
           OVER (ORDER BY txn_at, transaction_id) AS running_balance
FROM transactions
WHERE account_id = (SELECT MIN(account_id) FROM transactions)
ORDER BY txn_at, transaction_id;

-- Q14: Month-over-month change in deposits
WITH monthly AS (
    SELECT DATE_TRUNC('month', txn_at)::date AS month, SUM(amount) AS deposits
    FROM transactions
    WHERE txn_type = 'Deposit'
    GROUP BY 1
)
SELECT month, deposits,
       deposits - LAG(deposits) OVER (ORDER BY month) AS change
FROM monthly
ORDER BY month;

-- Q15: Split depositors into 4 equal groups (1 = highest)
WITH deposits AS (
    SELECT a.customer_id, SUM(t.amount) AS total_deposit
    FROM accounts a
    JOIN transactions t ON t.account_id = a.account_id
    WHERE t.txn_type = 'Deposit'
    GROUP BY a.customer_id
),
grouped AS (
    SELECT *, NTILE(4) OVER (ORDER BY total_deposit DESC) AS quartile
    FROM deposits
)
SELECT quartile, COUNT(*) AS customers, SUM(total_deposit) AS deposits
FROM grouped
GROUP BY quartile
ORDER BY quartile;