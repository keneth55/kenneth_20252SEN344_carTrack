-- ============================================================
-- File    : 08_constraint_tests.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Prove that every constraint type works. Each test
--           that should fail is rejected by Oracle and shows the
--           error message. Test rows use ids from 9001 so they
--           do not use the identity numbers of the real data.
--           Everything is rolled back at the end.
-- Run     : Run Script (F5). The errors are EXPECTED.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name,
       TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS') AS run_time
FROM   dual;

-- ------------------------------------------------------------
-- SETUP: valid parent rows used by the tests
-- ------------------------------------------------------------
PROMPT === SETUP: insert valid test rows ===

INSERT INTO brand  (brand_id, brand_name)               VALUES (9001, 'TestBrand');
INSERT INTO model  (model_id, brand_id, model_name)     VALUES (9001, 9001, 'TestModel');
INSERT INTO seller (seller_id, seller_name, phone)      VALUES (9001, 'Test Seller', '0780000001');
INSERT INTO buyer  (buyer_id, buyer_name, phone)        VALUES (9001, 'Test Buyer',  '0780000002');

-- ------------------------------------------------------------
-- TEST 1: DEFAULT. status is not given, so Oracle must use 'Available'
-- ------------------------------------------------------------
PROMPT === TEST 1 (DEFAULT): status must be Available ===

INSERT INTO car (car_id, model_id, seller_id, model_year, mileage, price)
VALUES (9001, 9001, 9001, 2020, 50000, 15000);

SELECT car_id, status FROM car WHERE car_id = 9001;

-- ------------------------------------------------------------
-- TEST 2: NOT NULL. A brand without a name is rejected (ORA-01400)
-- ------------------------------------------------------------
PROMPT === TEST 2 (NOT NULL): brand_name is NULL, must be rejected ===

INSERT INTO brand (brand_id, brand_name) VALUES (9002, NULL);

-- ------------------------------------------------------------
-- TEST 3: PRIMARY KEY. The same brand_id twice is rejected (ORA-00001)
-- ------------------------------------------------------------
PROMPT === TEST 3 (PRIMARY KEY): brand_id 9001 already exists, must be rejected ===

INSERT INTO brand (brand_id, brand_name) VALUES (9001, 'OtherName');

-- ------------------------------------------------------------
-- TEST 4: UNIQUE. The same brand name twice is rejected (ORA-00001)
-- ------------------------------------------------------------
PROMPT === TEST 4 (UNIQUE): brand_name TestBrand already exists, must be rejected ===

INSERT INTO brand (brand_id, brand_name) VALUES (9003, 'TestBrand');

-- ------------------------------------------------------------
-- TEST 5: FOREIGN KEY. A model for a brand that does not exist
--         is rejected (ORA-02291)
-- ------------------------------------------------------------
PROMPT === TEST 5 (FOREIGN KEY): brand_id 99999 does not exist, must be rejected ===

INSERT INTO model (model_id, brand_id, model_name) VALUES (9002, 99999, 'GhostModel');

-- ------------------------------------------------------------
-- TEST 6: CHECK on price. A price of zero or less is rejected (ORA-02290)
-- ------------------------------------------------------------
PROMPT === TEST 6 (CHECK price): price = -500, must be rejected ===

INSERT INTO car (car_id, model_id, seller_id, model_year, mileage, price)
VALUES (9002, 9001, 9001, 2020, 50000, -500);

-- ------------------------------------------------------------
-- TEST 7: CHECK on status. A status other than Available or Sold
--         is rejected (ORA-02290)
-- ------------------------------------------------------------
PROMPT === TEST 7 (CHECK status): status = Broken, must be rejected ===

INSERT INTO car (car_id, model_id, seller_id, model_year, mileage, price, status)
VALUES (9003, 9001, 9001, 2020, 50000, 15000, 'Broken');

-- ------------------------------------------------------------
-- TEST 8: CHECK on the year. A year before 1900 is rejected (ORA-02290)
-- ------------------------------------------------------------
PROMPT === TEST 8 (CHECK model_year): year 1800, must be rejected ===

INSERT INTO car (car_id, model_id, seller_id, model_year, mileage, price)
VALUES (9004, 9001, 9001, 1800, 50000, 15000);

-- ------------------------------------------------------------
-- TEST 9: CHECK on an UPDATE. A wrong status in an update is rejected
-- ------------------------------------------------------------
PROMPT === TEST 9 (CHECK, UPDATE): set status = Lost, must be rejected ===

UPDATE car SET status = 'Lost' WHERE car_id = 9001;

-- ------------------------------------------------------------
-- TEST 10: UNIQUE on sale.car_id. The same car cannot be sold twice.
--          The first sale works, the second one is rejected (ORA-00001)
-- ------------------------------------------------------------
PROMPT === TEST 10a: first sale of car 9001 (accepted) ===

INSERT INTO sale (sale_id, car_id, buyer_id, sale_price)
VALUES (9001, 9001, 9001, 14500);

SELECT sale_id, car_id, buyer_id, sale_date, sale_price FROM sale WHERE sale_id = 9001;

PROMPT === TEST 10b: second sale of the same car (must be rejected) ===

INSERT INTO sale (sale_id, car_id, buyer_id, sale_price)
VALUES (9002, 9001, 9001, 14000);

-- ------------------------------------------------------------
-- CLEAN UP: remove all test rows
-- ------------------------------------------------------------
PROMPT === CLEAN UP: ROLLBACK, all tables must be empty again ===

ROLLBACK;

SELECT (SELECT COUNT(*) FROM brand) AS brands,
       (SELECT COUNT(*) FROM model) AS models,
       (SELECT COUNT(*) FROM car)   AS cars,
       (SELECT COUNT(*) FROM sale)  AS sales
FROM   dual;
