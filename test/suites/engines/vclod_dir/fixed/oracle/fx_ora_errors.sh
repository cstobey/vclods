: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/oracle_connection"
# the proposed connection (fixed_connections/): errors alert and fail the operation (entry 51), a failed login does too, a good query returns 0
q='SELECT * FROM nt_no_such_table;'
echo "$q" | vclod_operation fx_ora_err.sql 2>&1 >/dev/null | grep -c 'ORA-00942' | sed 's/^/error lines on stderr: /'
echo "$q" | vclod_operation fx_ora_err_out.sql 2>/dev/null | grep -c 'ORA-00942' | sed 's/^/error lines on stdout: /'
echo "$q" | vclod_operation fx_ora_err_rc.sql >/dev/null 2>&1 && echo "a failing query returned 0" || echo "a failing query returns non-zero"
echo 'SELECT 1 FROM DUAL;' | vclod_operation fx_ora_ok_rc.sql >/dev/null 2>&1 && echo "a good query returns 0" || echo "a good query returned non-zero"
echo 'SELECT 1 FROM DUAL;' | VCLOD_ORACLE_PASSWORD=not_the_password vclod_operation fx_ora_login_rc.sql >/dev/null 2>&1 && echo "a failed login returned 0" || echo "a failed login returns non-zero"
echo 'SELECT 1 FROM DUAL;' | VCLOD_ORACLE_PASSWORD=not_the_password vclod_operation fx_ora_login.sql 2>&1 >/dev/null | grep -c 'ORA-01017' | sed 's/^/login error lines on stderr: /'
