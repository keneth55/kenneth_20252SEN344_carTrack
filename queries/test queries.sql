-- ============================================================
-- File    : test_queries.sql  (folder: queries/)
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Test queries on the loaded data: joins, GROUP BY,
--           subqueries and the 4 views. Read-only.
-- Run     : Run Script. Click each result tab to see the table.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

-- ============================================================
-- A. JOINS
-- ============================================================

PROMPT === A1. INNER JOIN of 4 tables: the first 10 cars with brand, model and seller ===
SELECT c.car_id, b.brand_name, m.model_name, c.model_year, c.price, s.seller_name
FROM   car c
JOIN   model m  ON m.model_id  = c.model_id
JOIN   brand b  ON b.brand_id  = m.brand_id
JOIN   seller s ON s.seller_id = c.seller_id
ORDER  BY c.car_id
FETCH  FIRST 10 ROWS ONLY;

PROMPT === A2. LEFT JOIN: cars with no fuel type (expected 217) ===
SELECT COUNT(*) AS cars_without_fuel_type
FROM   car c
LEFT JOIN fuel_type f ON f.fuel_type_id = c.fuel_type_id
WHERE  f.fuel_type_id IS NULL;

PROMPT === A3. JOIN of 6 tables: the first 10 sales (buyer, seller, car, prices) ===
SELECT sa.sale_id, sa.sale_date, bu.buyer_name, se.seller_name,
       b.brand_name, m.model_name, c.price AS asking_price, sa.sale_price
FROM   sale sa
JOIN   car c     ON c.car_id     = sa.car_id
JOIN   model m   ON m.model_id   = c.model_id
JOIN   brand b   ON b.brand_id   = m.brand_id
JOIN   seller se ON se.seller_id = c.seller_id
JOIN   buyer bu  ON bu.buyer_id  = sa.buyer_id
ORDER  BY sa.sale_id
FETCH  FIRST 10 ROWS ONLY;

-- ============================================================
-- B. GROUP BY
-- ============================================================

PROMPT === B1. The 10 brands with the most cars ===
SELECT b.brand_name, COUNT(*) AS cars, ROUND(AVG(c.price), 2) AS avg_price
FROM   car c
JOIN   model m ON m.model_id = c.model_id
JOIN   brand b ON b.brand_id = m.brand_id
GROUP  BY b.brand_name
ORDER  BY cars DESC
FETCH  FIRST 10 ROWS ONLY;

PROMPT === B2. Average price and mileage for each fuel type (more than 50 cars) ===
SELECT f.fuel_name, COUNT(*) AS cars,
       ROUND(AVG(c.price), 2)   AS avg_price,
       ROUND(AVG(c.mileage), 0) AS avg_mileage
FROM   car c
JOIN   fuel_type f ON f.fuel_type_id = c.fuel_type_id
GROUP  BY f.fuel_name
HAVING COUNT(*) > 50
ORDER  BY cars DESC;

PROMPT === B3. Sales and revenue for each month (first 12 months) ===
SELECT TO_CHAR(sale_date, 'YYYY-MM') AS sale_month,
       COUNT(*)        AS sales,
       SUM(sale_price) AS revenue
FROM   sale
GROUP  BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER  BY sale_month
FETCH  FIRST 12 ROWS ONLY;

-- ============================================================
-- C. SUBQUERIES
-- ============================================================

PROMPT === C1. Scalar subquery: cars priced above the average price ===
SELECT COUNT(*) AS cars_above_average,
       (SELECT ROUND(AVG(price), 2) FROM car) AS average_price
FROM   car
WHERE  price > (SELECT AVG(price) FROM car);

PROMPT === C2. IN subquery: brands that have at least one sold car ===
SELECT brand_name
FROM   brand
WHERE  brand_id IN (SELECT m.brand_id
                    FROM   model m
                    JOIN   car c  ON c.model_id = m.model_id
                    JOIN   sale s ON s.car_id   = c.car_id)
ORDER  BY brand_name;

PROMPT === C3. NOT EXISTS subquery: sellers who have no sold car ===
SELECT COUNT(*) AS sellers_without_a_sale
FROM   seller se
WHERE  NOT EXISTS (SELECT 1
                   FROM   car c
                   JOIN   sale s ON s.car_id = c.car_id
                   WHERE  c.seller_id = se.seller_id);

PROMPT === C4. Correlated subquery: cars priced above the average of their own brand (first 10) ===
SELECT c.car_id, b.brand_name, m.model_name, c.price
FROM   car c
JOIN   model m ON m.model_id = c.model_id
JOIN   brand b ON b.brand_id = m.brand_id
WHERE  c.price > (SELECT AVG(c2.price)
                  FROM   car c2
                  JOIN   model m2 ON m2.model_id = c2.model_id
                  WHERE  m2.brand_id = m.brand_id)
ORDER  BY c.price DESC
FETCH  FIRST 10 ROWS ONLY;

-- ============================================================
-- D. THE 4 VIEWS
-- ============================================================

PROMPT === D1. vw_car_details (reporting view, first 10 rows) ===
SELECT * FROM vw_car_details ORDER BY car_id FETCH FIRST 10 ROWS ONLY;

PROMPT === D2. vw_sale_details (reporting view, first 10 rows) ===
SELECT * FROM vw_sale_details ORDER BY sale_id FETCH FIRST 10 ROWS ONLY;

PROMPT === D3. vw_sales_by_brand (summary view, top 10 by revenue) ===
SELECT * FROM vw_sales_by_brand ORDER BY total_revenue DESC FETCH FIRST 10 ROWS ONLY;

PROMPT === D4. vw_available_cars (protected view, first 10 rows) ===
SELECT * FROM vw_available_cars ORDER BY car_id FETCH FIRST 10 ROWS ONLY;

PROMPT === D5. The read-only view refuses changes (this error is EXPECTED) ===
UPDATE vw_available_cars SET price = 1 WHERE car_id = 1;
