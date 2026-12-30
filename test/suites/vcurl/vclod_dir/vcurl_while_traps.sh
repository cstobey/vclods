traps_next() { # second request: arguments with brace, glob and bracket characters; then stop with a non-zero status
  [ "$VCURL_LOOP_COUNTER" -eq 1 ] && printf '%s\n' "$TEST_WEBHOST/cgi-bin/query" -d 'v={a,b}*?[c]' && return 0
  return 1
}
vcurl_while traps_next "$TEST_WEBHOST/cgi-bin/query?first=call"
echo "IFS is unchanged: $([ "$IFS" = $' \t\n' ] && echo yes || echo no)"
