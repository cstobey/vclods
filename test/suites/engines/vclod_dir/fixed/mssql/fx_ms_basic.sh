: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/mssql_connection"
# the proposed connection (fixed_connections/): no GO line is needed (entry 53) and no 'returned 1' line appears (entry 41)
echo "SELECT 'fixed hello'; SELECT n FROM (VALUES (1),(2)) AS v(n) ORDER BY n;" | vclod_operation fx_ms_hello.sql 2>&1 | grep -v '^[[:space:]]*$' || :
