-- ============================================================
-- File    : 04_views.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Create 4 views: two reporting views (joins), one
--           summary view (GROUP BY) and one protected view
--           (WITH READ ONLY).
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- ------------------------------------------------------------
-- 1. REPORTING VIEW: one readable row for each car.
--    Joins 7 tables. LEFT JOIN is used for the optional columns
--    (fuel, transmission, colours) so cars with missing values
--    still appear.
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW vw_car_details AS
SELECT c.car_id,
       b.brand_name,
       m.model_name,
       c.model_year,
       c.mileage,
       f.fuel_name,
       t.transmission_name,
       ec.color_name AS exterior_color,
       ic.color_name AS interior_color,
       c.engine_description,
       c.accident_history,
       c.clean_title,
       c.price,
       c.status,
       s.seller_name
FROM   car c
JOIN   model m         ON m.model_id        = c.model_id
JOIN   brand b         ON b.brand_id        = m.brand_id
JOIN   seller s        ON s.seller_id       = c.seller_id
LEFT JOIN fuel_type f    ON f.fuel_type_id    = c.fuel_type_id
LEFT JOIN transmission t ON t.transmission_id = c.transmission_id
LEFT JOIN color ec       ON ec.color_id       = c.exterior_color_id
LEFT JOIN color ic       ON ic.color_id       = c.interior_color_id;

-- ------------------------------------------------------------
-- 2. REPORTING VIEW: one readable row for each sale.
--    Used by the manager and by the Power BI dashboard.
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW vw_sale_details AS
SELECT sa.sale_id,
       sa.sale_date,
       b.brand_name,
       m.model_name,
       c.model_year,
       s.seller_name,
       bu.buyer_name,
       c.price      AS asking_price,
       sa.sale_price
FROM   sale sa
JOIN   car c     ON c.car_id     = sa.car_id
JOIN   model m   ON m.model_id   = c.model_id
JOIN   brand b   ON b.brand_id   = m.brand_id
JOIN   seller s  ON s.seller_id  = c.seller_id
JOIN   buyer bu  ON bu.buyer_id  = sa.buyer_id;

-- ------------------------------------------------------------
-- 3. SUMMARY VIEW (GROUP BY): sales totals for each brand.
--    Tells the manager which brands sell best.
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW vw_sales_by_brand AS
SELECT b.brand_name,
       COUNT(*)                      AS cars_sold,
       SUM(sa.sale_price)            AS total_revenue,
       ROUND(AVG(sa.sale_price), 2)  AS avg_sale_price
FROM   sale sa
JOIN   car c    ON c.car_id   = sa.car_id
JOIN   model m  ON m.model_id = c.model_id
JOIN   brand b  ON b.brand_id = m.brand_id
GROUP  BY b.brand_name;

-- ------------------------------------------------------------
-- 4. PROTECTED VIEW (WITH READ ONLY): cars that can still be sold.
--    WITH READ ONLY was chosen because the clerk only needs to
--    look at this list. A sale must be saved through the
--    record_sale procedure (Phase V), so nobody can change a
--    car's status or price through this view.
-- ------------------------------------------------------------

CREATE OR REPLACE VIEW vw_available_cars AS
SELECT c.car_id,
       b.brand_name,
       m.model_name,
       c.model_year,
       c.mileage,
       c.price
FROM   car c
JOIN   model m ON m.model_id = c.model_id
JOIN   brand b ON b.brand_id = m.brand_id
WHERE  c.status = 'Available'
WITH READ ONLY;

-- ------------------------------------------------------------
-- 5. Check: the views exist, and which one is read only
-- ------------------------------------------------------------

SELECT view_name, read_only
FROM   user_views
ORDER  BY view_name;

-- ------------------------------------------------------------
-- 6. Query each view.
--    The tables are empty now, so the results are empty.
--    Run these again after the data is loaded (Task 9) and
--    take the screenshots then.
-- ------------------------------------------------------------

SELECT * FROM vw_car_details      FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_sale_details     FETCH FIRST 10 ROWS ONLY;
SELECT * FROM vw_sales_by_brand   ORDER BY total_revenue DESC;
SELECT * FROM vw_available_cars   FETCH FIRST 10 ROWS ONLY;
