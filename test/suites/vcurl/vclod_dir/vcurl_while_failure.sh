next_page() { return 0 ; }
vcurl_while next_page "$TEST_WEBHOST/status/500" && echo this shouldnt show up || echo vcurl_while reports the failed request
