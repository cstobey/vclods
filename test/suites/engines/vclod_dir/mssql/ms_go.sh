# Entry 53 workaround: piped SQL runs only when it ends with a GO line. Through the framework (-y 0 -X) no column
# header or dash line is printed (checked in run 17); if one appears, the expected log catches it as (dashes).
# Blank lines and entry 41's 'returned 1' are dropped.
ms_clean() { grep -v -e ' returned 1$' -e '^[[:space:]]*$' | sed -E 's/[[:space:]]+$//;s/^-+$/(dashes)/' ; }
printf '%s\n' "SET NOCOUNT ON; SELECT 'hello with go' AS greeting;" GO | vclod_operation ms_go_hello.sql 2>&1 | ms_clean || :
