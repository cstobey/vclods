printf '%s\n' 'MSG' 'arithmetic still runs: $((2+3))' 'three lines make two batches' | LITSH_EXT_BATCH_SIZE=2 HEREDOC_DELIMITER=END vclod_operation litsh_set.litsh
