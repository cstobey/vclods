# The password must not appear in any process's command line while a query runs (anyone on the host can read it with ps).
# Checks the proposed connection in suites/engines/fixed_connections/ (the framework's own one fails this: KNOWN_BUGS.md, entry 57).
: | :
. "$LOCAL_DIR/suites/engines/fixed_connections/postgres_connection"
echo "SELECT pg_sleep(5);" | vclod_operation fx_pg_wait.sql >/dev/null 2>&1 &
sleep 2
cat /proc/[0-9]*/cmdline 2>/dev/null | tr '\0' '\n' | PW="$NT_POSTGRES_PASSWORD" awk '/[p]sql/ {s=1} index($0, ENVIRON["PW"]) {n++} END {print "client was running: " s+0; print "processes showing the password: " n+0}'
wait
