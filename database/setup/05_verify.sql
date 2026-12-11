-- Name: TUMWINE Kenneth
-- Student ID: 20252SEN344
-- Group: B
-- Project: car
-- Script: 05_verify.sql

-- 1. PDB exists and is open
SELECT name, open_mode FROM v$pdbs;

-- 2. Admin user default and temp tablespaces
SELECT username, default_tablespace, temporary_tablespace
FROM dba_users WHERE username = 'KENNETH_ADMIN';

-- 3. Tablespaces: size, autoextend, max size
SELECT t.tablespace_name, f.file_name,
       f.bytes/1024/1024 AS size_mb,
       f.autoextensible,
       f.maxbytes/1024/1024 AS max_mb
FROM dba_tablespaces t
JOIN dba_data_files f ON t.tablespace_name = f.tablespace_name
WHERE t.tablespace_name LIKE 'CAR%'
UNION ALL
SELECT t.tablespace_name, f.file_name,
       f.bytes/1024/1024, f.autoextensible, f.maxbytes/1024/1024
FROM dba_tablespaces t
JOIN dba_temp_files f ON t.tablespace_name = f.tablespace_name
WHERE t.tablespace_name LIKE 'CAR%';

-- 4. Archive log mode
SELECT log_mode FROM v$database;
