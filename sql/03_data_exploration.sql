-- Data Exploration

-- CHECK 1: Missing or invalid IDs

--Why it matters: a row with no household can't be attributed to anyone, and RFM is per household.
--A missing basket ID breaks Frequency, which counts distinct baskets. Typed columns can't hold text, but they can still hold NULLs or placeholder values like 0.

SELECT
  SUM(CASE WHEN household_key IS NULL OR household_key <= 0 THEN 1 ELSE 0 END) AS bad_household,
  SUM(CASE WHEN basket_id     IS NULL OR basket_id     <= 0 THEN 1 ELSE 0 END) AS bad_basket,
  SUM(CASE WHEN product_id    IS NULL OR product_id    <= 0 THEN 1 ELSE 0 END) AS bad_product,
  SUM(CASE WHEN store_id      IS NULL OR store_id      <= 0 THEN 1 ELSE 0 END) AS bad_store
FROM clean.transaction_typed;

SELECT TOP 10 * FROM clean.transaction_typed;



-- CHECK 2: Zero and Negative Quantity or Sales

-- Why it matters: a return, a void and a free item all look "odd", but they should be treated differently.
-- Look at quantity and sales together, not each alone.

SELECT
  CASE WHEN quantity < 0 THEN 'qty negative'
       WHEN quantity = 0 THEN 'qty zero'
       ELSE 'qty positive' END AS qty_group,
  CASE WHEN sales_value < 0 THEN 'sales negative'
       WHEN sales_value = 0 THEN 'sales zero'
       ELSE 'sales positive' END AS sales_group,
  COUNT(*)         AS line_items,
  SUM(sales_value) AS total_sales
FROM clean.transaction_typed
GROUP BY
  CASE WHEN quantity < 0 THEN 'qty negative' WHEN quantity = 0 THEN 'qty zero' ELSE 'qty positive' END,
  CASE WHEN sales_value < 0 THEN 'sales negative' WHEN sales_value = 0 THEN 'sales zero' ELSE 'sales positive' END
ORDER BY line_items DESC;


-- CHECK 3: Duplicates
-- 3.1: Fully identical rows (all 12 columns the same)

WITH grp AS (
  SELECT household_key, basket_id, day_no, product_id, quantity, sales_value,
         store_id, retail_disc, trans_time, week_no, coupon_disc, coupon_match_disc,
         COUNT(*) AS n
  FROM clean.transaction_typed
  GROUP BY household_key, basket_id, day_no, product_id, quantity, sales_value,
           store_id, retail_disc, trans_time, week_no, coupon_disc, coupon_match_disc
  HAVING COUNT(*) > 1
)
SELECT COUNT(*)      AS duplicate_groups,
       SUM(n)        AS rows_involved,
       SUM(n - 1)    AS extra_rows
FROM grp;

-- 3.2: Same product appearing more than once in a basket

SELECT COUNT(*) AS basket_product_pairs_repeated
FROM (
  SELECT basket_id, product_id
  FROM clean.transaction_typed
  GROUP BY basket_id, product_id
  HAVING COUNT(*) > 1
) x;


SELECT
  CASE WHEN quantity = 0 AND sales_value = 0 THEN 'qty zero, sales zero'
       WHEN quantity > 0 AND sales_value = 0 THEN 'qty positive, sales zero'
       ELSE 'qty zero, sales positive' END AS grp,
  COUNT(*) AS line_items,
  SUM(CASE WHEN retail_disc < 0 OR coupon_disc < 0 OR coupon_match_disc < 0 THEN 1 ELSE 0 END) AS rows_with_a_discount
FROM clean.transaction_typed
WHERE quantity = 0 OR sales_value = 0
GROUP BY
  CASE WHEN quantity = 0 AND sales_value = 0 THEN 'qty zero, sales zero'
       WHEN quantity > 0 AND sales_value = 0 THEN 'qty positive, sales zero'
       ELSE 'qty zero, sales positive' END;


-- 1. How many baskets would vanish?
SELECT COUNT(*) AS baskets_that_vanish
FROM (
  SELECT basket_id
  FROM clean.transaction_typed
  GROUP BY basket_id
  HAVING SUM(CASE WHEN quantity = 0 AND sales_value = 0 THEN 0 ELSE 1 END) = 0
) b;

--2. How much discount money do those rows hold?
SELECT
  SUM(retail_disc)       AS retail_disc,
  SUM(coupon_disc)       AS coupon_disc,
  SUM(coupon_match_disc) AS coupon_match_disc
FROM clean.transaction_typed
WHERE quantity = 0 AND sales_value = 0;


-- Build the final cleaned table for analysis
SELECT *
INTO clean.transaction_clean
FROM clean.transaction_typed
WHERE NOT (quantity = 0 AND sales_value = 0);



-- Data Exploration in clean.product table

-- CHECK 1: Missing or invalid IDs

SELECT COUNT(*) as total_rows, 
    COUNT (DISTINCT product_id) as product_id
FROM clean.product;



-- CHECK 2: Does every product sold have a row, and how much revenue is at stake if not?

SELECT COUNT(DISTINCT t.product_id) as total_products_sold,
    COUNT(DISTINCT CASE WHEN p.product_id IS NULL THEN t.product_id END) as missing_from_product_table,
    SUM(CASE WHEN p.product_id IS NULL THEN t.sales_value ELSE 0 END) as total_sales_without_product
FROM clean.transaction_clean t
LEFT JOIN clean.product p 
    ON t.product_id = p.product_id



-- 3. Revenue by department, with blanks made visible

SELECT COALESCE(NULLIF(p.department, ''), '(blank or missing)') AS department,
    COUNT(DISTINCT t.product_id) AS products_sold,
    SUM(sales_value) as total_sales
FROM clean.transaction_clean t 
JOIN clean.product p
    ON t.product_id = p.product_id
GROUP BY COALESCE(NULLIF(p.department, ''), '(blank or missing)')
ORDER BY total_sales DESC;