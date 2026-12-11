-- Name: Kenneth
-- Student ID: 20252SEN344
-- Group: B
-- Script: 01_create_pdb.sql

CREATE PLUGGABLE DATABASE b_20252sen344_kenneth_car_db
  ADMIN USER pdb_tmp IDENTIFIED BY tmp123
  FILE_NAME_CONVERT = ('pdbseed', 'b_20252sen344_kenneth_car_db');

ALTER PLUGGABLE DATABASE b_20252sen344_kenneth_car_db OPEN;
ALTER PLUGGABLE DATABASE b_20252sen344_kenneth_car_db SAVE STATE;

SHOW PDBS;
