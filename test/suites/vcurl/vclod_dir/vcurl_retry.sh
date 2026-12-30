VCURL_MIN_RETRY_AFTER=1 # keep the waits short
vcurl_run "$TEST_WEBHOST/retry/vcurl_seconds/1"
vcurl_run "$TEST_WEBHOST/retry/vcurl_date/date"
