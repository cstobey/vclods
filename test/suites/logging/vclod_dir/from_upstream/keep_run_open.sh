: | : # without a pipeline first, ksh93u+ does not wait for the sleep below (KNOWN_BUGS.md, entry 48)
# Silent helper: test_orphans.sh's background job prints 1 second after its parent ends, and vclod_do_dir stops
# leftover jobs when the whole run ends (add_cleanup_children). The original suite was one long run; this suite is
# short, so this keeps the run open long enough for the orphan's line to be logged.
sleep 2
