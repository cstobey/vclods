printf '%s\n' 'para keeps a back\slash' | vclod_operation para_raw.para-err
printf '%s\n' 'split keeps a back\slash' | SPLIT_EXT_COUNT=5 SPLIT_EXT_OPERATION=err vclod_operation split_raw.split
