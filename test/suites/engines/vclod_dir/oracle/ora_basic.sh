echo "SELECT 'hello from oracle' FROM DUAL;" | vclod_operation ora_hello.sql
echo "SELECT LEVEL FROM DUAL CONNECT BY LEVEL <= 2;" | vclod_operation ora_rows.sql
echo "SELECT RPAD('x', 100, 'x') FROM DUAL;" | vclod_operation ora_long.sql
