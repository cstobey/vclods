echo '{"a":"inline programs work"}' | JQ_EXT_OPT=-r JQ_EXT_PROG=.a vclod_operation jq_inline.jq
echo '{"a":"wrong","b":"the option wins over the inline program"}' | JQ_EXT_OPT=-r JQ_EXT_PROG=.a vclod_operation jq_opt.jq-pick_b
echo '{"c":"programs can come from another directory"}' | JQ_EXT_OPT=-r JQ_EXT_DIR="$INPUT_DIR/parts" vclod_operation jq_dir.jq-pick_c
