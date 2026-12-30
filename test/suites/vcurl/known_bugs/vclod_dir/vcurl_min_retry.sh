# Entry 16: with VCURL_MIN_RETRY_AFTER unset, a 429 with Retry-After: 1 must still wait the documented 3 seconds.
# The time of two plain requests is subtracted, so a slow, busy host cannot make the bug look fixed.
unset VCURL_MIN_RETRY_AFTER
typeset -F3 s base wait
s=$SECONDS ; vcurl_run "$TEST_WEBHOST/status/200" >/dev/null ; vcurl_run "$TEST_WEBHOST/status/200" >/dev/null
base=$(( SECONDS - s ))
s=$SECONDS ; vcurl_run "$TEST_WEBHOST/retry/nt_min_wait/1" >/dev/null # 429 then 200: two requests plus the wait
wait=$(( SECONDS - s - base ))
echo "the documented 3 second minimum wait was applied: $(( wait >= 2.5 ? 1 : 0 ))"
