echo "SELECT 'a host with a port works';" | VCLOD_POSTGRES_HOST="$VCLOD_POSTGRES_HOST:5432" vclod_operation pg_port.sql
