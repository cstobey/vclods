: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/oracle_connection"
cat << 'STMT' | vclod_operation fx_ora_mk.sql
BEGIN EXECUTE IMMEDIATE 'DROP TABLE nt_fx_ora_rows'; EXCEPTION WHEN OTHERS THEN NULL; END;
/
CREATE TABLE nt_fx_ora_rows (id NUMBER PRIMARY KEY, name VARCHAR2(50));
STMT
echo "SELECT CONCAT('INSERT INTO nt_fx_ora_rows VALUES (', n, ', ''migrated row ', n, ''');') FROM (SELECT 1 AS n UNION SELECT 2) x;" | VCLOD_SRC_ENGINE=mysql vclod_operation fx_ora_mig.dst.sql
echo "SELECT id || ': ' || name FROM nt_fx_ora_rows ORDER BY id;" | vclod_operation fx_ora_back.sql
