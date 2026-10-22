# 006CFE10: continuous flagged first-player event and registration

`geometry.action_single_event` composes the independently ported
[both-player risk](action-pair-risk.md), [flagged selector](action-single-selection.md)
and [registered event helper](action-event.md). It executes the whole scoped
path from `006CFE10` through an original parent RET20, including the no-event
return. The first player is present, its finite field+4D is >=4000 and the
caller's low flag byte is nonzero. The second player still participates in
risk, but the event's **other argument is null**.

This closes the normal flagged branch. The flag-zero two-player selection
loop, excluded cold refresh paths, other large caller helpers and full caller
return remain open; it does not close point 10 or establish live equivalence.

## Order and ownership

The input reuses `Action_Low_Event_Input`, including the pair graph, complete
player bytes, identity tokens and match counter/flag. A separate `flag:u8`
is the low byte of the original fifth argument, not the match flag+8EB5.
An address of the registry owner and an allocator supply actual owned storage.
A null registry is valid; a null address of its owner is rejected.

Risk executes for both players first. The selector starts from that final RNG
state and uses its first factor/class/severity. If the selector rejects, the
parent returns without touching the registry or calling the event helper.
If selected, `action_event_registered` starts from the selector's final RNG;
its admission guards can still reject. An admitted positive event registers
the first player's metadata ID before any numeric effects. Existing entries
can change the effective code/severity. The event effects and their RNG then
consume the **merged severity**, not the original selector severity.

The output contains the pair result, selection result and final event/player
state. `base.full_return` is true throughout this domain; `base.event_called`,
`base.event.entered` and `base.event.registration_called` describe separate
stages. No-event output preserves both players, counter, flag and owned list.
Same_Player mirrors source writes into both output views. Distinct and
Shared_Metadata leave the second player's bytes unchanged. Risk row/date
scratch updates precede all these outcomes and remain in the risk result.

Registry allocation uses the actual Odin allocator. Successful registrations
append real nodes/payloads or mutate the first matching owned payload;
iteration advances the original cursor. Cleanup in the checker releases every
payload, node and header, verifying the actual release order against x86.
This cleanup is fixture teardown, **not an extra operation of 006CFE10**.

Inherited restrictions apply: valid acyclic owned graph, successful allocations,
no partial raw pointer overlaps, caller code/severity bytes external to owned
payloads, finite reached event fields and the documented pair refresh domain.
Native allocation evidence covers original CRT mode zero, real HeapAlloc and
HeapFree on a private heap. Allocation failures are not transactional.

## Continuous original evidence

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_single_event.py`.
The fixture extends the existing checked pair/low fixture using asserted text
replacements. It never changes the original executable or executes its game
entrypoint. Original lookup, recovery, class, hint, RNG, selector, __ftol,
registration, allocation, setter and event instructions all execute. No helper
answer is substituted. The fixture forces only caller inputs: first field
>=4000 and a nonzero low flag byte (including ignored high argument bits).

Passive first/pair risk seams remain in both runs. The baseline has no RNG,
selection-threshold, event/admission, registration, allocation or setter
observers. The observed run logs those actual calls and then forwards to
original code. Both runs compare normalized full arenas and owned lists,
allocation counts, locals, row/date scratch, seams and final RNG. ESP,
nonvolatile registers, CW, TOP and SEH are preserved. Six original RET20
sites cover five selected codes and the no-event path. A fresh acquisition
must reproduce the complete corpus byte for byte.

Independent Odin replay checks the entire pipeline without feeding observed
risk factors, selector results, helper answers, merged severity or allocation
results into the port. It reconstructs input lists from raw fixtures and
compares final identity/link/payload snapshots, allocations and frees.
The outgoing severity word includes ignored stack bytes; the comparison uses
the signed low byte consumed by the helper.

24576 cases / 156996 ordered RNG / zero differences, PC24/53/64:

- 24576 actual parent returns: 24414 without an event, 162 selected calls;
  120 admitted registrations and 42 helper rejections.
- All five selected/registered codes; 159 random selections, three direct
  selections; 6144 cases per pair identity shape, including 36 admitted
  Same_Player cases.
- 24 appends and 96 merges: three created owners, 15 empty-list appends,
  first/last matches and 21 first matches among duplicate IDs.
- Three same-code merges, 63 different-code replacements and 30 retained
  old codes. Three merged severities are negative. Thirty merges change
  severity; 27 independently distinguish effects/RNG from using the incoming
  severity unchanged.
- 51 real new allocations, 219459 real frees during teardown and 33 actual
  setter calls. No leak, double free or observer-induced result difference.

All 69 targeted corpus mutations are detected, including both selector draw
records, event trace fields, registry links/payloads, allocation/free journals
and swapped selector draw order. Previous selector and low-field corpus
regressions still report zero differences.

The [machine result](../experiments/action-single-event-result.json) records
source/corpus hashes, mutation checks and site counts; the
[static audit](../experiments/action-single-event-audit.json) verifies 319
instructions with a second decoder, 307 reachable instructions, all six
stack/x87 return balances and 402 absolute relocations plus registration
closure dependencies. [Binary format](../structures/action-single-event-oracle-v1.md).
