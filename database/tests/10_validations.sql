-- ============================================================
-- File    : 10_validation.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Validate the loaded data:
--           1. staging row counts compared with the tables
--           2. no child row is missing its parent (no orphans)
--           3. all constraints are still ENABLED and VALIDATED
-- Run     : Run Script. Read-only, safe to run many times.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

-- ------------------------------------------------------------
-- 1. ROW COUNTS: staging compared with the tables
--    Every line must say MATCH.
--    SELLER (150), BUYER (250) and SALE (501) have no staging
--    counterpart, because they are sample data created by
--    07_load_tables.sql. Their counts are shown in part 4.
-- ------------------------------------------------------------
PROMPT === 1. ROW COUNTS: staging vs tables (all must be MATCH) ===

WITH c AS (
  SELECT 'Cars: staging rows vs CAR' AS check_name,
         (SELECT COUNT(*) FROM stg_used_cars) AS staging_count,
         (SELECT COUNT(*) FROM car)           AS table_count
  FROM dual
  UNION ALL
  SELECT 'Distinct brands vs BRAND',
         (SELECT COUNT(DISTINCT brand) FROM stg_used_cars),
         (SELECT COUNT(*) FROM brand)
  FROM dual
  UNION ALL
  SELECT 'Distinct brand + model vs MODEL',
         (SELECT COUNT(*) FROM (SELECT DISTINCT brand, model FROM stg_used_cars)),
         (SELECT COUNT(*) FROM model)
  FROM dual
  UNION ALL
  SELECT 'Distinct fuel types vs FUEL_TYPE',
         (SELECT COUNT(DISTINCT fuel_type) FROM stg_used_cars),
         (SELECT COUNT(*) FROM fuel_type)
  FROM dual
  UNION ALL
  SELECT 'Distinct transmissions vs TRANSMISSION',
         (SELECT COUNT(DISTINCT transmission) FROM stg_used_cars),
         (SELECT COUNT(*) FROM transmission)
  FROM dual
  UNION ALL
  SELECT 'Distinct colours vs COLOR',
         (SELECT COUNT(*) FROM (SELECT ext_col FROM stg_used_cars WHERE ext_col IS NOT NULL
                                UNION
                                SELECT int_col FROM stg_used_cars WHERE int_col IS NOT NULL)),
         (SELECT COUNT(*) FROM color)
  FROM dual
)
SELECT check_name, staging_count, table_count,
       CASE WHEN staging_count = table_count THEN 'MATCH' ELSE 'DIFFERENT' END AS result
FROM   c;

-- ------------------------------------------------------------
-- 2. ORPHAN CHECK: child rows without a parent. Every line must be 0.
-- ------------------------------------------------------------
PROMPT === 2. ORPHANS: child rows without a parent (all must be 0) ===

SELECT 'MODEL without BRAND' AS check_name, COUNT(*) AS orphan_rows
FROM   model m WHERE NOT EXISTS (SELECT 1 FROM brand b WHERE b.brand_id = m.brand_id)
UNION ALL
SELECT 'CAR without MODEL', COUNT(*)
FROM   car c WHERE NOT EXISTS (SELECT 1 FROM model m WHERE m.model_id = c.model_id)
UNION ALL
SELECT 'CAR without SELLER', COUNT(*)
FROM   car c WHERE NOT EXISTS (SELECT 1 FROM seller s WHERE s.seller_id = c.seller_id)
UNION ALL
SELECT 'CAR with a missing FUEL_TYPE', COUNT(*)
FROM   car c WHERE c.fuel_type_id IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM fuel_type f WHERE f.fuel_type_id = c.fuel_type_id)
UNION ALL
SELECT 'CAR with a missing TRANSMISSION', COUNT(*)
FROM   car c WHERE c.transmission_id IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM transmission t WHERE t.transmission_id = c.transmission_id)
UNION ALL
SELECT 'CAR with a missing exterior COLOR', COUNT(*)
FROM   car c WHERE c.exterior_color_id IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM color o WHERE o.color_id = c.exterior_color_id)
UNION ALL
SELECT 'CAR with a missing interior COLOR', COUNT(*)
FROM   car c WHERE c.interior_color_id IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM color o WHERE o.color_id = c.interior_color_id)
UNION ALL
SELECT 'SALE without CAR', COUNT(*)
FROM   sale s WHERE NOT EXISTS (SELECT 1 FROM car c WHERE c.car_id = s.car_id)
UNION ALL
SELECT 'SALE without BUYER', COUNT(*)
FROM   sale s WHERE NOT EXISTS (SELECT 1 FROM buyer b WHERE b.buyer_id = s.buyer_id)
UNION ALL
-- business rule checks: status and sales must agree
SELECT 'CAR marked Sold but no SALE', COUNT(*)
FROM   car c WHERE c.status = 'Sold'
   AND NOT EXISTS (SELECT 1 FROM sale s WHERE s.car_id = c.car_id)
UNION ALL
SELECT 'SALE for a car not marked Sold', COUNT(*)
FROM   sale s JOIN car c ON c.car_id = s.car_id WHERE c.status <> 'Sold';

-- ------------------------------------------------------------
-- 3. CONSTRAINTS: all must still be ENABLED and VALIDATED
-- ------------------------------------------------------------
PROMPT === 3a. CONSTRAINT STATUS (P = primary key, U = unique, R = foreign key, C = check or not null) ===

SELECT constraint_type, status, validated, COUNT(*) AS constraints
FROM   user_constraints
WHERE  table_name IN ('BRAND','MODEL','FUEL_TYPE','TRANSMISSION','COLOR',
                      'SELLER','BUYER','CAR','SALE')
GROUP  BY constraint_type, status, validated
ORDER  BY constraint_type;

PROMPT === 3b. Constraints that are NOT enabled or NOT validated (must return no rows) ===

SELECT constraint_name, table_name, status, validated
FROM   user_constraints
WHERE  table_name IN ('BRAND','MODEL','FUEL_TYPE','TRANSMISSION','COLOR',
                      'SELLER','BUYER','CAR','SALE')
  AND (status <> 'ENABLED' OR validated <> 'VALIDATED');

-- ------------------------------------------------------------
-- 4. FINAL ROW COUNTS: main tables should hold 100 to 500+ rows
-- ------------------------------------------------------------
PROMPT === 4. ROW COUNTS of all tables ===

SELECT 'BRAND' AS table_name, COUNT(*) AS rows_in_table FROM brand
UNION ALL SELECT 'FUEL_TYPE',    COUNT(*) FROM fuel_type
UNION ALL SELECT 'TRANSMISSION', COUNT(*) FROM transmission
UNION ALL SELECT 'COLOR',        COUNT(*) FROM color
UNION ALL SELECT 'SELLER',       COUNT(*) FROM seller
UNION ALL SELECT 'BUYER',        COUNT(*) FROM buyer
UNION ALL SELECT 'MODEL',        COUNT(*) FROM model
UNION ALL SELECT 'CAR',          COUNT(*) FROM car
UNION ALL SELECT 'SALE',         COUNT(*) FROM sale;
