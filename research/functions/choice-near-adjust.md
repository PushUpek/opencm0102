# Near/forward/busy corrections: 006C7FA1..006C8257

Ports: `geometry.choice_near_adjust`, `numeric.choice_near_*`.
For the side-dependent source-Y/target-Y relation, mutable distance strictly
below original double 3.1, target away from the attacking end and nonzero
source.106 or source.10B, convert `1500-distance*375` when the original candidate
is in its own end, otherwise `1000-distance*250`. Round each operation at PC.
Consume the converter's signed **AX**, multiply by backward-delta+1 and subtract
from quality. Candidate end uses its record position, not the selected target.

Otherwise, distance strictly below float 2 and original candidate in its half
subtracts 1500. Otherwise, only candidate tactic word !=1 continues: convert
`(signed source.10B+10)*distance*distance`, preserving multiplication order,
and add the low dword. At the attacking target end, compose real
`forward_neighbor` / `forward_roster_clear`: first success adds attribute*20,
second success attribute*50. Away from that end, query them only for a candidate
outside its half; first success adds source.10B*8+80, second attribute*20.
The complete existing helper ports consume raw cell counts, role state and
original record coordinates. If the selected target moves forward relative to
call-source Y, repeat the weighted-square conversion and addition.

Every surviving candidate then applies signed busy-byte >1 correction
`(signed source.10B+4)*busy*busy*(-50)`. Values 128..255 are negative signed
bytes and skip it. Apply x86 wrapping throughout. No RNG occurs here.

Native wrappers call both actual forward helpers at all four call sites and
record presence/results. A passive 006C8257 checkpoint records quality; four
actual numeric hooks retain raw f80 and complete EDX:EAX. Replay checks helper
presence/results, converter mask/raw/consumed values and quality from raw
inputs and preceding ports. Rejected earlier candidates have no payload.

[Current full report](../experiments/choice-near-result.json): 3,492 full calls /
8,664 surviving checkpoints, zero differences and identical repeats. All 162
mutation kinds / 270 attempts detected, including the ten near-group mutations.
Masks 0/12/2/4/1 reach 759/5,508/624/1,104/669 checkpoints. Helper query/result
masks 0:0 / 3:0 / 1:1 / 3:2 reach 2,811/2,871/2,955/27 checkpoints.
These are bounded synthetic inputs, not every valid graph or live match.
