: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/mssql_connection"
# the proposed connection (fixed_connections/): errors alert (entry 56), exit codes are right (entries 41, 53), PRINT output stays on stdout (-r0, not -r1)
q='SELECT * FROM nt_no_such_table;'
echo "$q" | vclod_operation fx_ms_err.sql 2>&1 >/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stderr: /'
echo "$q" | vclod_operation fx_ms_err_out.sql 2>/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stdout: /'
echo "$q" | vclod_operation fx_ms_err_rc.sql >/dev/null 2>&1 && echo "a failing query returned 0" || echo "a failing query returns non-zero"
echo 'SELECT 1;' | vclod_operation fx_ms_ok_rc.sql >/dev/null 2>&1 && echo "a good query returns 0" || echo "a good query returned non-zero"
echo "PRINT 'info only'; SELECT 'after print';" | vclod_operation fx_ms_print.sql 2>&1 >/dev/null | grep -c 'info only' | sed 's/^/PRINT lines on stderr: /'
echo "PRINT 'info only'; SELECT 'after print';" | vclod_operation fx_ms_print_out.sql 2>/dev/null | grep -c 'info only' | sed 's/^/PRINT lines on stdout: /'
