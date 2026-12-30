# a SQL Server error must reach stderr (any stderr line is an alert)
echo "SELECT * FROM nt_no_such_table;" | vclod_operation ms_syntax.sql 2>&1 >/dev/null | grep -c 'Invalid object name' || :
echo "SELECT * FROM nt_no_such_table;" | vclod_operation ms_syntax_out.sql 2>/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stdout: /'
