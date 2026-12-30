echo the setting names the output file | OUT_EXT_FILE=out_setting_name vclod_operation out_set.out
echo the output directory can be set | OUT_EXT_DIR="$NT_CAPTURE_DIR" vclod_operation out_dir.out
cat "$NT_CAPTURE_DIR/out_dir-fixed"
echo the tee directory can be set | TEE_EXT_DIR="$NT_CAPTURE_DIR" vclod_operation tee_dir.tee >/dev/null
cat "$NT_CAPTURE_DIR/tee_dir-fixed"
