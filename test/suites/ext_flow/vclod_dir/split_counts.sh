printf '%s\n' 1 2 3 4 5 | SPLIT_EXT_COUNT=2 vclod_operation split_uneven.split-awk-split_count
printf '%s\n' 6 7 8 | SPLIT_EXT_COUNT=10 vclod_operation split_single.split-awk-split_count
: | SPLIT_EXT_COUNT=2 vclod_operation split_empty.split-awk-split_count
