# 0062BE00: owned registration and positive-code events

`records.register_event` ports registration through the original header
constructor, iterator, append and node constructor. `geometry.action_event_registered`
now composes it with the real event admission and subsequent numeric/RNG
operations of `006D0980`. The negative-code `action_event` entry retains its
previous API/domain; it still rejects admitted positive codes without an
owned registry. Neither API completes the parent `006CFE10`.

## Ownership and exact list behavior

The original manager+28 is an optional pointer to a packed 14-byte header:
count u16, head, tail, cursor (three x86 pointers). Nodes are packed 14 bytes:
payload pointer, size u16, next, previous. Each registration payload is six
bytes: raw i32 record ID, signed i8 code, signed i8 severity. Odin uses real
allocations and pointer-width-independent types, not an overlay of the x86
layout. `Event_Registry` reuses owned nodes and the verified destruction port
without changing the older generic `Owned_List.extra` representation.

If no header exists, original `00944CF1` allocates it and `0068D020` zeros its
fields. The scan always resets cursor=head, then `0068D1B0` returns the current
payload and advances cursor **before** comparison. Only the first matching
ID is used, including duplicate IDs; after a match the cursor points at the
following node. Reaching the end leaves cursor null.

For equal code bytes, add the two **signed** severities in a dword. Sums
greater than 100 become 100; otherwise store the low byte without a lower
clamp. For example, -128 + -1 stores 127. For different codes replace code
and severity only when incoming signed severity is strictly greater; a tie
preserves the existing entry. Both external argument bytes receive the final
stored code/severity after a match.

If no ID matches, allocate node then payload, copy exactly six bytes and
append. The empty-list branch installs head; otherwise it updates old tail's
next and new node's previous. Tail becomes the new node, count increments as
u16, and cursor remains null. New entries are not clamped to severity 100.
Appending does not rewrite the caller's argument bytes.

The accepted initial pointer graph is acyclic, owns distinct allocations,
has six-byte non-null payloads and consistent links/tail, and count is zero
iff head is null. Nonzero count is raw metadata; a deliberate 65535→0 wrap
is tested for a single append. A subsequent zero-count/nonempty invocation
is outside this entry invariant and is not claimed validated. Code/severity
arguments are separate external bytes, not aliases of owned storage.

All allocations must succeed for equivalence. The Odin API returns allocator
errors but does not promise transactional failure behavior. Original failure
recovery/new-handler behavior and CRT modes 2/3 are outside this result.
`delete_event_registry` is an ownership cleanup convenience: it invokes the
verified payload/node destruction, then frees the header and clears the
owner pointer. Clearing that owner is its API contract, not a newly inferred
original manager destructor.

## Positive-code event composition

The original admission RNG runs first, and early exits do not touch the list.
For admitted nonnegative code, the port reads raw record ID metadata supplied
for source+69, calls the owned registration, then uses its **updated severity**
for the remaining square/RNG/float writes. It does not run a second admission
or accept a precomputed merge result. A stored negative code returned from a
merge does not cause registration to be evaluated again.

The positive API requires a registry owner reference, non-null source+69/+6D
references and bounded finite +4D/+D5 before mutating the owned graph. This
is intentionally a narrower numeric domain than the negative API's ignored
field behavior. Raw record ID must correspond to the metadata behind +69;
this scalar is input data, not a captured helper answer. Source/other-player,
record/info and manager storage are separate from the owned list allocations;
cross-aliases into that storage are outside this composition. Other-player alias
handling, full source writes, inherited match flag and ordered PRNG continue
to follow the [existing event contract](action-event.md).

## Native allocation and validation

[Static evidence](event-registration-static.json) and the
[audit](../experiments/event-registration-audit.json) verify every byte with
an independent objdump decode for registration, construction, iteration,
append, CRT new/malloc and destruction/free. The conditional success/mode-0
closure ends at verified kernel32 HeapAlloc/HeapFree IAT slots. Registration
itself has no RNG calls. Heap mode and successful-allocation assumptions are
explicit branch conditions, not claims about modes 2/3 or the live game's mode.

Native oracles execute the actual original CRT new/malloc/free and original
list functions on fresh private Windows heaps. Heap API forwarders are common
to baseline and observed passes; they call real HeapAlloc/HeapFree, validate
ownership and detect double/unreleased allocations. Higher-level passive
new/iterator/registration/RNG observers are enabled only in observed passes.
They return original allocator pointers and actual helper/RNG results; no precomputed values are substituted.

The original requests 14-byte headers/nodes and six-byte payloads; this CRT
mode rounds every such allocation to 16 bytes. The Odin checker allocates
actual host structs/payloads and forwards their real frees. Comparisons use
allocation role/order, normalized identities and ownership, with separate
checks for native rounded size and host type size. Equal host/x86 allocation
sizes are not claimed. All header/link/payload bytes, cursor, argument bytes,
manager guards, allocator calls/free order and complete event arena/PRNG are
compared. Native checks include ESP/nonvolatile registers, CW/TOP and SEH.

Results:

- Registration: **16384 cases / 13312 new allocations / 157696 real frees /
  0 differences**. There are 10240 merges, 6144 appends, 1792 duplicate-ID
  first matches, 968 signed-sum underflows, 1460 upper caps, 18 different-code
  ties and 256 count wraps. Fresh, existing empty and nonempty headers occur.
- Full positive-code event: **12288 cases / 9216 registrations / 9984 new
  allocations / 109056 real frees / 22680 RNG / 0 differences**, PC24/53/64.
  Native calls original `006D0980→0062BE00` through actual return paths.
- Repeated native corpora are byte-identical. **46** controlled corruptions
  of structure, cursor, arguments, allocation site/order/size, frees, event
  writes and RNG are detected. The previous negative-code corpus remains
  byte-identical with 24576 cases / 46399 RNG / 0 differences.

Run `PYTHONPYCACHEPREFIX=build/pycache python3 tools/penalty_oracle/run_event_registration.py`.
[Results and fingerprints](../experiments/event-registration-result.json).
Duplicate and mutation corpora are deleted after success; originals remain.
These are constructed standalone/child-caller tests, not a full parent action
or live capture. Remaining work includes the parent `006CFE10`, the other
large action helpers, remaining cold record paths, final action/epilogue
integration and live verification.
