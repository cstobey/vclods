# With the GO workaround (entry 53) a SQL Server error must reach stderr, where it alerts, and not stdout
printf '%s\n' "SELECT * FROM nt_no_such_table;" GO | vclod_operation ms_go_syntax.sql 2>&1 >/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stderr: /'
printf '%s\n' "SELECT * FROM nt_no_such_table;" GO | vclod_operation ms_go_syntax_out.sql 2>/dev/null | grep -c 'Invalid object name' | sed 's/^/error lines on stdout: /'
