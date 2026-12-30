echo 'echo the m operation ran for $VCLOD_DST_HOST' | M_EXT_CONNS=hosta M_EXT_OPERATION=sh vclod_operation m_op.m
echo 'echo the connection list came from a script: $VCLOD_DST_HOST' | M_EXT_DIR="$INPUT_DIR/parts" M_EXT_CONN_SCRIPT=m_conns.sh M_EXT_OPERATION=sh vclod_operation m_script.m
