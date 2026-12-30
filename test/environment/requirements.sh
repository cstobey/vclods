#!/bin/ksh
# Preflight check for test/run_tests.sh: lists everything the suite needs that this machine lacks.
# Usage: requirements.sh   (exit 0 = ready, 2 = something is missing; each problem is printed as ---MISSING …)
# Inside the test image (NT_IN_IMAGE=1) the syslog file is not checked: the runner starts its own rsyslogd there.
# Outside Docker the suite runs on Linux only (see test/README.md, "Run it without Docker").

missing=0
miss() { printf -- '---MISSING %s\n' "$*" >&2 ; missing=1 ; }
need_cmd() { # <command> [what it is for]
  command -v "$1" >/dev/null 2>&1 || miss "command $1${2:+ ($2)}"
}

[ "$(uname -s)" = Linux ] || miss "Linux: the framework needs /proc, /dev/shm and GNU tools (this is $(uname -s))"

# the framework (DEPENDENCIES) and the runner; mail, hostname, sqlcmd and sqlplus are stubbed by environment/stubs/bin
for c in ksh basename cat curl diff comm dirname env envsubst find git grep head jq mkfifo mktemp mysql paste psql \
  python3 readlink sed sh sleep sort sshpass stat stdbuf sync tee tr cut xargs which ps ; do
  need_cmd "$c"
done
[ -x /usr/bin/python3 ] || miss "/usr/bin/python3 (test_py_shebang.shebang starts with #! /usr/bin/python3)"
# GNU flavours: the framework's awk is gawk (gensub, @include, switch), and it relies on GNU find, sed, sort, readlink
awk --version 2>/dev/null | grep -q 'GNU Awk' || miss "awk must be GNU awk (gawk)"
find / -maxdepth 0 -regextype posix-egrep >/dev/null 2>&1 || miss "GNU find (-regextype)"
printf '2\n10\n' | sort -V >/dev/null 2>&1 || miss "GNU sort (-V)"
sed --version 2>/dev/null | grep -q GNU || miss "GNU sed"
ps -C ps >/dev/null 2>&1 || miss "procps ps (ps -C)"
ksh -c 'echo ${.sh.version}' 2>/dev/null | grep -q 93 || miss "ksh must be ksh93"

[ -r /proc/meminfo ] || miss "/proc/meminfo (the logger waits on it after every script)"
[ -d /dev/shm ] && [ -w /dev/shm ] || miss "a writable /dev/shm (lock and error files)"

# databases: the same variables the vclods-docker stack sets (see README.md for the grants they need)
for v in NT_MARIADB_HOST NT_MARIADB_USER NT_MARIADB_PASSWORD NT_POSTGRES_HOST NT_POSTGRES_USER NT_POSTGRES_PASSWORD ; do
  eval "[ -n \"\${$v:-}\" ]" || miss "environment variable $v"
done

# syslog: every log line must reach the syslog file the checks read
if [ "${NT_IN_IMAGE:-0}" -ne 1 ] ; then
  f="${NT_SYSLOG_FILE:-/var/log/messages}"
  if [ ! -r "$f" ] && ! sudo -n test -r "$f" 2>/dev/null ; then
    miss "a readable syslog file at $f (set NT_SYSLOG_FILE, e.g. /var/log/syslog; rsyslog must write it; sudo -n is tried)"
  fi
  [ -S /dev/log ] || miss "a syslog socket at /dev/log"
fi

exit $((missing * 2))
