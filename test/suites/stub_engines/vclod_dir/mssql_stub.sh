# stderr is dropped here: every mssql call reports 'returned 1' today (see suites/stub_engines/known_bugs/vclod_dir/mssql_exit_code.sh)
echo "SELECT 'sent to the stub';" | VCLOD_SRC_ENGINE=mssql VCLOD_MSSQL_HOST=mssql.invalid VCLOD_MSSQL_DB=stubdb VCLOD_MSSQL_USER=stubuser VCLOD_MSSQL_PASSWORD=stubpass MSSQL_CONN_OPT=-C vclod_operation mssql_args.sql 2>/dev/null || :
