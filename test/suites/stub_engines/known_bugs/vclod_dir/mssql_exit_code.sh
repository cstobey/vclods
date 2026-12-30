echo "SELECT 'ok';" | VCLOD_SRC_ENGINE=mssql VCLOD_MSSQL_HOST=mssql.invalid VCLOD_MSSQL_DB=stubdb VCLOD_MSSQL_USER=stubuser VCLOD_MSSQL_PASSWORD=stubpass vclod_operation mssql_ok.sql >/dev/null && echo a good query is a success
echo "SELECT STUB_FAIL;" | VCLOD_SRC_ENGINE=mssql VCLOD_MSSQL_HOST=mssql.invalid VCLOD_MSSQL_DB=stubdb VCLOD_MSSQL_USER=stubuser VCLOD_MSSQL_PASSWORD=stubpass vclod_operation mssql_fail.sql
echo the script carries on
