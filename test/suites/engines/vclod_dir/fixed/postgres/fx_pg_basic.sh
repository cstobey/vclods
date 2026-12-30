: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/postgres_connection"
echo "SELECT 'fixed postgres hello';" | vclod_operation fx_pg_hello.sql 2>&1
echo "SELECT 'a host with a port works';" | VCLOD_POSTGRES_HOST="$VCLOD_POSTGRES_HOST:5432" vclod_operation fx_pg_port.sql 2>&1
