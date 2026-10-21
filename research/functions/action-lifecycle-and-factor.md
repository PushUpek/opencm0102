# Point 10: owned-list destruction and player factor — 2026-10-21

These are two independently checked dependencies. They do **not** complete
`0070EC80`, the dispatcher epilogue, or point 10.

## Actual destruction of owned allocations

`00713CC5` calls `0068D040` on the local list. Its packed header is
`u16 count; u32 head; u32 tail; u32 extra` (14 bytes). A packed node contains
`u32 payload; u16 size; u32 next; u32 previous` (14 bytes).

The destructor saves `head.next`, calls `0068D010` to release the payload,
then releases the node through `00944C94`. Only afterwards does it store
the saved next pointer into the header. It repeats until head is null.
**Count, tail and extra are not reset.** Tail can point at released storage;
it must not be dereferenced. Empty lists do not inspect count, tail or extra.
Size and previous are not used by destruction.

The audited conditional dependency chain is
`0068D040 → 0068D010 → 00944C94 → 009452CA → kernel32!HeapFree`,
with CRT mode `00DE4404=0`, private heap `00DE4400` and verified IAT
`0096715C`. Modes 2/3 enter additional CRT helpers and are outside this
oracle. The mode used by the running game has not been established here.

`records.destroy_owned_list` uses real allocator releases, saving next before
freeing either allocation. The pointer-width-independent types are a logical
port, not a binary overlay for the packed x86 layout. The valid domain is an
acyclic list owning distinct node/payload allocations from one allocator;
payload may be null, and frees must succeed. Allocator errors are returned;
their handling is not claimed equivalent to the CRT's failure behavior.

The isolated native oracle maps the original PE and executes the complete
destructor and CRT free on fresh private Windows heaps. Baseline calls use
the real HeapFree directly; observed calls log pointer identities and forward
to the same API. It checks header/guard bytes, ESP/nonvolatile registers,
x87 CW/TOP, HeapValidate, HeapWalk for still-busy registered allocations,
release counts/order and HeapDestroy. Wine's internal/LFH heap bookkeeping
blocks are permitted; this is not a claim that HeapWalk exposes no busy
internal blocks. Null payload calls reach the CRT thunk but do not call
HeapFree. Native addresses are normalized to allocation tokens.

The Odin checker allocates actual nodes/payloads, forwards releases to its
backing allocator, rejects duplicate/unregistered releases and compares the
release journal. It also verifies that all registered allocations were freed,
the preserved header fields, and a second destruction as a no-op.

Result: **4096 cases**, lengths 0..32, 125 empty lists, 130956 logical free
calls, 13096 null payloads, **117860 actual releases / 0 differences**.
Repeated native corpora are byte-identical; six controlled corruptions of
counts, order, padding and inputs are detected.

Run: `PYTHONPYCACHEPREFIX=build/pycache python3 tools/penalty_oracle/run_owned_list.py`.
[Byte/closure audit](../experiments/owned-list-audit.json),
[result and source hashes](../experiments/owned-list-result.json).

## Numeric dependency 007165B0

This complete helper reads raw f32 `player+1A2`, signed byte `player+FF`,
and compares its non-null pointer argument with `player+1A6`. The argument
is never dereferenced. Every arithmetic instruction rounds at the selected
x87 precision; constants retain their original binary64 encoding:

- Equal non-null pointer: `trunc(((f32 * binary64(0.01)) + 0.75) * (i8 + 5) * 2.5)`.
- Otherwise: `trunc(((((f32 * binary64(0.01)) + 0.75) * i8) + 5.0) * 0.5)`.

`numeric.action_player_factor` uses independent bounded binary arithmetic,
not host float evaluation of these expressions. Its domain is f32 zero
(both signs) or finite magnitude 2^-32..32768, signed byte -128..127, and
PC24/53/64. Invalid numeric inputs/precision are rejected. The contract is
the integer EAX result; the caller's later byte narrowing and RNG are
separate operations, not part of this helper's result.

All 27 instructions, both RET4 exits, both calls to original `00945640`
and five binary64 constants are byte-verified. The native oracle runs the
complete helper including actual ftol, checks unchanged player bytes and
preserved CW/TOP. It does not claim arbitrary scratch-register/flag values,
the entire x87 status word, or dynamic nonvolatile-register validation for
this numeric helper. There are no RNG calls or player writes in its CFG.

Result: **73728 cases / 0 differences**: all 256 signed-byte encodings,
three pointer relationships, three x87 precisions, 32 f32 patterns including
signed zero, both signs, domain endpoints and adjacent bit patterns.
1911 distinct integer results; identical repeated native corpus; eight
controlled corruptions detected. Non-finite/subnormal input rejection is
checked separately in Odin.

Run: `PYTHONPYCACHEPREFIX=build/pycache python3 tools/penalty_oracle/run_action_player_factor.py`.
[Static evidence](action-player-factor-static.json),
[byte/CFG audit](../experiments/action-player-factor-audit.json),
[result and source hashes](../experiments/action-player-factor-result.json).

## Remaining execution work

`0070EC80` still requires full contracts and original oracles for
`006C87E0`, `006CFE10`, `006CEB90` and their transitive dependencies.
Existing position predicates, the side getter, tactical lookup and
`007163C0 → 005B5270` have prior ports; reuse their established domains and
check adapters rather than replacing them with opaque precomputed answers.

In particular, `0062ED70` calls mutating `0062C680` before selecting its
48-byte row. Treating that call as a read-only lookup would omit state
changes. The action must preserve aliases of source/other players and the
exact ordered RNG/event writes. Its actual RET4 must return before the
dispatcher writes `source+198=0x10` and destroys the list. Current prefix
stop hooks do not provide evidence of those later operations.

Next integration needs the real allocation/ownership boundary for the local
list and its payloads. This standalone destructor must not simply be called
on current value-array pressure-list fixtures. Full action → dispatcher
epilogue → next decision input, followed by live verification, remains open.
