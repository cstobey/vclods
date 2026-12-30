echo "SELECT 1;" | vclod_operation ms_ok.sql >/dev/null 2>&1 && echo "a good query returns 0" || echo "a good query returned non-zero"
