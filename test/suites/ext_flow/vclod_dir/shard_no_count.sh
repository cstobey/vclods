echo 'echo this shouldnt show up' | vclod_operation shard_missing.shard 2>&1 | grep -Eo 'SHARD_EXT_COUNT: parameter not set|shard_missing.shard returned [0-9]+'
