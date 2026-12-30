echo "('a row')" | vclod_operation nt_gen.batch.etl-nt_min | grep -c "binlog_format='ROW'" | sed 's/^/row based replication statements by default: /'
echo "('a row')" | ETL_EXT_ROW_REP=0 vclod_operation nt_gen_norow.batch.etl-nt_min | grep -c "binlog_format='ROW'" | sed 's/^/with ETL_EXT_ROW_REP=0: /'
: | ETL_EXT_ERR_ON_EMPTY=1 vclod_operation nt_empty.etl-nt_min
: | ETL_EXT_FILE=nt_min vclod_operation nt_empty_file.etl
echo "CREATE TABLE IF NOT EXISTS nt_min (id INT AUTO_INCREMENT PRIMARY KEY, name VARCHAR(50) NOT NULL UNIQUE);" | vclod_operation nt_min_table.sql
echo "('a debug row')" | ETL_EXT_DEBUG=1 vclod_operation nt_dbg.etlsql-nt_min 2>&1 | sed -E 's/[0-9]+$/<id>/'
