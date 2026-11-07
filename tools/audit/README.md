# Regression runner

One command runs the selected checkers against their saved corpora and writes a
report — including failing runs.

```bash
make audit                 # core checks, corpus/input hashes, report
make audit-known-red       # the preserved case-63 corpus (expected red)
make audit-all             # core + slow + known-red
make check                 # odin check of all packages
make install-hooks         # git hooks -> tools/audit/hooks
```

Within one run, identical checker sources and build flags share a compiled
binary. Every corpus still executes separately. Reuse checks the hash of all
repository `src/**/*.odin` files and the checker sources, plus the binary
checksum; the report records `reused_from` and `source_fingerprint`. Checkers
using `#load` compile separately so embedded file changes are respected.

## Manifest

`tools/audit/checks.json` is the only source of expectations. A check has:

```json
{
  "id": "action_event",
  "checker": "tools/check_action_event",
  "corpus": "build/action-event-original.bin",
  "args": ["build/random-table.bin"],
  "expect": "cases=24576 .*mismatches=0",
  "report": "research/experiments/action-event-result.json",
  "profile": "core"
}
```

- `checker` is a source directory (rebuilt with Odin) or a binary when
  `"binary": true`.
- `args` are appended after the corpus path.
- `corpus` is optional for standalone checkers. Without it, only `args` are passed.
- `inputs` lists additional required input files; `--hash` records their hashes.
- `optimization` overrides the default `speed` build (the composed follow checker
  uses `none`, keeping the same checks with a much shorter build).
- `expect` is a Python regular expression searched in stdout. Exit code must be 0.
- `profile` is `core`, `slow` or `known-red`.
- `known_red: true` makes a failing run expected. It is still recorded, never
  skipped silently.
- A known-red run is accepted only when both `failure_exit` and `failure_expect`
  match. A crash, timeout or different error is a failure.
- The known-red corpus is a preserved 466 MB artefact in `build/evidence-g0/`
  (gitignored). On a fresh clone the check reports
  `skipped_known_red_artifact`, not a failure; see the case-63 report.
- The `slow` profile rebuilds `decision_execution_post_helpers` (>5 min); it is
  not part of `make audit`.

The 115 standalone Makefile checkers are explicit core entries, with their saved
case counts. `decision_follow_regression` rebuilds current sources and checks
the preserved case-63 corpus against full final memory and ordered RNG. The
`known-red` profile keeps the old binary as historical reproduction; it is not
the current-source verdict. The corpus remains local and is required for core.

## Rules

1. The runner never edits expectations. If a check fails, it stays failed in the
   report and the command exits 1.
2. A failing run is an artefact: report contains exit code, stdout, stderr,
   command, duration and (with `--hash`) the corpus hash.
3. `--no-build` reuses `build/audit-bin/<id>`; useful for a quick re-run.
4. The target EXE hash is checked before any test starts.
5. Do not add a `known_red` entry to hide a new regression. `known_red` is for a
   preserved, diagnosed failure with a link to its report (see
   `decision_follow_case63`).

## Adding a check

1. Put the source in `tools/check_<name>/` (include every generated fixture it
   needs, so it builds from a clean tree).
2. Verify it once by hand and save the expected output in `research/experiments/`.
3. Add the manifest entry, run `--only <id>`, then `make audit`.
4. Commit corpus? No: corpora stay in `build/` (gitignored). Commit the manifest,
   checker source, and the report. The report records the corpus SHA-256.

`make loop-oracle` regenerates the private original-code loop-prefix corpus,
checks identical repeat, full arena/RNG equality and clock/RNG mutations.
`make loop-prefix` checks the saved corpus; this regression is part of core.
