# the exit code is dropped: it differs between runs (see KNOWN_BUGS.md, entry 5)
printf '%s\n' 'echo this shouldnt show up' 'echo this shouldnt show up either' | vclod_operation para_stopped.para-sh 2>/dev/null || :
