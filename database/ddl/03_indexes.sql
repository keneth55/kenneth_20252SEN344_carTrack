-- ============================================================
-- File    : 03_indexes.sql
-- Name    : TUMWINE Keneth
-- Student : 20252SEN344
-- Group   : B
-- Project : CarTrack (Used Car Sales Tracker)
-- Purpose : Create indexes on foreign keys and on columns used
--           often in WHERE, JOIN and ORDER BY. All indexes are
--           stored in the car_idx tablespace.
-- Connect : as keneth admin user, in PDB B_20252SEN344_KENNETH_CAR_DB
-- ============================================================

SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') AS pdb_name FROM dual;

-- ------------------------------------------------------------
-- 1. Foreign key indexes
--    Oracle does not index foreign keys by itself. Without an
--    index, a join is slower and a parent delete scans the whole
--    child table.
--
--    Two foreign keys need no extra index because they are
--    already the FIRST column of a unique index:
--      model.brand_id -> uq_model_brand_id_model_name (brand_id, model_name)
--      sale.car_id    -> uq_sale_car_id (car_id)
-- ------------------------------------------------------------

-- Join CAR to MODEL, and delete check on MODEL
CREATE INDEX idx_car_model_id          ON car (model_id)          TABLESPACE car_idx;

-- Join CAR to SELLER, and delete check on SELLER
CREATE INDEX idx_car_seller_id         ON car (seller_id)         TABLESPACE car_idx;

-- Join CAR to FUEL_TYPE, and ON DELETE SET NULL on FUEL_TYPE
CREATE INDEX idx_car_fuel_type_id      ON car (fuel_type_id)      TABLESPACE car_idx;

-- Join CAR to TRANSMISSION, and ON DELETE SET NULL on TRANSMISSION
CREATE INDEX idx_car_transmission_id   ON car (transmission_id)   TABLESPACE car_idx;

-- Join CAR to COLOR (outside colour), and ON DELETE SET NULL on COLOR
CREATE INDEX idx_car_exterior_color_id ON car (exterior_color_id) TABLESPACE car_idx;

-- Join CAR to COLOR (inside colour), and ON DELETE SET NULL on COLOR
CREATE INDEX idx_car_interior_color_id ON car (interior_color_id) TABLESPACE car_idx;

-- Join SALE to BUYER, and delete check on BUYER
CREATE INDEX idx_sale_buyer_id         ON sale (buyer_id)         TABLESPACE car_idx;

-- ------------------------------------------------------------
-- 2. Indexes for frequent searches
-- ------------------------------------------------------------

-- COMPOSITE index: the clerk searches available cars in a price range
-- (WHERE status = 'Available' AND price BETWEEN ... ORDER BY price)
CREATE INDEX idx_car_status_price      ON car (status, price)     TABLESPACE car_idx;

-- FUNCTION-BASED index: case-insensitive search by model name
-- (WHERE UPPER(model_name) = 'RX 350')
CREATE INDEX idx_model_upper_model_name ON model (UPPER(model_name)) TABLESPACE car_idx;

-- Date reports: sales per month or per year, ORDER BY sale_date
CREATE INDEX idx_sale_sale_date        ON sale (sale_date)        TABLESPACE car_idx;

-- ------------------------------------------------------------
-- 3. Check: every index, its table, columns and tablespace
-- ------------------------------------------------------------

SELECT i.index_name,
       i.table_name,
       i.uniqueness,
       i.tablespace_name,
       LISTAGG(c.column_name, ', ') WITHIN GROUP (ORDER BY c.column_position) AS columns_indexed
FROM   user_indexes i
JOIN   user_ind_columns c ON c.index_name = i.index_name
GROUP  BY i.index_name, i.table_name, i.uniqueness, i.tablespace_name
ORDER  BY i.table_name, i.index_name;
