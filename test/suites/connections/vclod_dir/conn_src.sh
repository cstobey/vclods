cat << 'STMT' | SQL_EXT_ENVSUBST=0 vclod_operation conn_src_raw.sql
SELECT 'a literal $HOME survives on the source too';
STMT
