# The password must not appear in any process's command line while a query runs (anyone on the host can read it with ps).
# Checks the framework's own connection: sqlcmd and sqlplus overwrite the password in their argument list after start-up,
# so this passes (only the PostgreSQL connection leaks it: KNOWN_BUGS.md, entry 57).
: | :
printf '%s\n' "WAITFOR DELAY '00:00:05';" GO | vclod_operation ms_wait.sql >/dev/null 2>&1 &
sleep 2
cat /proc/[0-9]*/cmdline 2>/dev/null | tr '\0' '\n' | PW="$NT_MSSQL_APP_PASSWORD" awk '/sql[c]md/ {s=1} index($0, ENVIRON["PW"]) {n++} END {print "client was running: " s+0; print "processes showing the password: " n+0}'
wait
