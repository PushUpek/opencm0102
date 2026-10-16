# Continuation beyond the player+29 decision

[Complete instruction/decompiler exports](corridor-choice-static.json).
Target SHA256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Completed helper: 006CC070

ECX is match, four stack arguments contribute signed low bytes x,y,target-x,
target-y; `RET 10` cleans those arguments. The function visits cells along a
major-axis integer raster, including both endpoints. It reorders endpoints
according to the major axis, starts its error accumulator at zero, tests the
error before each visit, and accumulates the result in a byte. Equal dx/dy
uses the x-major path. No floating-point line interpolation is substituted.

The cell is `match+215E+(y+12*x)*5A`. The counted side is 1 when match+8EAE
is zero, otherwise 0. Each visit calls the **actual** `006CD3D0` with side,
cell, a float distance, 0, **mode 2**, 6, 0. The distance is an axis difference
or a lookup in the previously verified distance table. In this mode the
callee ignores the distance and other numeric parameters: signed count at
cell+58+side controls an ordered scan of pointers at cell+2C*side. Each
candidate contributes one iff signed busy byte +2B <=1 and signed slot +19
>=0. Negative busy values qualify. Nonpositive signed count skips the scan;
duplicates count separately. Accumulation preserves all eight result bits,
including values >=128 interpreted as negative later by the caller.

Other modes of `006CD3D0` call `0070DFD0` and may change player+12 and the
match pointer +F5AE. They are outside this helper's closure and outside the
Odin API. This exclusion follows the literal mode-2 arguments at all four
call sites, rather than a stub or an assumed predicate outcome.

`src/sim/geometry/corridor.odin` accepts normalized ordered cell snapshots
with count and per-entry slot/busy. The domain is pitch endpoints x=0..8,
y=0..11 and cell counts <=11. Original horizontal traversal has a wider x
check (<=11); the port explicitly rejects non-pitch endpoints instead of
claiming support for neighboring memory. Only visited cell counts are used.
No heap allocation, writes or RNG calls occur in the applicable closure.

## Original comparison

Run `python3 tools/penalty_oracle/run_corridor.py`.
The PE oracle executes the entire original `006CC070` and original
`006CD3D0`, without replacing helper calls. Its two absolute distance-table
operands are fingerprinted and rebased. The shared loader also patches an
unused penalty fragment, which this closure never executes.

[Report](../experiments/corridor-result.json): **839,808 cases, zero
mismatches**, identical repeat. All 11,664 pitch endpoint pairs, both match
sides, 12 occupancy patterns and PC24/53/64. Patterns include duplicate
pointer identities, signed negative counts, negative/large slots, busy
-128/-1/0/1/2/127, empty cells and full cells. There are 972 byte results
>=128. Native checks verify whole-match preservation after each side/corpus,
unchanged private RNG globals and x87 CW/TOP per invocation. Five mutations
(result, count, slot, busy, target coordinate) are detected.
This is synthetic helper evidence; no live equality is claimed.

## Larger dependency: 006C6A30 remains open

The export contains the entire function: **2,093 instructions**, two returns
with `RET 20`, and 24 distinct direct call targets. ECX is match; stack carries
low-byte x/y, four byte-output pointers, a dword-score pointer and a signed
selector byte. At the dispatcher calls `00711296` / `00711309`, the outputs
are frame offsets +8C, +54, +94, +98, +28 and selector -1. EAX is stored at
frame+58 and represents the selected candidate pointer (or null), not a
numeric score. Keep these outputs distinct, including unchanged outputs when
no candidate beats the current score. Pointer aliasing is not assumed safe.

Before its early-return predicates, the function clears match+8EB2, follows
match+F582 -> player+69 -> record+1A and compares a referenced identity with
nine globals. It calls RNG(500) twice at `006C6AC1` / `006C6AE3`, then writes
`3*(signed player.word29-1000)-draw1+draw2` to the score output. Thus an early
null return still consumes RNG and writes state; it cannot be modeled as a
no-op. The early-return conditions call `0070DFA0`, `006CB780`, `006F4650`.

The main body scans 20 same-side players and uses original distance/tactical
lookups, `006F9F90`, further player predicates, numeric helpers and RNG. Nine
static RNG call sites occur in the function:
`006C6AC1`, `006C6AE3`, `006C7293`, `006C7474`, `006C74B8`, `006C770C`,
`006C7909`, `006C825D`, `006C82C2`. Dynamic call count depends on branches,
candidates and recursive RNG; it must be observed, not inferred from nine.

Direct targets (not a claim of a closed transitive graph):
`0090CFC0`, `0070DFA0`, `006CB780`, `006F4650`, `00717410`, `006F09B0`,
`006F9F90`, `00945640`, `0070DF40`, `007163C0`, `00897DC0`, `006E1CD0`,
`006F5B20`, `006BCE80`, `00945FF0`, `00713E90`, `006FA1E0`, `0070DEF0`,
`006CB9B0`, `0070DF20`, `006CBAD0`, `006BD5B0`, `00547840`, `00547810`.
Register inputs/secondary outputs of these calls still require instruction
analysis; the decompiler already shows undefined high bytes and extra EDX.
No oracle or port of the complete candidate choice is claimed yet.

## Next integrated boundary

After `007111F9`, optional `006CC070` writes local byte +27. Two positional
branches call `006C6A30` with the same output pointers and use signed BL plus
signed local+27, with constant 4 or 2, multiplied by local score +28 and
signed division by 5 to write +30. Both join at `0071133F`. Mode 4 arrives
from `00711339`, writing word 350 first; the join then adds 70 to player+29.
Those later stores remain outside the previous validated decision boundary.
The candidate-choice dependency must be closed before claiming an integrated
port through this join. The earlier pending live measurement is independent.
