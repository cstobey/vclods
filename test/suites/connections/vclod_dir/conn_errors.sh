( unset VCLOD_MYSQL_DB ; echo "SELECT 'this shouldnt show up';" | vclod_operation conn_no_db.sql )
echo "SELECT 'this shouldnt show up';" | VCLOD_SRC_ENGINE=nosuchdb vclod_operation conn_engine.sql
echo "SELECT 'this shouldnt show up';" | VCLOD_SRC_HOST=nonexistent.invalid SQL_EXT_IGNORE_NO_CONNECT='the source is down, skipping this run' vclod_operation conn_ignore_msg.sql
