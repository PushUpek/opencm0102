# Refresh: B9 through E9

Target: `cm0102.exe`, SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
This documents creation in the continuous prefix; later shared corrections
and the full live match remain outside the verified scope.

| Field | Original endpoint | Input and notable behavior |
| --- | --- | --- |
| B9 | 006ED3E4 | player33; age, positional multipliers, own/opponent tactic predicates, manager contribution, binary32 .65 then +7 |
| BD | 006ED426 | player35; unscaled modifier; common remains on x87 stack |
| C5 | 006ED529 | player37; modifier*.35 stored binary64, opponent multiplier binary64 1.0125, threshold18 exponent1.25 |
| C9 | 006ED56B | player38; modifier*.5 stored binary64 |
| CD | 006ED926 | player39; age, masks, reputation, positional distance, B9 local18, contextual local28, manager contribution, power2.200000047683716, optional threshold16 exponent1.2 |
| D1 | 006ED9A5 | player3A; signed age>39 multiplies .8, else age>37 multiplies .9, store binary32 before doubling; unscaled modifier |
| DD | 006ED9D8 | player3E; modifier*.67 stored binary64; common retained |
| E9 | 006EDA07 | player41; no modifier subtraction; consumes retained common |

Ordinary operations use explicit x87 precision 24/53/64. Unless stated otherwise,
clamping observes the extended value after FST, not its stored binary32 copy.
Power uses the existing bounded deterministic Q96 model, validated for final
binary32 values; internal transcendental 80-bit identity is not claimed.

B9 uses verified own-team `005B8960/006D5AF0` and opponent
`005B8DC0/006D5B20` predicates. The own predicate rejects first-half
`880 && 78` and second-half `880 && 70`; the asymmetry is intentional.
The original manager factor FSTP at `[ESP+24]` executes with two pushed
arguments and therefore overwrites frame local1C. The old local24 survives.
CD similarly stores its manager factor `binary32(.5) - manager0E*binary32(.02)`
at frame local28 via `[ESP+30]` while those arguments are pushed.

CD's mask fallback at 006ED655 deliberately reads **B9 local18**, not CD
local1C. If CD's first mask is exactly1, reputation below3750 or age below21
applies .925, while age21..22 with reputation>=3750 applies .975.
For position distance, masks map to 0/1/2/3/4/5 by first set bit1/4/8/10/20/40;
no recognized bit maps to3. Different masks involving bit4 multiply by .875
when the distance exceeds1, otherwise .95.

Negative CD bases execute the original CRT domain path in the oracle. Its
NaN is subsequently clamped to zero by the original unordered comparison.
The private mapped image relocates the CRT NaN/status constants and errno
data operands; no math/error branch is stubbed. An initial oracle attempt
faulted because those data addresses had not yet been relocated. The fixed
runner preserves all original instructions and uses masked exceptions,
nearest-even and CRT mode0.

The diagnostic trampoline records the five original prefix locals once,
before Handling overwrites them. It preserves registers, flags and x87 state,
then executes the replaced original instructions. Synthetic endpoint epilogues
only discard the retained common value when ending after BD, D1 or DD.
Those discards disappear when the next original field consumes the value.

Evidence is in `research/experiments/refresh-through-*-result.json` and
`forward-predicate-result.json`. Each full-prefix runner checks 98,304 cases,
all existing field outputs, source selection, five original locals, common
and high flag. D1/DD/E9 add ages37,38,39,40 to cover multiplier boundaries.
The finite fixture corpus and bounded numeric APIs do not establish behavior
for arbitrary aliases, club-parent chains, custom CRT handlers or live matches.
