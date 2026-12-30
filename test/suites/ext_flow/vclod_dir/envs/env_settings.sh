echo 'echo the env file can come from settings: $ENV_TEST_OTHER' | ENV_EXT_DIR="$INPUT_DIR/other" ENV_EXT_FILE=env_other_cfg ENV_EXT_OPERATION=err.sh vclod_operation env_set.env
