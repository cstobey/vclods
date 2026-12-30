echo this line goes to slack as raw text | SLACK_API_URL="$TEST_WEBHOST/capture/slack_raw" SLACK_EXT_USE_RAW_TEXT=1 SLACK_EXT_NAME=tester SLACK_EXT_EMOJI=:test: vclod_operation slack_raw.slack-my_channel
jq -r ".channel, .username, .icon_emoji, .text" "$NT_CAPTURE_DIR/slack_raw"
echo this line goes to slack as an attachment | SLACK_API_URL="$TEST_WEBHOST/capture/slack_block" vclod_operation slack_block.slack
jq -r ".channel, .username, .attachments[0].blocks[0].text.text" "$NT_CAPTURE_DIR/slack_block"
echo the channel can come from a setting | SLACK_API_URL="$TEST_WEBHOST/capture/slack_chan" SLACK_EXT_CHANNEL=set_channel vclod_operation slack_chan.slack
jq -r ".channel" "$NT_CAPTURE_DIR/slack_chan"
