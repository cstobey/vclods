# ms_migrate.sh with the entry 53 workaround: every batch ends in GO, including the one .dst builds from mysql rows
ms_clean() { grep -v -e ' returned 1$' -e '^[[:space:]]*$' | sed -E 's/[[:space:]]+$//;s/^-+$/(dashes)/' ; }
printf '%s\n' "SET NOCOUNT ON; DROP TABLE IF EXISTS nt_ms_go_rows; CREATE TABLE nt_ms_go_rows (id INT PRIMARY KEY, name VARCHAR(50));" GO |
  vclod_operation ms_go_mk.sql 2>&1 | ms_clean || :
echo "SELECT 'SET NOCOUNT ON;' UNION ALL SELECT CONCAT('INSERT INTO nt_ms_go_rows VALUES (', n, ', ''migrated row ', n, ''');') FROM (SELECT 1 AS n UNION SELECT 2) x UNION ALL SELECT 'GO';" |
  VCLOD_SRC_ENGINE=mysql vclod_operation ms_go_mig.dst.sql 2>&1 | ms_clean || :
printf '%s\n' "SET NOCOUNT ON; SELECT CONCAT(id, ': ', name) AS migrated FROM nt_ms_go_rows ORDER BY id;" GO |
  vclod_operation ms_go_back.sql 2>&1 | ms_clean || :
