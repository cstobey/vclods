echo "SELECT CONCAT('the dst prefix can be renamed: ', DATABASE());" | DST=VCLOD_OTHER_ VCLOD_OTHER_DB=information_schema vclod_operation conn_dst_prefix.dst
cat << 'STMT' | DST_EXT_ENVSUBST=0 vclod_operation conn_dst_raw.dst
SELECT 'a literal $HOME survives without envsubst';
STMT
echo "SELECT 'the option replaces the mysql flags' AS heading;" | vclod_operation conn_dst_flags.dst-B
