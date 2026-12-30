# errors are kept (so a mismatch shows them) except the 'returned 1' every mssql query reports today (KNOWN_BUGS.md, entry 41)
echo "SELECT 'hello from sql server'; SELECT n FROM (VALUES (1),(2)) AS v(n) ORDER BY n;" | vclod_operation ms_hello.sql 2>&1 | grep -v ' returned 1$' || :
