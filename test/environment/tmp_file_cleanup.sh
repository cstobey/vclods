# Sourced by run_tests.sh after every suite and case has run: the framework must not leave fifos, lock files or
# mktemp files behind.
find /dev/shm "$LOCAL_DIR" -type p | grep . >&2 && err "to clean up fifo files"
find /dev/shm "$LOCAL_DIR/work" -name '*.LCK' | grep . >&2 && err "to clean up lock files"
find "${TMPDIR:-/tmp}" -maxdepth 1 -name 'tmp.*' -type f -user "$(whoami)" 2>/dev/null | grep . >&2 && err 'to cleanup some temp files'
