-- ============================================================
-- File    : 02_constraints.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Add PRIMARY KEY, UNIQUE, FOREIGN KEY and CHECK
--           constraints. Every constraint is named, ENABLED
--           and VALIDATED. Constraint indexes are stored in
--           the car_idx tablespace.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- ------------------------------------------------------------
-- 1. PRIMARY KEYS (surrogate identity keys)
-- ------------------------------------------------------------

ALTER TABLE brand        ADD CONSTRAINT pk_brand        PRIMARY KEY (brand_id)        USING INDEX TABLESPACE car_idx;
ALTER TABLE fuel_type    ADD CONSTRAINT pk_fuel_type    PRIMARY KEY (fuel_type_id)    USING INDEX TABLESPACE car_idx;
ALTER TABLE transmission ADD CONSTRAINT pk_transmission PRIMARY KEY (transmission_id) USING INDEX TABLESPACE car_idx;
ALTER TABLE color        ADD CONSTRAINT pk_color        PRIMARY KEY (color_id)        USING INDEX TABLESPACE car_idx;
ALTER TABLE seller       ADD CONSTRAINT pk_seller       PRIMARY KEY (seller_id)       USING INDEX TABLESPACE car_idx;
ALTER TABLE buyer        ADD CONSTRAINT pk_buyer        PRIMARY KEY (buyer_id)        USING INDEX TABLESPACE car_idx;
ALTER TABLE model        ADD CONSTRAINT pk_model        PRIMARY KEY (model_id)        USING INDEX TABLESPACE car_idx;
ALTER TABLE car          ADD CONSTRAINT pk_car          PRIMARY KEY (car_id)          USING INDEX TABLESPACE car_idx;
ALTER TABLE sale         ADD CONSTRAINT pk_sale         PRIMARY KEY (sale_id)         USING INDEX TABLESPACE car_idx;

-- ------------------------------------------------------------
-- 2. UNIQUE constraints
-- ------------------------------------------------------------

ALTER TABLE brand        ADD CONSTRAINT uq_brand_brand_name               UNIQUE (brand_name)                USING INDEX TABLESPACE car_idx;
ALTER TABLE fuel_type    ADD CONSTRAINT uq_fuel_type_fuel_name            UNIQUE (fuel_name)                 USING INDEX TABLESPACE car_idx;
ALTER TABLE transmission ADD CONSTRAINT uq_transmission_transmission_name UNIQUE (transmission_name)        USING INDEX TABLESPACE car_idx;
ALTER TABLE color        ADD CONSTRAINT uq_color_color_name               UNIQUE (color_name)                USING INDEX TABLESPACE car_idx;
ALTER TABLE seller       ADD CONSTRAINT uq_seller_phone                   UNIQUE (phone)                     USING INDEX TABLESPACE car_idx;
ALTER TABLE buyer        ADD CONSTRAINT uq_buyer_phone                    UNIQUE (phone)                     USING INDEX TABLESPACE car_idx;
-- A model name is unique inside one brand (two brands may use the same name)
ALTER TABLE model        ADD CONSTRAINT uq_model_brand_id_model_name      UNIQUE (brand_id, model_name)      USING INDEX TABLESPACE car_idx;
-- One car can be sold only once
ALTER TABLE sale         ADD CONSTRAINT uq_sale_car_id                    UNIQUE (car_id)                    USING INDEX TABLESPACE car_idx;

-- ------------------------------------------------------------
-- 3. FOREIGN KEYS with delete rules
-- ------------------------------------------------------------

-- CASCADE: a model cannot exist without its brand
ALTER TABLE model ADD CONSTRAINT fk_model_brand
  FOREIGN KEY (brand_id) REFERENCES brand (brand_id) ON DELETE CASCADE;

-- NO ACTION (Oracle default): cars and sales history must not be lost
ALTER TABLE car ADD CONSTRAINT fk_car_model
  FOREIGN KEY (model_id) REFERENCES model (model_id);
ALTER TABLE car ADD CONSTRAINT fk_car_seller
  FOREIGN KEY (seller_id) REFERENCES seller (seller_id);
ALTER TABLE sale ADD CONSTRAINT fk_sale_car
  FOREIGN KEY (car_id) REFERENCES car (car_id);
ALTER TABLE sale ADD CONSTRAINT fk_sale_buyer
  FOREIGN KEY (buyer_id) REFERENCES buyer (buyer_id);

-- SET NULL: these columns are optional, the car stays on record
ALTER TABLE car ADD CONSTRAINT fk_car_fuel_type
  FOREIGN KEY (fuel_type_id) REFERENCES fuel_type (fuel_type_id) ON DELETE SET NULL;
ALTER TABLE car ADD CONSTRAINT fk_car_transmission
  FOREIGN KEY (transmission_id) REFERENCES transmission (transmission_id) ON DELETE SET NULL;
ALTER TABLE car ADD CONSTRAINT fk_car_exterior_color
  FOREIGN KEY (exterior_color_id) REFERENCES color (color_id) ON DELETE SET NULL;
ALTER TABLE car ADD CONSTRAINT fk_car_interior_color
  FOREIGN KEY (interior_color_id) REFERENCES color (color_id) ON DELETE SET NULL;

-- ------------------------------------------------------------
-- 4. CHECK constraints
-- ------------------------------------------------------------

ALTER TABLE car ADD CONSTRAINT ck_car_model_year
  CHECK (model_year BETWEEN 1900 AND 2100);
ALTER TABLE car ADD CONSTRAINT ck_car_mileage
  CHECK (mileage >= 0);
ALTER TABLE car ADD CONSTRAINT ck_car_price
  CHECK (price > 0);
ALTER TABLE car ADD CONSTRAINT ck_car_status
  CHECK (status IN ('Available', 'Sold'));
ALTER TABLE car ADD CONSTRAINT ck_car_accident_history
  CHECK (accident_history IN ('At least 1 accident or damage reported', 'None reported'));
ALTER TABLE car ADD CONSTRAINT ck_car_clean_title
  CHECK (clean_title = 'Yes');
ALTER TABLE sale ADD CONSTRAINT ck_sale_sale_price
  CHECK (sale_price > 0);
ALTER TABLE sale ADD CONSTRAINT ck_sale_sale_date
  CHECK (sale_date >= DATE '2000-01-01');

-- ------------------------------------------------------------
-- 5. Check: name, type, table, status, validated
--    (P = primary key, U = unique, R = foreign key, C = check or not null)
-- ------------------------------------------------------------

SELECT constraint_name, constraint_type, table_name, status, validated
FROM   user_constraints
WHERE  constraint_type IN ('P', 'U', 'R', 'C')
ORDER  BY table_name, constraint_type, constraint_name;

-- Must return no rows: no system-generated names
SELECT constraint_name, table_name
FROM   user_constraints
WHERE  constraint_name LIKE 'SYS\_C%' ESCAPE '\';
