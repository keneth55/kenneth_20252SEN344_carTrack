-- Name: TUMWINE Kenneth
-- Student ID: 20252SEN344
-- Group: B
-- Script: 01_create_pdb.sql
ALTER SESSION SET CONTAINER =  b_20252sen344_kenneth_car_db;

CREATE USER kenneth_admin IDENTIFIED BY Mom123;
GRANT DBA TO kenneth_admin;
GRANT CREATE SESSION TO kenneth_admin; 
