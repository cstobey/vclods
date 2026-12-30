: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/postgres_connection"
q='SELECT this_should_fail;'
echo "$q" | vclod_operation fx_pg_err.sql 2>&1 >/dev/null | grep -c 'does not exist' | sed 's/^/error lines on stderr: /'
echo "$q" | vclod_operation fx_pg_err_rc.sql >/dev/null 2>&1 && echo "a failing query returned 0" || echo "a failing query returns non-zero"
echo 'SELECT 1;' | vclod_operation fx_pg_ok_rc.sql >/dev/null 2>&1 && echo "a good query returns 0" || echo "a good query returned non-zero"
