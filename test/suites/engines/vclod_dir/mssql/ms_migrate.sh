# mysql rows become SQL Server inserts through .dst, then are read back (see ms_basic.sh for the error handling)
echo "DROP TABLE IF EXISTS nt_ms_rows; CREATE TABLE nt_ms_rows (id INT PRIMARY KEY, name VARCHAR(50));" | vclod_operation ms_mk.sql 2>&1 | grep -v ' returned 1$' || :
echo "SELECT CONCAT('INSERT INTO nt_ms_rows VALUES (', n, ', ''migrated row ', n, ''');') FROM (SELECT 1 AS n UNION SELECT 2) x;" | VCLOD_SRC_ENGINE=mysql vclod_operation ms_mig.dst.sql 2>&1 | grep -v ' returned 1$' || :
echo "SELECT CONCAT(id, ': ', name) FROM nt_ms_rows ORDER BY id;" | vclod_operation ms_back.sql 2>&1 | grep -v ' returned 1$' || :
