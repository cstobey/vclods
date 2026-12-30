# Entry 56 workaround: MSSQL_CONN_OPT='-r1' makes sqlcmd write error messages to stderr, where they alert
MSSQL_CONN_OPT='-r1'
printf '%s\n' "SELECT * FROM nt_no_such_table;" GO | vclod_operation ms_r1_err.sql 2>&1 >/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stderr: /'
printf '%s\n' "SELECT * FROM nt_no_such_table;" GO | vclod_operation ms_r1_err_out.sql 2>/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stdout: /'
printf '%s\n' "SET NOCOUNT ON; SELECT 'rows still arrive with -r1';" GO | vclod_operation ms_r1_ok.sql 2>&1 | grep -v -e ' returned 1$' -e '^[[:space:]]*$' || :
