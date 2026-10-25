# Match fixture v1 (CMM1)

A fixture is a captured match state in the validated full-caller layout:

```text
magic "CMM1" | version u32 | header_len u32 | frame_len u32 | arena_len u32
row_pc u32 | cached i32 | subject u32 | header[96] | frame[768] | arena[1 MiB]
```

- `header` carries precision, source coordinates, selector, initial outputs and
  the PRNG state (offset 28).
- `frame` is the 768-byte decision frame.
- `arena` is the 1 MiB fixture arena with base `0x20000000`.

The binary is **not** committed: it contains game-derived data. Only the
manifest in `tests/fixtures/` is versioned.

## Regenerate

```bash
python3 tools/match_fixture/extract.py \
  --corpus build/evidence-g0/decision-follow-seed0-pass-f178.bin \
  --case 20
```

Case 20 is a captured decision-case state: subject 0, score 2–1, captured clock
990, period 1, precision 24. It is **not** a pre-kickoff replay. The slice clock
starts at 0 independently; `Match_Init_Report.captured_clock` keeps the captured
value.

## Use

```bash
make state    # load, print init report, check digest repeatability
make slice    # one real decision/choice step + explicit boundary
```

`tests/fixtures/match-snapshot-v1.json` records the corpus hash, case, offsets,
fixture hash and the captured fields. Regenerating from a different case changes
the hash and therefore the trace header.
