-- ============================================================
-- File    : 06_clean.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Clean the data in the staging table stg_used_cars.
--           Every step prints how many rows it changed
--           ("N rows updated." in the Script Output). The expected
--           counts are written next to each step. They come from
--           the data quality counts in data/dataset_card.md.
--           The raw file data/raw/used_cars.csv is never changed.
-- Run     : ONCE, after 05_staging_load.sql shows 4009 rows.
--           Use Run Script (toolbar button or Fn + F5).
--           To start again: DELETE FROM stg_used_cars, drop the 3
--           numeric columns and import the CSV again.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

PROMPT === BEFORE CLEANING: rows in staging (expected 4009) ===
SELECT COUNT(*) AS rows_before FROM stg_used_cars;

-- ------------------------------------------------------------
-- STEP 1: trim spaces at the start and end of every text column
--         Expected: 0 rows updated (the file has no extra spaces)
-- ------------------------------------------------------------
PROMPT === STEP 1: trim spaces (expected 0) ===

UPDATE stg_used_cars
SET    brand = TRIM(brand), model = TRIM(model), model_year = TRIM(model_year),
       milage = TRIM(milage), fuel_type = TRIM(fuel_type), engine = TRIM(engine),
       transmission = TRIM(transmission), ext_col = TRIM(ext_col),
       int_col = TRIM(int_col), accident = TRIM(accident),
       clean_title = TRIM(clean_title), price = TRIM(price)
WHERE  brand <> TRIM(brand) OR model <> TRIM(model) OR model_year <> TRIM(model_year)
    OR milage <> TRIM(milage) OR fuel_type <> TRIM(fuel_type) OR engine <> TRIM(engine)
    OR transmission <> TRIM(transmission) OR ext_col <> TRIM(ext_col)
    OR int_col <> TRIM(int_col) OR accident <> TRIM(accident)
    OR clean_title <> TRIM(clean_title) OR price <> TRIM(price);

-- ------------------------------------------------------------
-- STEP 2: placeholders become NULL
--         The dash and "not supported" mean "no value".
--         The dash is written as UNISTR('\2013').
-- ------------------------------------------------------------
PROMPT === STEP 2a: fuel_type dash or not supported (expected 47: 45 + 2) ===
UPDATE stg_used_cars SET fuel_type = NULL
WHERE  fuel_type IN (UNISTR('\2013'), 'not supported');

PROMPT === STEP 2b: engine dash (expected 45) ===
UPDATE stg_used_cars SET engine = NULL WHERE engine = UNISTR('\2013');

PROMPT === STEP 2c: transmission dash (expected 4) ===
UPDATE stg_used_cars SET transmission = NULL WHERE transmission = UNISTR('\2013');

PROMPT === STEP 2d: ext_col dash (expected 15) ===
UPDATE stg_used_cars SET ext_col = NULL WHERE ext_col = UNISTR('\2013');

PROMPT === STEP 2e: int_col dash (expected 133) ===
UPDATE stg_used_cars SET int_col = NULL WHERE int_col = UNISTR('\2013');

-- ------------------------------------------------------------
-- STEP 3: fix brand names that were cut short.
--         The missing word is at the start of the model column.
--         Example: brand "Land" + model "Rover Range Rover Sport ..."
--         becomes brand "Land Rover" + model "Range Rover Sport ..."
-- ------------------------------------------------------------
PROMPT === STEP 3a: Land -> Land Rover (expected 130) ===
UPDATE stg_used_cars
SET    brand = 'Land Rover', model = SUBSTR(model, LENGTH('Rover ') + 1)
WHERE  brand = 'Land' AND model LIKE 'Rover %';

PROMPT === STEP 3b: Alfa -> Alfa Romeo (expected 19) ===
UPDATE stg_used_cars
SET    brand = 'Alfa Romeo', model = SUBSTR(model, LENGTH('Romeo ') + 1)
WHERE  brand = 'Alfa' AND model LIKE 'Romeo %';

PROMPT === STEP 3c: Aston -> Aston Martin (expected 9) ===
UPDATE stg_used_cars
SET    brand = 'Aston Martin', model = SUBSTR(model, LENGTH('Martin ') + 1)
WHERE  brand = 'Aston' AND model LIKE 'Martin %';

-- ------------------------------------------------------------
-- STEP 4: merge spelling variants
-- ------------------------------------------------------------
-- Colours written in capitals become the normal spelling (BLACK -> Black)
PROMPT === STEP 4a: ext_col in capitals (expected 4: BLACK 3 + BLUE 1) ===
UPDATE stg_used_cars SET ext_col = INITCAP(ext_col)
WHERE  ext_col IN ('BLACK', 'BLUE');

PROMPT === STEP 4b: int_col in capitals (expected 7: BEIGE 1, BLACK 4, ORANGE 1, WHITE 1) ===
UPDATE stg_used_cars SET int_col = INITCAP(int_col)
WHERE  int_col IN ('BEIGE', 'BLACK', 'ORANGE', 'WHITE');

-- Gearbox: A/T means Automatic and M/T means Manual
PROMPT === STEP 4c: transmission A/T -> Automatic (expected 2433) ===
UPDATE stg_used_cars SET transmission = REPLACE(transmission, 'A/T', 'Automatic')
WHERE  transmission LIKE '%A/T%';

PROMPT === STEP 4d: transmission M/T -> Manual (expected 357) ===
UPDATE stg_used_cars SET transmission = REPLACE(transmission, 'M/T', 'Manual')
WHERE  transmission LIKE '%M/T%';

PROMPT === STEP 4e: 8-SPEED Automatic -> 8-Speed Automatic (expected 2) ===
UPDATE stg_used_cars SET transmission = '8-Speed Automatic'
WHERE  transmission = '8-SPEED Automatic';

-- ------------------------------------------------------------
-- STEP 5: remove duplicate rows (all 12 columns the same).
--         The first row of each group is kept.
--         Expected: 0 rows deleted (the raw file has no duplicates)
-- ------------------------------------------------------------
PROMPT === STEP 5: remove duplicate rows (expected 0) ===

DELETE FROM stg_used_cars
WHERE  ROWID IN (
  SELECT rid
  FROM  (SELECT ROWID AS rid,
                ROW_NUMBER() OVER (
                  PARTITION BY brand, model, model_year, milage, fuel_type, engine,
                               transmission, ext_col, int_col, accident, clean_title, price
                  ORDER BY stg_id) AS rn
         FROM   stg_used_cars)
  WHERE rn > 1);

-- ------------------------------------------------------------
-- STEP 6: convert text to numbers
--         The original text columns stay. Three new number columns
--         are added and filled.
-- ------------------------------------------------------------
PROMPT === STEP 6a: check that every value can be converted (expected 0 / 0 / 0) ===

SELECT SUM(CASE WHEN VALIDATE_CONVERSION(model_year AS NUMBER) = 0 THEN 1 ELSE 0 END) AS bad_year,
       SUM(CASE WHEN VALIDATE_CONVERSION(REPLACE(REPLACE(milage, ',', ''), ' mi.', '') AS NUMBER) = 0 THEN 1 ELSE 0 END) AS bad_mileage,
       SUM(CASE WHEN VALIDATE_CONVERSION(REPLACE(REPLACE(price, '$', ''), ',', '') AS NUMBER) = 0 THEN 1 ELSE 0 END) AS bad_price
FROM   stg_used_cars;

ALTER TABLE stg_used_cars ADD (
  model_year_num  NUMBER(4),
  mileage_num     NUMBER(8),
  price_num       NUMBER(10,2)
);

PROMPT === STEP 6b: text -> numbers (expected 4009) ===

UPDATE stg_used_cars
SET    model_year_num = TO_NUMBER(model_year),
       mileage_num    = TO_NUMBER(REPLACE(REPLACE(milage, ',', ''), ' mi.', '')),
       price_num      = TO_NUMBER(REPLACE(REPLACE(price, '$', ''), ',', ''));

COMMIT;

-- ------------------------------------------------------------
-- RESULT CHECKS after cleaning
-- ------------------------------------------------------------
PROMPT === AFTER CLEANING: rows (expected 4009) ===
SELECT COUNT(*) AS rows_after FROM stg_used_cars;

PROMPT === AFTER CLEANING: distinct values and empty values ===
-- Expected: brands 57, brand+model pairs 1899, transmissions 48
--           empty: fuel 217 (170 + 47), engine 45, transmission 4, ext_col 15, int_col 133
SELECT COUNT(DISTINCT brand)                       AS distinct_brands,
       COUNT(DISTINCT brand || '|' || model)       AS distinct_brand_model,
       COUNT(DISTINCT transmission)                AS distinct_transmissions,
       SUM(CASE WHEN fuel_type    IS NULL THEN 1 ELSE 0 END) AS fuel_empty,
       SUM(CASE WHEN engine       IS NULL THEN 1 ELSE 0 END) AS engine_empty,
       SUM(CASE WHEN transmission IS NULL THEN 1 ELSE 0 END) AS transmission_empty,
       SUM(CASE WHEN ext_col      IS NULL THEN 1 ELSE 0 END) AS ext_col_empty,
       SUM(CASE WHEN int_col      IS NULL THEN 1 ELSE 0 END) AS int_col_empty
FROM   stg_used_cars;

PROMPT === AFTER CLEANING: numbers (expected min year 1974, max year 2024, min price 2000, max price 2954083) ===
SELECT MIN(model_year_num) AS min_year, MAX(model_year_num) AS max_year,
       MAX(mileage_num)    AS max_mileage,
       MIN(price_num)      AS min_price, MAX(price_num) AS max_price
FROM   stg_used_cars;

PROMPT === AFTER CLEANING: the fixed brands (expected: Land Rover 130, Alfa Romeo 19, Aston Martin 9) ===
SELECT brand, COUNT(*) AS cars
FROM   stg_used_cars
WHERE  brand IN ('Land Rover', 'Alfa Romeo', 'Aston Martin', 'Land', 'Alfa', 'Aston')
GROUP  BY brand
ORDER  BY brand;
