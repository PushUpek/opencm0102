# 006CFE10: flagged first-player event selector

`geometry.action_single_selection` independently ports `006D011B` through
selection of the outgoing `006D0980` arguments. Its caller must already have
established a nonnull first player, nonzero low flag byte and first.field+4D
>=4000. Factor, class and severity are input locals, not recomputed risk.

The original first draws `bounded(50000)` at `006D0120`, even for zero or
negative factors. It loads the stored f32 factor and multiplies it by the
**f32 constant 10** at `00968A78`, rounding at x87 PC24/53/64. `__ftol`
truncates to signed64; the comparison consumes the **signed low32**, including
wrap for values outside i32. `draw >= threshold` selects no event.

When admitted, signed class bytes 1..5 directly select the corresponding code,
without a second draw. Every other byte uses `bounded(11)` at `006D0155`:

| Draw | Code |
| --- | --- |
| 0, 1, 2 | 1 |
| 3, 4, 5 | 3 |
| 6, 7 | 4 |
| 8, 9 | 2 |
| 10 | 5 |

Severity is forwarded as its original signed byte. The original instruction
loads four stack bytes, including irrelevant upper bytes; the oracle checks
that complete argument, while the port exposes only the byte used by the
callee. Source is the first player; other is null. No registration, allocation,
player update or helper-admission decision is made by this port.

The threshold accepts finite signed zero or normal f32 magnitude <=2^58,
round-nearest with PC24/53/64. This keeps the signed64 conversion defined while
covering values whose low32 wraps. NaN, infinity, subnormal, larger magnitude,
invalid precision and invalid RNG state are rejected. Negative factors are
retained, not clamped. A rejected selector returns no event arguments.

## Evidence and limits

Run `PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_action_single_selection.py`.
The runner checks the original executable hash, 93 original instructions,
283 absolute relocations, the constant and both original dispatch tables.
A private x86 frame supplies factor/class/severity, and executes the original
instructions and real RNG/`__ftol`. Each of the five outgoing event calls is
replaced by a recording boundary; **the event helper is not executed**.
Original selector return epilogues unwind the private frame only.

Each fixture runs with a passive threshold/RNG observer and a baseline without
those observers. Outgoing arguments and final RNG agree, ESP/nonvolatile
registers/CW/TOP are checked and the 204000-byte RNG table remains unchanged.
Two complete acquisitions must be byte-identical. Independent Odin replay
compares the threshold, selection, arguments and every ordered RNG record.
Mutation tests cover outputs, all trace fields and swapped draw order.

49152 cases cover all 256 class bytes, all 256 severity bytes, 64 factor
patterns and three precisions. They produce 16798 selected events, 342 direct
class selections and 65608 RNG calls, with zero differences. 2048 factor/class/severity triplets have PC-sensitive
thresholds; all 11 random choices and all five outgoing codes occur. All 36
mutations are detected. The preceding low-field replay regression still has
24576 cases / 163518 RNG calls / zero differences. Full measured
coverage and hashes are in the [result](../experiments/action-single-selection-result.json).

This is an isolated selector milestone. Continuous risk -> selector -> actual
positive registration, the flag-zero two-player loop, full parent/caller
return and live validation remain open. It does not extend the independently
validated continuous boundary of [action_low_event](action-low-event.md).
