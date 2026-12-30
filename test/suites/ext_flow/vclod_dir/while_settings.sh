: | WHILE_EXT_REQUIRE_OUTPUT=1 WHILE_EXT_OPERATION=sh-while_part vclod_operation while_output.while
echo "the loop stopped after $(grep -c run "$NT_CAPTURE_DIR/while_output") runs"
