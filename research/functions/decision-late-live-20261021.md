# Late dispatcher live — 2026-10-21

Boundary: 007110BB through exclusive 00711A87, with early exit 007139CB.
Target SHA256: 0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86.

Controlled tracer self-test: 6 entries, 400 ordered RNG events, 2 early exits,
2 +4000 corrections, 4 fixture and 4 context calls. Both stack contracts and
27 mutation classes checked; repeated replay remains identical after numeric fixes.
[Self-test acquisition](../experiments/decision-late-tracer-self-test.json),
[replay](../experiments/decision-late-tracer-self-result.json).

Live: Anorthosis Famagusta–Zimbru, 9 August 2001 UEFA Cup qualifying first leg.
Selected original entries with signed clock >=880 and entry frame+68=0;
this filter does not force subsequent guards. No match-state substitution.
32 entries, 977 ordered RNG events, zero differences, two identical replays.
New RNG sites: 00711921 25 times, 007119B5 9 times, 007119BE 9 times.
Fixture/context helpers each executed 4 times. Earlier paths include 17 shots,
9 appended records and 8 source+39 changes. All 87 instrumented instruction
bytes were read back after clean detach and matched their baseline.
[Acquisition](../experiments/decision-late-live-20261021-a-capture-result.json),
[replay](../experiments/decision-late-live-20261021-a-result.json).

The first replay exposed bounded numeric domains in previous choice helpers.
F1 0x3E00D1B6 required an exact finer dyadic grid; original x87 oracle now
covers zero and finite absolute 2^-16..5000: 12,288 cases, 24,576 comparisons,
zero differences and four mutations detected. The position helper now accepts
0.5..5000 on its existing exact grid, including the observed +99 about 0.9258.
3492 recorded full-caller entries, 58,347 RNG and 86,943 numeric events pass
regression after updating the manager raw-value decoder to 2^-80 units.
[Numeric oracle](../experiments/choice-manager-numeric-result.json).

Limits: all live exits were normal. No live +4000 correction or early exit;
both remain covered only by controlled original execution. No new active
distance correction, full-match equivalence, action execution at 0070EC80,
or instruction-by-instruction write trace is claimed. Acquisition source
fingerprints describe the collector; the numeric fix followed acquisition
and was applied when replaying the unchanged recorded inputs.
