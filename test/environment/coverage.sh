#!/bin/ksh
# Static coverage report: what the framework declares that no test in test/ names.
# Usage: coverage.sh [--strict]   (--strict: exit 1 when anything is listed)
# Only non-empty files count, so a placeholder file cannot hide a gap. Names in coverage_exempt are skipped.
# VCLOD_BASE_DIR may point at the framework when test/ is not sitting inside it.
# Suites that only run with --all-engines (SUITE_REQUIRES=all-engines) do not count: a default run does not run them.

cd "$(dirname "$0")/.." || exit 1 # test/
FW="${VCLOD_BASE_DIR:-..}"
[ -d "$FW/extensions" ] || { echo >&2 "coverage: no framework at $FW"; exit 1; }
found=0
used="${TMPDIR:-/tmp}/nt_cov_used.$$"
exempt() { grep -Eq "^$1([[:space:]]|\$)" environment/coverage_exempt 2>/dev/null ; }
report() { # <title>: prints stdin as one comma separated line
  typeset list ; list="$(paste -sd',' - | sed 's/,/, /g')"
  [ -n "$list" ] && { printf -- '---UNTESTED %s %s\n' "$1" "$list" >&2 ; found=1 ; }
}
# everything a test author writes: scripts, fixtures, local configs and cases (not the runner, docs or results)
skip_suites="$(grep -l '^SUITE_REQUIRES=all-engines' suites/*/suite.conf 2>/dev/null | xargs -n1 dirname 2>/dev/null)"
test_files() { # suite scripts, fixtures, configs and known bugs (not expected results), and the cases
  { for d in suites/*/ ; do
      d="${d%/}" ; printf '%s\n' $skip_suites | grep -qxF -- "$d" && continue
      find "$d" -type f ! -empty ! -path '*/expected_logs/*' ! -path '*/expected_files/*' ! -name suite.conf ! -name known_failures
    done
    find cases -type f ! -empty
  } 2>/dev/null
}

# extensions: used in a filename, in a directory name (.dir), or in a vclod_operation call
{ test_files | grep -Eo '[.][a-z]+'
  test_files | xargs grep -Eho 'vclod_operation +[^ |;<>)]+' 2>/dev/null | grep -Eo '[.][a-z]+'
} | sort -u >"$used"
ls -1 "$FW/extensions" | sed 's/^/./' | sort | comm -13 "$used" - | sed 's/^[.]//' | report EXTENSIONS

# config variables: every ': "${VAR:=default}"' or ':?' declaration that is not PRIVATE
grep -Eh '^[[:space:]]*:[[:space:]]' "$FW"/extensions/* "$FW"/includes/sh/* "$FW"/post.sh/* "$FW/vclod_do_dir" | grep -v '# *PRIVATE' |
  grep -Eo '[$][{][A-Z][A-Z0-9_]*:[=?]' | sed -E 's/^[$][{]//;s/:[=?]$//' | sort -u | while read -r v ; do
    exempt "$v" && continue
    test_files | xargs grep -lw -- "$v" >/dev/null 2>&1 || printf '%s\n' "$v"
  done | report 'CONFIG VARS'

# functions: defined in the includes or connections and not PRIVATE
grep -Eh '^(function +[A-Za-z_][A-Za-z0-9_]*|[A-Za-z_][A-Za-z0-9_]* *[(][)])' "$FW"/includes/sh/* "$FW"/connections/* | grep -v '# *PRIVATE' |
  sed -E 's/^function +//;s/[^A-Za-z0-9_].*$//' | sort -u | while read -r f ; do
    exempt "$f" && continue
    test_files | xargs grep -lw -- "$f" >/dev/null 2>&1 || printf '%s\n' "$f"
  done | report FUNCTIONS

rm -f "$used"
[ "$1" = '--strict' ] && [ "$found" -eq 1 ] && exit 1
exit 0
