-- ============================================================
-- File    : 09_cascade_tests.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Demonstrate the delete rules of the foreign keys:
--           ON DELETE CASCADE, ON DELETE SET NULL and NO ACTION.
--           Test rows use ids from 9001 and are rolled back at
--           the end.
-- Run     : Run Script (F5). Some errors are EXPECTED.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

-- ------------------------------------------------------------
-- SETUP: test rows
-- ------------------------------------------------------------
PROMPT === SETUP: insert test rows ===

INSERT INTO brand        (brand_id, brand_name)           VALUES (9001, 'TestBrand');
INSERT INTO brand        (brand_id, brand_name)           VALUES (9002, 'CascadeBrand');
INSERT INTO model        (model_id, brand_id, model_name) VALUES (9001, 9001, 'TestModel');
INSERT INTO model        (model_id, brand_id, model_name) VALUES (9003, 9002, 'CascadeModel1');
INSERT INTO model        (model_id, brand_id, model_name) VALUES (9004, 9002, 'CascadeModel2');
INSERT INTO fuel_type    (fuel_type_id, fuel_name)        VALUES (9001, 'TestFuel');
INSERT INTO color        (color_id, color_name)           VALUES (9001, 'TestColor');
INSERT INTO seller       (seller_id, seller_name, phone)  VALUES (9001, 'Test Seller', '0780000001');
INSERT INTO buyer        (buyer_id, buyer_name, phone)    VALUES (9001, 'Test Buyer',  '0780000002');

INSERT INTO car (car_id, model_id, seller_id, fuel_type_id, exterior_color_id,
                 interior_color_id, model_year, mileage, price)
VALUES (9001, 9001, 9001, 9001, 9001, 9001, 2020, 50000, 15000);

INSERT INTO sale (sale_id, car_id, buyer_id, sale_price)
VALUES (9001, 9001, 9001, 14500);

-- ------------------------------------------------------------
-- TEST 1: ON DELETE CASCADE (fk_model_brand)
--         Deleting a brand also deletes its models.
-- ------------------------------------------------------------
PROMPT === TEST 1 (CASCADE): BEFORE. CascadeBrand has 2 models ===

SELECT COUNT(*) AS models_of_cascadebrand FROM model WHERE brand_id = 9002;

DELETE FROM brand WHERE brand_id = 9002;

PROMPT === TEST 1 (CASCADE): AFTER. The 2 models were deleted with the brand ===

SELECT COUNT(*) AS models_of_cascadebrand FROM model WHERE brand_id = 9002;

-- ------------------------------------------------------------
-- TEST 2: CASCADE is stopped by NO ACTION further down.
--         TestBrand has a model that has a car. The cascade tries to
--         delete the model, but fk_car_model refuses (ORA-02292).
-- ------------------------------------------------------------
PROMPT === TEST 2: delete TestBrand, must be rejected (its model has a car) ===

DELETE FROM brand WHERE brand_id = 9001;

-- ------------------------------------------------------------
-- TEST 3: ON DELETE SET NULL (fk_car_fuel_type)
--         Deleting a fuel type keeps the car and empties its fuel column.
-- ------------------------------------------------------------
PROMPT === TEST 3 (SET NULL): BEFORE. The car has fuel_type_id 9001 ===

SELECT car_id, fuel_type_id FROM car WHERE car_id = 9001;

DELETE FROM fuel_type WHERE fuel_type_id = 9001;

PROMPT === TEST 3 (SET NULL): AFTER. The car still exists, fuel_type_id is NULL ===

SELECT car_id, fuel_type_id FROM car WHERE car_id = 9001;

-- ------------------------------------------------------------
-- TEST 4: ON DELETE SET NULL on the two colour keys
--         (fk_car_exterior_color and fk_car_interior_color)
-- ------------------------------------------------------------
PROMPT === TEST 4 (SET NULL): BEFORE. Both colours are 9001 ===

SELECT car_id, exterior_color_id, interior_color_id FROM car WHERE car_id = 9001;

DELETE FROM color WHERE color_id = 9001;

PROMPT === TEST 4 (SET NULL): AFTER. Both colour columns are NULL, the car remains ===

SELECT car_id, exterior_color_id, interior_color_id FROM car WHERE car_id = 9001;

-- ------------------------------------------------------------
-- TEST 5: NO ACTION (default). The delete is rejected (ORA-02292)
--         when child rows exist.
-- ------------------------------------------------------------
PROMPT === TEST 5a (NO ACTION): delete a car that has a sale, must be rejected (fk_sale_car) ===

DELETE FROM car WHERE car_id = 9001;

PROMPT === TEST 5b (NO ACTION): delete a buyer that has a sale, must be rejected (fk_sale_buyer) ===

DELETE FROM buyer WHERE buyer_id = 9001;

PROMPT === TEST 5c (NO ACTION): delete a seller that has cars, must be rejected (fk_car_seller) ===

DELETE FROM seller WHERE seller_id = 9001;

PROMPT === TEST 5d (NO ACTION): delete a model that has cars, must be rejected (fk_car_model) ===

DELETE FROM model WHERE model_id = 9001;

-- ------------------------------------------------------------
-- CLEAN UP
-- ------------------------------------------------------------
PROMPT === CLEAN UP: ROLLBACK, all tables must be empty again ===

ROLLBACK;

SELECT (SELECT COUNT(*) FROM brand) AS brands,
       (SELECT COUNT(*) FROM model) AS models,
       (SELECT COUNT(*) FROM car)   AS cars,
       (SELECT COUNT(*) FROM sale)  AS sales
FROM   dual;

-- ------------------------------------------------------------
-- HOW KEY UPDATES ARE HANDLED (ON UPDATE CASCADE does not exist in Oracle)
--   1. All primary keys are surrogate identity numbers. They have no
--      business meaning, so they never need to be changed.
--   2. If a key really must change, the safe way is three steps in one
--      transaction: insert the new parent row, UPDATE the child rows to
--      point to it, then delete the old parent row.
--   3. Another way is to create the foreign key as DEFERRABLE, so Oracle
--      checks it at COMMIT and the parent and children can be updated
--      together.
--   4. A business value that can change (for example a brand name) is
--      stored in a normal column, not in the key, so updating it never
--      breaks a relationship.
-- ------------------------------------------------------------
