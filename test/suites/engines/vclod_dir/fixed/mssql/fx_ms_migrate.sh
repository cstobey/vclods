: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/mssql_connection"
# mysql rows into SQL Server through .dst, with no GO lines anywhere (the connection adds them)
ms_clean() { grep -v '^[[:space:]]*$' ; }
echo "DROP TABLE IF EXISTS nt_fx_ms_rows; CREATE TABLE nt_fx_ms_rows (id INT PRIMARY KEY, name VARCHAR(50));" | vclod_operation fx_ms_mk.sql 2>&1 | ms_clean || :
echo "SELECT CONCAT('INSERT INTO nt_fx_ms_rows VALUES (', n, ', ''migrated row ', n, ''');') FROM (SELECT 1 AS n UNION SELECT 2) x;" | VCLOD_SRC_ENGINE=mysql vclod_operation fx_ms_mig.dst.sql 2>&1 | ms_clean || :
echo "SELECT CONCAT(id, ': ', name) FROM nt_fx_ms_rows ORDER BY id;" | vclod_operation fx_ms_back.sql 2>&1 | ms_clean || :
