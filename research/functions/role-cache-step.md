# Spatial preparation and role-cache decision

Target SHA256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
[Exported assembly/decompilation](role-cache-step-static.json).

The bounded dispatcher span is `00711046..007110BA` (117 bytes, 33 instructions),
stopping before `007110BB`. It extends the previous spatial preparation through
`CALL 006CE110` at `007110B6`. ESI is a roster player with a valid match pointer
at +19E. Its side +27 is 0/1; x/y are signed bytes +102/+103.
The first two calls retain their previous exact behavior. Afterward the original
saves weight at entry ESP+2F, zeros byte ESP+49 and dword ESP+4C, and requests the
opposite side's cached player. Distance bits remain at ESP+60. EAX is a pointer
or null. Scratch zeros are captured and checked, not guessed as missing data.

## 006CE110

ECX is match; one stack byte selects the return cache (1 selects second,
anything else first). It processes **both** caches +F59E/+F5A2, in that order.
Only these pointers and player signed bytes +19/+1A can be written. No calls,
RNG, simulation-clock or fixture-score reads occur.

For each cache, clear it if its pointed player's slot is negative; preserve any
nonnegative slot, including cross-side pointers and slots above 10. If empty,
scan its ordered twenty entries. Cache the first player with slot 0..10 and
exact tactical word 1. Also remember the last entry with alternate slot 0..10,
word 1 at that alternate slot, slot -2 and field +20 equal to -1. If still empty,
choose the first entry with slot >=0 (no upper bound). If a displaced entry was
remembered, take its alternate slot as role and replace that alternate slot
with the chosen player's current slot; otherwise use role zero. Cache the
chosen player and change its slot to role only when that role's word equals 1.
No active entry leaves the cache null. Mutations for side zero precede reads
for side one, including when caches point across sides.

Tactical words use the **function's match argument** and each player's side.
The earlier spatial-query getter instead returns zero for null player.match
or slots outside 0..10. The port preserves this distinction. “Role-cache” is a
structural description; no football-role name is inferred from word 1.

## Other inspected dependencies

`006CE310` initializes five output bytes and derives score-related outputs
from +F5BD/+F5F3, period +8ED4 and fixture +4792 fields (+30,+38,+4B,+4C).
Its only callee `004B0850` returns signed remainder 10 below 1000, otherwise 0
in AL. Upper result bits are not a contract. It remains outside this step.

`006CB700` counts active players beyond a y boundary according to side,
optionally excluding +F582; no calls or RNG. `006CB780` depends on `0070DFA0`,
`006FA1E0`, `006F4650` (then `006F9F90`), `00717410 → 006C38C0` and `006F09B0`.
It reads a pitch cell at +21B6+(y+x*12)*5A and player fields. Those earlier
parent guards are not needed to execute this bounded span; unresolved
`006F9F90` and the rest of the parent dispatcher remain explicitly outside.
No transitive no-RNG claim is made for that unresolved graph.

## Evidence and domain

[Original report](../experiments/role-cache-step-original-result.json): 12,288
cases across PC24/53/64, identical repeat, whole 64 KiB match unchanged outside
allowed caches/slots, tactics and three raw PRNG globals unchanged, x87 TOP and
control preserved. Five absolute operands are relocated in private PE memory;
all relevant relative calls execute original code. The shared loader also
patches an unused penalty fragment. Sixteen directed and 4,080 generated
scenarios per precision cover preservation, invalidation, first/last rules,
null optional matches, words 0/1/2/3/257 and signed slot boundaries.

[Port report](../experiments/role-cache-step-port-result.json): 1,044,480 scalar
comparisons, zero differences; 246 player-change observations (including repeats
across precision modes). All modeled non-writable fields are checked unchanged.
Six independent binary mutations are detected. The v2 trace compares 240 cases,
with mutations, missing data, order, earliest difference, repeat and v1 checks.

Inputs normalize null to index -1 and pointers to 0..39. Cache pointers outside
this captured roster, player sides outside 0/1, invalid subject match and
out-of-pitch geometry actually read are outside the validated API domain.
Rejections are not claimed as original outputs. The fixture generator's LCG
creates inputs; it is not the game's PRNG. This is a decision with persistent
roster effects, not a full action, event, score update or headless match.

```sh
python3 tools/penalty_oracle/run_role_cache_step.py
python3 tools/runtime_probe/check_spatial_step.py
python3 tools/runtime_probe/check_role_cache_step.py
```

## Bounded live replay

[Live report](../experiments/role-cache-live-01-result.json): Arsenal–Bolton,
22 August 2001, first half, clock 62..200. One hundred complete entry/exit
pairs produce 8,500 matching scalar comparisons and identical v2 traces.
Subject sides 0/1 occur 58/42 times, selecting index 20/0 respectively. Both
caches are already valid (indices 0,20) throughout: 200 preserved-cache
observations, no slot changes or cache rebuilds. Persistent-change branches
are supported by the separate synthetic corpus, not this live sample.

The native tracer reads the used input state and final slots/caches, checks
all other bytes in 64 KiB match memory unchanged, both scratch locals zero,
PRNG unchanged and x87 TOP/control preserved (200 samples, CW 027F, TOP 0).
Two fixed software breakpoint sites are independently checked restored after
detach. The controlled 16-pair child fixture verifies acquisition including
known cache/slot changes; it is not substituted for original game logic.
Odin repeats the live replay identically; this is not a repeated original
match sequence. Decision, slot-state and RNG mutations are detected.

The isolated game remains paused at minute 19, score 0:0, without a tracer.
Later actions between captured calls remain unported.

```sh
python3 tools/runtime_probe/run_role_cache_trace.py --self-test
python3 tools/runtime_probe/run_role_cache_trace.py --label NEW --calls 100
# Verify ordinary match phase, then create build/NEW.arm.
python3 tools/runtime_probe/check_role_cache_trace.py --label NEW --gui BEFORE.png AFTER.png
```
