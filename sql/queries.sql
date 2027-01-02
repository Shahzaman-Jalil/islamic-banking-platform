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