echo warnings can be turned off | ADD_EXT_WARN=0 vclod_operation add_quiet.add-nofile
echo files can come from another directory | ADD_EXT_DIR="$INPUT_DIR/parts" ADD_EXT_FILE=named_part vclod_operation add_dir.end
