# Sourced by run_tests.sh. The checks need every log line in a syslog file (NT_SYSLOG_FILE, default /var/log/messages).
# In the test image (NT_IN_IMAGE=1) nothing runs a syslog daemon: the entrypoint only starts rsyslogd for its default
# command, and the stock config expects journald, so start one that writes /var/log/messages.
# On a host, the host's own rsyslog must already write NT_SYSLOG_FILE (environment/requirements.sh checks it).
NT_SYSLOG_FILE="${NT_SYSLOG_FILE:-/var/log/messages}"
if [ "${NT_IN_IMAGE:-0}" -eq 1 ] && ! ps -C rsyslogd >/dev/null 2>&1 ; then
  cat >"$LOCAL_DIR/work/rsyslog.conf" << EOF
module(load="imuxsock")
module(load="builtin:omfile" Template="RSYSLOG_TraditionalFileFormat")
*.* $NT_SYSLOG_FILE
EOF
  rsyslogd -f "$LOCAL_DIR/work/rsyslog.conf" -i "$LOCAL_DIR/work/rsyslogd.pid" || err "to start rsyslogd"
  for i in {1..50} ; do [ -S /dev/log ] && break ; sleep 0.1 ; done
  [ -S /dev/log ] || err "to get a syslog socket at /dev/log"
fi
read_syslog() { # prints the syslog file; uses sudo -n when it is not readable (as the framework's original suite did)
  if [ -r "$NT_SYSLOG_FILE" ] ; then cat "$NT_SYSLOG_FILE" ; else sudo -n cat "$NT_SYSLOG_FILE" ; fi
}
