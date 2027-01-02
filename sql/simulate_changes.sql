-- Move three customers to a different city
UPDATE customers
SET city = CASE WHEN city = 'Karachi' THEN 'Lahore' ELSE 'Karachi' END,
    updated_at = DATE '2027-01-02'
WHERE customer_id IN (1, 2, 3);