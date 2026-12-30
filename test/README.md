# test

The VCLODs test suite. Tests are grouped in suites; each suite is one framework directory run with its own expected
logs, expected output files and known bugs. It exits non-zero when anything fails, so it can gate a deployment or a
release. `run_tests.sh` is the runner. Start it in a throwaway Docker stack, or directly on a Linux host.

## Run it with Docker

The stack lives in the [vclods-docker](https://github.com/joshurbain/vclods-docker) repo, which has this repo as its `vclods` submodule. From that repo's root (needs Docker with
Compose and the submodule, `git submodule update --init vclods`):

```bash
./docker_run_tests.sh                                        # everything
./docker_run_tests.sh suites/smoke/vclod_dir/smoke_log.sh    # one test (path relative to test/), prints its log
./docker_run_tests.sh --strict-coverage                      # fail when environment/coverage.sh lists anything
./docker_run_tests.sh --all-engines                          # also start real SQL Server and Oracle (suites/engines)
./docker_run_tests.sh --host-mode                            # run it the way a host would, to check the next section
```

It builds the image from the working tree, starts MariaDB and Postgres, and runs `run_tests.sh` inside.

## Results

Exit code 0 = passed, 1 = at least one `---FAILED` line, 2 = the stack could not start or a requirement is missing.
Logs, output files and captured mail of the last run are left in `test/work/<suite>/` (gitignored).

Reading the output (one `===== suite <name>` stage per suite, then the cases):

- `---FAILED …` a regression. Log mismatches are followed by a diff (`<` expected, `>` actual).
- `---KNOWN BUG …` a framework bug that is still there; see `KNOWN_BUGS.md`. Does not fail the run.
- `---FIXED? …` a known-bug test passed: promote it to the suite's main tests.
- `---UNTESTED EXTENSIONS / CONFIG VARS / FUNCTIONS …` what the framework declares that no test names (`environment/coverage.sh`).
- `---SKIPPED …` a case whose `# REQUIRES:` line this machine does not meet (outside the image). Does not fail the run.
- `---MISSING …` a requirement of the suite is missing (`environment/requirements.sh`); nothing runs, exit 2.

## Run it without Docker

On a **Linux** host (or CI runner) with the requirements below, run the suite in place:

```bash
export NT_MARIADB_HOST=… NT_MARIADB_USER=… NT_MARIADB_PASSWORD=…     # e.g. from your secrets manager, not a file
export NT_POSTGRES_HOST=… NT_POSTGRES_USER=… NT_POSTGRES_PASSWORD=…
export NT_SYSLOG_FILE=/var/log/syslog   # Debian/Ubuntu; the default is /var/log/messages
./test/run_tests.sh                     # options: --strict-coverage, one test (path relative to test/)
./test/environment/requirements.sh      # just the preflight: prints ---MISSING lines, exit 2 when anything is missing
```

`run_tests.sh` runs `environment/requirements.sh` first and exits 2 (nothing run) when something is missing:

- **OS**: Linux, with `/proc/meminfo` and a writable `/dev/shm`. macOS is not supported (the framework needs them).
- **Commands**: ksh93; GNU awk as `awk`, GNU find, sed, grep and coreutils (`sort -V`, `stdbuf`, `readlink -f`);
  procps `ps`; `curl`, `diff`, `envsubst` (gettext), `git`, `jq`, `mysql` (MariaDB client), `psql`, `sshpass`,
  `python3` (also as `/usr/bin/python3`). `mail`, `hostname`, `sqlcmd` and `sqlplus` are not needed (stubbed).
- **MariaDB** (10.5+): a `test` database the `NT_MARIADB_USER` can fully use, and `GRANT BINLOG ADMIN ON *.* TO '<user>'@'%';`
  for that user (log2sql and `.etl` switch binlog settings; versions before 10.5 need `SUPER` instead). The suite drops and recreates its log2sql tables in it, so use a
  throwaway database, never a real one.
- **PostgreSQL**: a `test` database owned by `NT_POSTGRES_USER`.
- **Syslog**: rsyslog (or similar) writing traditional-format lines to `NT_SYSLOG_FILE`, readable by you or through
  `sudo -n`, and a `/dev/log` socket. Every log line is checked there.
- **Loopback port** `NT_WEB_PORT` (default 9002) free for the test web server.
- Optional: `INSTALL.sh` run from this checkout (as root; it writes `/usr/local/bin/vclod`, `vsql`, …), or
  `cases/09_commands.case` is skipped.

Differences from the Docker run: cases marked `# REQUIRES: image` (the entrypoint, the image's clients and commands,
`/app`) are skipped and counted in `skipped=` on the summary line; `suites/engines` stays Docker-only; results go to
`test/work/` and `test/logs`/`test/files` are temporary links (all gitignored). Scripts that write outside the tree
use `/var/tmp/nt_*` and `/dev/shm`.

## Layout

| Path | What it is |
|---|---|
| `run_tests.sh` | The runner: sets up syslog, the web server and the log2sql tables, then runs every suite, the cases and the checks. |
| `suites/<suite>/vclod_dir/` | Pipeline tests of one area. One directory run executes all of them in parallel. |
| `suites/<suite>/expected_logs/<script name>.expected` | The `[TAG] message` lines a test must log, in any order. |
| `suites/<suite>/expected_files/` | Expected `.out` / `.tee` / `.g` output files of that suite (only where a suite writes any). |
| `suites/<suite>/known_bugs/{vclod_dir,expected_logs}/` | The same shapes, for behaviour that is wrong today (see `KNOWN_BUGS.md`). |
| `suites/<suite>/suite.conf` | Optional ksh settings for the suite (below). |
| `suites/<suite>/vclod_dir/from_upstream/` | The framework's original tests (the old `test/`), moved into the suite of their area with a `config` restoring the old global settings. |
| `suites/<suite>/known_failures` | Optional: log names whose mismatch is a listed bug (`---KNOWN BUG`); a pass prints `---FIXED?`. |
| `suites/<suite>/intermittent` | Optional: log names that fail only sometimes because of a listed bug (`---KNOWN BUG` on a mismatch, silent on a pass). |
| `suites/<suite>/timing_dependent` | Optional: log names whose line counts depend on timing; only the set of distinct lines is compared. Keep it short, with a reason per entry. |
| `cases/NN_name.case` | Tests that need their own `vclod` invocation (startup errors, locking, commands…). |
| `cases/known_bugs/*.case` | Cases for behaviour that is wrong today. |
| `cases/upstream_extras/` | Fixtures of `15_upstream_extras.case` (single file, stdin script, `O_` override, `sh_only` runs). |
| `environment/config` | Global config for the suites; connection settings come from `NT_*` environment variables. |
| `environment/stubs/bin/` | Stand-ins for commands the image lacks or must not really call (`mail`, `hostname`, `sqlcmd`, `sqlplus`). They record to `work/stubs/`. |
| `environment/requirements.sh` | Preflight: commands, OS, database settings and syslog the suite needs (`---MISSING`, exit 2). |
| `environment/syslog.sh` | In the image, starts `rsyslogd` writing `/var/log/messages`; defines `read_syslog` for the checks (`NT_SYSLOG_FILE`). |
| `environment/tmp_file_cleanup.sh` | Leak checks after the run: fifos, lock files, `mktemp` files. |
| `environment/setup_db.sh` | (Re)creates the log2sql tables before each suite. |
| `environment/coverage.sh`, `coverage_exempt` | Static coverage report and its exemption list. |
| `infra/test_webserver/server.py` | Loopback test web server (port 9002) for vcurl and Slack tests, with its JSON pages. |
| `KNOWN_BUGS.md` | Every framework, image and doc bug the suite has found. |

Suites: `alerts`, `connections`, `etl`, `ext_flow`, `ext_output`, `ext_text`, `grammar`, `helpers`,
`local_config` (directory config overrides, from the original suite), `logging`, `postgres`, `smoke`, `stub_engines`,
`vcurl`, and `engines` (only with `--all-engines`).

Before each run the runner points `test/logs` and `test/files` at `work/<stage>/`: the `from_upstream` configs use
`LOG_BASE_DIR=./logs/` because their expected logs print that path.

### suite.conf

Sourced by the runner before the suite runs; every setting is optional.

| Setting | Default | Meaning |
|---|---|---|
| `SUITE_CONFIG` | `environment/config` | Global config for the suite's runs (path relative to `test/`). |
| `SUITE_REQUIRES` | empty | `all-engines`: run only with `--all-engines`, with the real `sqlcmd`/`sqlplus` instead of the stubs, after the SQL Server and Oracle setup. Such suites do not count for coverage. |
| `SUITE_SERIAL` | empty | A directory in the suite run after `vclod_dir/`, alone (e.g. tests that read the process list). |
| `SUITE_SERIAL_CONFIG` | `SUITE_CONFIG` | Global config for the serial directory. |
| `SUITE_CHECK_OUTPUTS` | `1` | `0` skips the output-file, syslog and log2sql checks (logs are still compared). |

For each suite the runner: empties the log2sql tables, runs `vclod_dir/` (and `SUITE_SERIAL`), compares every log
with `expected_logs/`, then checks post hooks, output files against `expected_files/` (an empty directory when the
suite has none), syslog and the log2sql round trip; then runs `known_bugs/vclod_dir/` and compares those logs with
`known_bugs/expected_logs/`.

## Add a pipeline test

- Put it in the suite of its area (`suites/<suite>/vclod_dir/`); a new area gets a new suite directory.
- The filename is the program. Keep bodies to a few lines of sourced ksh, with text that says what should happen.
- Prefer a silent test: `name.diff.<chain>` compared against a fixture called `name` in the same directory.
  A test that passes silently has **no** expected file.
- A test that logs needs `suites/<suite>/expected_logs/<full script name>.expected`. Every log file must have one
  and vice versa.
- Script names must be unique across the whole tree. Fixtures must not end in a known extension.
- A test that needs its own settings goes in its own directory with a `config` file (configs are not inherited).
- Don't put extension settings in `environment/config`; `coverage.sh` only counts what tests and their configs name.
- Whitespace is ignored when logs are compared (`diff -w`), so a test cannot assert leading or repeated spaces.

## Add a known bug

Write the test asserting the *correct* behaviour in `suites/<suite>/known_bugs/vclod_dir/` (expected log in
`suites/<suite>/known_bugs/expected_logs/`), or as `cases/known_bugs/<name>.case`, and add an entry to
`KNOWN_BUGS.md`. When it prints `---FIXED?`, move it into the suite's main tests and delete the entry.

## Add a case

A case is ksh sourced by the runner in a subshell, with `$CASE_DIR` as scratch space. Helpers:
`case_config [lines…]` writes a minimal config to `$CASE_DIR/config`; `expect_rc <code> <cmd…>` and
`expect_fail <cmd…>` run a command and keep its output; `expect_grep <regex> [file]` and `expect_no_grep` check it;
`expect_file <file> <lines…>` compares a file. Run the framework as `env CONFIG_FILE="$CASE_DIR/config" "$VCLOD_DO" <path>`.
A case that checks the image itself or touches system files (`/etc`, `/app`) needs a `# REQUIRES: image` line;
one that needs the installed commands, `# REQUIRES: installed`.

## Real SQL Server and Oracle (`suites/engines`, `--all-engines`)

By default SQL Server and Oracle are covered with stub `sqlcmd`/`sqlplus` commands (`suites/stub_engines`).
`--all-engines` also starts the real servers and runs `suites/engines` with the image's real clients:

- SQL Server 2022 Developer edition (`MSSQL_TAG`), `ACCEPT_EULA=Y` for test use only. No arm64 image exists, so on
  Apple silicon it runs under Docker Desktop's amd64 emulation (Rosetta must be enabled). Startup takes a few minutes.
- Oracle Database 23ai Free (`ORACLE_TAG`, default `gvenzl/oracle-free:23-slim-faststart`), native on arm64 and amd64.
  The tests use both of the framework's Oracle branches: a dotless host with a TNS alias (`NT_ORACLE` in
  `$TNS_ADMIN/tnsnames.ora`, written by the runner) and a dotted host with a SID (`oracle.nt.test`, SID `FREE`).
- TLS: `docker_run_tests.sh` makes a CA and a SQL Server certificate for each run, the test container trusts the CA,
  and sqlcmd 18 verifies the server as it would in production. Nothing passes `-C` (trust any certificate);
  `suites/engines/vclod_dir/mssql/ms_tls.sh` checks that a connection by IP address is refused.
- Before the tests, the runner creates the SQL Server database `test` and login `vclods_test` (as `sa`, with
  the script named by `NT_MSSQL_SETUP_SQL`: `test_infra/mssql_setup.sql` in vclods-docker). All passwords are generated per run.
- An engine test that fails because of a listed bug goes in `suites/engines/known_failures`.
- The runner also writes `work/engines/mssql_probe.out` (the app login tried by hand with `-Q`, with stdin, and
  with the framework's flags) and keeps each engine script's stderr in `work/engines/err/`.
- `suites/engines/fixed_connections/` holds proposed rewrites of the `mssql`, `oracle` and `postgres` connections;
  the tests in `suites/engines/vclod_dir/fixed/` source them over the framework's own functions and assert the
  correct behaviour on the real servers.
- `suites/engines/serial/` checks that no client shows the database password in its command line while a query
  runs. It runs after the other engine tests with one job at a time (`serial_config`).
