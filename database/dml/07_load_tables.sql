-- ============================================================
-- File    : 07_load_tables.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Load the cleaned staging data into the 9 tables.
--           Parent tables first, then child tables, so every
--           foreign key finds its parent. All constraints stay
--           ENABLED during the load.
--           Brand, fuel, transmission, colour, model and car come
--           from the real data. Sellers, buyers and sales do not
--           exist in the dataset, so they are SAMPLE data created
--           by this script (made-up names and phone numbers, no
--           real people).
-- Run     : ONCE, after 06_clean.sql. Use Run Script.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

-- ------------------------------------------------------------
-- LEVEL 1: parent tables filled from the real data
-- ------------------------------------------------------------

PROMPT === BRAND (expected 57 rows) ===
INSERT INTO brand (brand_name)
SELECT DISTINCT brand
FROM   stg_used_cars
WHERE  brand IS NOT NULL
ORDER  BY brand;

PROMPT === FUEL_TYPE (expected 5 rows) ===
INSERT INTO fuel_type (fuel_name)
SELECT DISTINCT fuel_type
FROM   stg_used_cars
WHERE  fuel_type IS NOT NULL
ORDER  BY fuel_type;

PROMPT === TRANSMISSION (expected 47 rows) ===
INSERT INTO transmission (transmission_name)
SELECT DISTINCT transmission
FROM   stg_used_cars
WHERE  transmission IS NOT NULL
ORDER  BY transmission;

-- One COLOR table is used for both the outside and the inside colour
PROMPT === COLOR (expected 452 rows) ===
INSERT INTO color (color_name)
SELECT ext_col FROM stg_used_cars WHERE ext_col IS NOT NULL
UNION
SELECT int_col FROM stg_used_cars WHERE int_col IS NOT NULL
ORDER  BY 1;

-- ------------------------------------------------------------
-- LEVEL 1: parent tables filled with SAMPLE data
--          150 sellers and 250 buyers. Names are made up from
--          lists, phone numbers are unique and invented.
-- ------------------------------------------------------------

PROMPT === SELLER (expected 150 sample rows) ===
INSERT INTO seller (seller_name, phone, location)
SELECT f.name || ' ' || l.name,
       '078' || LPAD(n.lvl, 7, '0'),
       loc.name
FROM  (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 150) n
JOIN  (SELECT column_value AS name, ROWNUM AS rn
       FROM   TABLE(SYS.ODCIVARCHAR2LIST('Eric','Grace','Jean','Aline','Patrick','Diane','Claude',
                    'Sandrine','Emmanuel','Chantal','David','Ange','Olivier','Vestine','Samuel',
                    'Josiane','Felix','Beatrice','Innocent','Clarisse'))) f
        ON f.rn = MOD(n.lvl, 20) + 1
JOIN  (SELECT column_value AS name, ROWNUM AS rn
       FROM   TABLE(SYS.ODCIVARCHAR2LIST('Mugisha','Uwase','Habimana','Ingabire','Niyonzima','Mukamana',
                    'Nsengimana','Uwimana','Hakizimana','Mutesi','Ndayisaba','Umutoni','Bizimana',
                    'Iradukunda','Nkurunziza','Uwera','Kamanzi','Mukeshimana','Rugamba','Tuyisenge'))) l
        ON l.rn = MOD(TRUNC(n.lvl / 20) + n.lvl * 3, 20) + 1
JOIN  (SELECT column_value AS name, ROWNUM AS rn
       FROM   TABLE(SYS.ODCIVARCHAR2LIST('Gasabo','Kicukiro','Nyarugenge','Huye','Musanze','Rubavu',
                    'Rusizi','Muhanga','Rwamagana','Nyagatare'))) loc
        ON loc.rn = MOD(n.lvl, 10) + 1
ORDER  BY n.lvl;

PROMPT === BUYER (expected 250 sample rows) ===
INSERT INTO buyer (buyer_name, phone, location)
SELECT f.name || ' ' || l.name,
       '079' || LPAD(n.lvl, 7, '0'),
       loc.name
FROM  (SELECT LEVEL AS lvl FROM dual CONNECT BY LEVEL <= 250) n
JOIN  (SELECT column_value AS name, ROWNUM AS rn
       FROM   TABLE(SYS.ODCIVARCHAR2LIST('Alice','Bosco','Cynthia','Didier','Esther','Fabrice','Gloria',
                    'Hassan','Irene','Joseph','Karen','Landry','Marie','Nelson','Odette',
                    'Pascal','Queen','Robert','Solange','Thierry'))) f
        ON f.rn = MOD(n.lvl, 20) + 1
JOIN  (SELECT column_value AS name, ROWNUM AS rn
       FROM   TABLE(SYS.ODCIVARCHAR2LIST('Gatera','Uwamahoro','Karangwa','Nyirahabimana','Munyaneza',
                    'Umuhoza','Ntakirutimana','Mukandayisenga','Rwigema','Uwizeye','Byiringiro',
                    'Mukarugwiza','Nshuti','Ishimwe','Havugimana','Mukakalisa','Twagirayezu',
                    'Umubyeyi','Sibomana','Nyiraneza'))) l
        ON l.rn = MOD(TRUNC(n.lvl / 20) + n.lvl * 7, 20) + 1
JOIN  (SELECT column_value AS name, ROWNUM AS rn
       FROM   TABLE(SYS.ODCIVARCHAR2LIST('Kicukiro','Gasabo','Huye','Nyarugenge','Rubavu','Musanze',
                    'Muhanga','Rusizi','Nyagatare','Rwamagana'))) loc
        ON loc.rn = MOD(n.lvl, 10) + 1
ORDER  BY n.lvl;

-- ------------------------------------------------------------
-- LEVEL 2: MODEL (child of BRAND)
-- ------------------------------------------------------------

PROMPT === MODEL (expected 1899 rows) ===
INSERT INTO model (brand_id, model_name)
SELECT b.brand_id, s.model
FROM  (SELECT DISTINCT brand, model FROM stg_used_cars) s
JOIN   brand b ON b.brand_name = s.brand
ORDER  BY b.brand_id, s.model;

-- ------------------------------------------------------------
-- LEVEL 3: CAR (child of MODEL, SELLER, FUEL_TYPE, TRANSMISSION, COLOR)
--          LEFT JOIN is used for the optional columns, so cars with an
--          empty fuel, gearbox or colour are loaded with NULL.
--          Sellers are given to the cars in turn (round robin).
-- ------------------------------------------------------------

PROMPT === CAR (expected 4009 rows) ===
INSERT INTO car (model_id, seller_id, fuel_type_id, transmission_id,
                 exterior_color_id, interior_color_id, model_year, mileage,
                 engine_description, accident_history, clean_title, price, status)
SELECT m.model_id,
       sel.seller_id,
       f.fuel_type_id,
       t.transmission_id,
       ec.color_id,
       ic.color_id,
       s.model_year_num,
       s.mileage_num,
       s.engine,
       s.accident,
       s.clean_title,
       s.price_num,
       'Available'
FROM   stg_used_cars s
JOIN   brand b  ON b.brand_name = s.brand
JOIN   model m  ON m.brand_id = b.brand_id AND m.model_name = s.model
JOIN  (SELECT seller_id,
              ROW_NUMBER() OVER (ORDER BY seller_id) AS rn,
              COUNT(*) OVER ()                        AS cnt
       FROM   seller) sel
        ON sel.rn = MOD(s.stg_id, sel.cnt) + 1
LEFT JOIN fuel_type f    ON f.fuel_name         = s.fuel_type
LEFT JOIN transmission t ON t.transmission_name = s.transmission
LEFT JOIN color ec       ON ec.color_name       = s.ext_col
LEFT JOIN color ic       ON ic.color_name       = s.int_col
ORDER  BY s.stg_id;

-- ------------------------------------------------------------
-- LEVEL 4: SALE (child of CAR and BUYER). SAMPLE data:
--          every 8th car is sold, to a buyer chosen in turn, on a
--          date between 2025-01-01 and 2026-11-30, for 90% to 100%
--          of the asking price.
-- ------------------------------------------------------------

PROMPT === SALE (expected 501 sample rows) ===
INSERT INTO sale (car_id, buyer_id, sale_date, sale_price)
SELECT c.car_id,
       b.buyer_id,
       DATE '2025-01-01' + MOD(c.rn * 7, 700),
       ROUND(c.price * (0.90 + MOD(c.rn, 11) / 100), 2)
FROM  (SELECT car_id, price,
              ROW_NUMBER() OVER (ORDER BY car_id) AS rn
       FROM   car) c
JOIN  (SELECT buyer_id,
              ROW_NUMBER() OVER (ORDER BY buyer_id) AS rn,
              COUNT(*) OVER ()                       AS cnt
       FROM   buyer) b
        ON b.rn = MOD(c.rn, b.cnt) + 1
WHERE  MOD(c.rn, 8) = 0;

-- A sold car gets the status Sold
PROMPT === CAR status Available -> Sold (expected 501 rows) ===
UPDATE car
SET    status = 'Sold'
WHERE  car_id IN (SELECT car_id FROM sale);

COMMIT;

-- ------------------------------------------------------------
-- CHECK: number of rows in every table
-- Expected: brand 57, fuel_type 5, transmission 47, color 452,
--           seller 150, buyer 250, model 1899, car 4009, sale 501
-- ------------------------------------------------------------

PROMPT === ROW COUNTS ===
SELECT 'BRAND' AS table_name, COUNT(*) AS rows_loaded FROM brand
UNION ALL SELECT 'FUEL_TYPE',    COUNT(*) FROM fuel_type
UNION ALL SELECT 'TRANSMISSION', COUNT(*) FROM transmission
UNION ALL SELECT 'COLOR',        COUNT(*) FROM color
UNION ALL SELECT 'SELLER',       COUNT(*) FROM seller
UNION ALL SELECT 'BUYER',        COUNT(*) FROM buyer
UNION ALL SELECT 'MODEL',        COUNT(*) FROM model
UNION ALL SELECT 'CAR',          COUNT(*) FROM car
UNION ALL SELECT 'SALE',         COUNT(*) FROM sale;

-- Expected: Available 3508, Sold 501
PROMPT === CAR status ===
SELECT status, COUNT(*) AS cars FROM car GROUP BY status ORDER BY status;
