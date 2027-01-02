BEGIN;

-- Step A: close the old version of changed customers
UPDATE dw.dim_customer d
SET valid_to = c.updated_at, is_current = FALSE
FROM customers c
WHERE d.customer_id = c.customer_id
  AND d.is_current
  AND (d.full_name, d.city, d.segment) IS DISTINCT FROM (c.full_name, c.city, c.segment);

-- Step B: insert a new version for customers with no current row
INSERT INTO dw.dim_customer (customer_id, full_name, city, segment, valid_from, valid_to, is_current)
SELECT c.customer_id, c.full_name, c.city, c.segment, c.updated_at, DATE '9999-12-31', TRUE
FROM customers c
LEFT JOIN dw.dim_customer d ON d.customer_id = c.customer_id AND d.is_current
WHERE d.customer_id IS NULL;

COMMIT;

SELECT * FROM dw.dim_customer WHERE customer_id IN (1, 2, 3)
ORDER BY customer_id, valid_from;