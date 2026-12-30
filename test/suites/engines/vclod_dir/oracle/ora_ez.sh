# a dotted host takes the framework's EZ-connect branch (host + SID); SID FREE is the container database
echo "SELECT 'a dotted host connects by SID' FROM DUAL;" | VCLOD_ORACLE_HOST="$NT_ORACLE_EZ_HOST" VCLOD_ORACLE_DB=FREE VCLOD_ORACLE_USER=system VCLOD_ORACLE_PASSWORD="$NT_ORACLE_PASSWORD" vclod_operation ora_ez.sql
