( export VCLOD_HOST="$VCLOD_MYSQL_HOST" VCLOD_USER="$VCLOD_MYSQL_USER" VCLOD_PASSWORD="$VCLOD_MYSQL_PASSWORD" VCLOD_DB="$VCLOD_MYSQL_DB"
  unset VCLOD_MYSQL_HOST VCLOD_MYSQL_USER VCLOD_MYSQL_PASSWORD VCLOD_MYSQL_DB
  echo "SELECT 'generic VCLOD_ settings are the last fallback';" | vclod_operation conn_generic.sql )
echo "SELECT CONCAT('the prefix beats the engine default: ', DATABASE());" | VCLOD_SRC_DB=information_schema vclod_operation conn_prefix.sql
