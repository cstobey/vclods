: | : # external commands follow (KNOWN_BUGS.md, entry 48)
# the server certificate names "mssql" only, so connecting by IP address must be refused: proof that sqlcmd checks it
ip="$(getent hosts "$VCLOD_MSSQL_HOST" | awk '{print $1; exit}')"
out="$(echo 'SELECT 1;' | VCLOD_MSSQL_HOST="$ip" vclod_operation ms_by_ip.sql 2>&1)"
case "$out" in *[Cc]ertificate*) echo "a host name the certificate does not cover is refused" ;; *) echo "not refused: $out" | head -3 ;; esac
