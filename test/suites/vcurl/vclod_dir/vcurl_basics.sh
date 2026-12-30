vcurl_run "$TEST_WEBHOST/cgi-bin/query?plain=get"
echo "status $(vcurl_get_http_status_code) type $(vcurl_get_header_value Content-Type)"
VCURL_OPTIONS="-d from=options"
vcurl_run "$TEST_WEBHOST/cgi-bin/query"
VCURL_OPTIONS=""
next_page()
{
  JQ_EXT_OPT="-r" JQ_EXT_PROG=".next" vclod_operation get_next_url.jq <"$VCURL_LAST_OUTPUT" 2>/dev/null | sed "s/^null$//"
}
vcurl_while next_page "$TEST_WEBHOST/next_page_1.json"
printf "%s\n" "$TEST_WEBHOST/page_1.json" "$TEST_WEBHOST/page_2.json" | vcurl_multi_run
