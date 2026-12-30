echo "SELECT 'this shouldnt show up';" | VCLOD_DST_HOST=nonexistent.invalid DST_EXT_IGNORE_NO_CONNECT='the destination is down, skipping this run' vclod_operation dst_skip.dst
