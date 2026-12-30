# an Oracle error must reach stderr (any stderr line is an alert) and fail the operation
echo "SELECT * FROM nt_no_such_table;" | vclod_operation ora_err.sql 2>&1 >/dev/null | grep -c 'ORA-00942' || :
echo "SELECT * FROM nt_no_such_table;" | vclod_operation ora_err_rc.sql >/dev/null 2>&1 && echo "a failing query returned 0" || echo "a failing query returns non-zero"
echo "SELECT * FROM nt_no_such_table;" | vclod_operation ora_err_out.sql 2>/dev/null | grep -c 'ORA-00942' | sed 's/^/error lines on stdout: /'
