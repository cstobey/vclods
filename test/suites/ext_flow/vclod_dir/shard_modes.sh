echo 'echo serial shard $SHARD_NUMBER' | SHARD_EXT_COUNT=3 SHARD_EXT_SLEEP_INTERVAL=-1 vclod_operation shard_serial.shard
echo 'echo timed shard $SHARD_NUMBER' | SHARD_EXT_COUNT=2 SHARD_EXT_SLEEP_INTERVAL=1 vclod_operation shard_timed.shard
echo 'echo command shard $SHARD_NUMBER' | SHARD_EXT_COUNT=2 SHARD_EXT_SLEEP_INTERVAL='echo between shards' vclod_operation shard_cmd.shard
