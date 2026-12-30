vcurl_run "$TEST_WEBHOST/status/404"
echo "a 404 returns $? and status $(vcurl_get_http_status_code)"
vcurl_run "$TEST_WEBHOST/redirect"
echo "after the redirect the status is $(vcurl_get_http_status_code)"
vcurl_run http://127.0.0.1:9/
echo "a refused connection returns $?"
