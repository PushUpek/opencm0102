# 006D0980: event writes, aliases and RNG

`geometry.action_event` ports the complete execution of `006D0980` and
`007160E0` for a **reached negative code byte**. `006CFE10` uses code -1
in its early low-field+4D branch. Its many positive-code calls still require
`0062BE00`, including owned-list allocation/search/merging; that path is rejected
by the standalone entry. The [registered extension](event-registration.md)
now covers it with actual owned allocations. This does not complete `006CFE10`.

## Entry contract and order

The function takes match in ECX and four stack arguments: code, severity,
player and other player. Code/severity consume their low **signed** bytes;
upper bytes are ignored on this path. It returns through original RET 0x10.

1. Read signed match word +F639. If greater than 3, draw RNG with that bound.
   Only a nonzero result triggers the second draw with bound 500. A nonzero
   second result returns immediately.
2. If the counter is greater than 6, return. Thus even an ultimately rejected
   call can consume one or two RNG entries before this check. Arguments,
   pointers and numeric fields are not yet inspected.
3. A nonnegative code invokes `0062BE00` in the original; it is outside this
   port's accepted reached domain. Negative code skips registration.
4. Store the other-player token at source+55. For a non-null other player,
   decrement its signed word +31 by 10 with 16-bit wrapping. If other is
   source, this mutates the source's own word and both views agree.

The accepted identity shapes are null, source itself, or a separate object
not overlapping match/source/info storage. Source token must be nonzero on
the reached path. Inputs are raw source bytes (446), raw info+2D, counter,
match flag, other word and copied PRNG state; captured RNG results and helper
answers are **not** inputs. Tokens must reflect the actual identity graph.

## Arithmetic and flags

For signed severity <=50, including negative values, the original:

- truncates `severity² * binary64(0.5)` and draws at `006D0A41`;
- stores that integer as f32, subtracts it from field+4D, and stores f32;
- truncates the first reduction times **binary32** 0.5 and draws at
  `006D0A6C`, storing the result as f32 at +59;
- multiplies field+D5 by the same binary32 0.5 and stores f32.

For severity >=51 it sets source byte+1C=1, subtracts the integer square from
field+4D and stores f32, preserving +59/+D5. The initial local reduction is
zero on this branch.

If stored +4D is below 5000, set match+8EB5 and source+1C/+1D to 1. Otherwise
read signed info+2D through the non-null source+6D reference and compare +4D
with `25*info2D + 7100`. Below that threshold the actual `007160E0` writes
source+2B=5 and flags match/+1D. At or above it, the setter writes 3, and
flagging occurs only if reduction >=500 and source+1C is nonzero.

Finally clamp +4D to [1,10000]. Increment signed word match+F639 if match+8EB5
is nonzero, including an inherited nonzero flag. A pre-existing flag is not
cleared merely because the new event did not set it.

The port models each active-PC arithmetic instruction and subsequent f32
store using independent integer dyadics on a 2^-48 grid. Host floating-point
conversion only encodes an already rounded 24-bit significand. Reached +4D
and, on the small-severity path, +D5 accept signed zero or finite absolute
magnitude 2^-16..32768. Negative zero survives the positive D5 scaling.
NaN/Inf/subnormals in reached numeric fields are rejected; ignored fields
remain unconstrained and are preserved bit-for-bit. An absent source+6D
reference is rejected only if the original would read its info+2D.

## Oracle and evidence

[Static export](action-event-static.json) contains all 141 event instructions
and all 3 setter instructions. The [audit](../experiments/action-event-audit.json)
compares every byte and an independent objdump decode, verifies the constant
widths/bits and 11 relocations, and closes the CFG after pruning the explicit
negative-code registration edge. It checks stack deltas +20 after RET16 and
+8 for the setter's RET4. The maximum RNG bound is 32767; at most four calls
occur, with no recursive large-bound RNG path.

The native oracle maps a private PE and executes the original complete
function, real ftol, RNG and setter, without running the game entrypoint or
accessing the running game. A fixed private arena supplies match/player/info
objects. Baseline and passive observer passes compare all 65536 arena bytes
and final PRNG state. Observers log each actual RNG site's bound/result and
before/after state, admission and setter counts; they forward to the original
functions and do not supply answers. Positive-code registration is trapped
as an out-of-domain failure. Native checks cover the allowed write footprint,
ESP/nonvolatile-register preservation and x87 CW/TOP; arbitrary volatile
registers/flags and the full x87 status word are not part of the contract.

The independent port is called once per input and compared against all 446
output player bytes, other word, match flag/counter, final PRNG, admission,
setter count and each ordered RNG record. Test inputs deliberately include
guard-first-zero and guard-second-zero states, raw signed-byte severity,
wrapped signed words, pointer aliases, inherited flag 255, table-index wrap,
zero bounds, and ignored NaN/code arguments on early exits.

Result: **24576 cases / 14787 entries / 46399 RNG events / 0 differences**,
all 256 signed severity encodings under PC24/53/64. There are 9789 early
returns, 4915 source aliases, 4860 distinct other objects, 5012 null others,
3072 other-word wraps, 776 inherited-flag increments, 7006 PRNG index wraps,
633 zero bounds, 3853 zero second guards and both setter values (2966 ×3,
1482 ×5). Every draw-count class 0..4 occurs. Repeated native corpora are
byte-identical; **31** controlled corruptions, including an RNG-order swap,
are detected. This is a constructed matrix, not exhaustive state coverage.

Run `PYTHONPYCACHEPREFIX=build/pycache python3 tools/penalty_oracle/run_action_event.py`.
[Result and source hashes](../experiments/action-event-result.json).
Only the original corpus is retained after successful duplicate/mutation
checks. Positive-code registration has its own linked contract and oracle.
Parent action integration and live remain open; point 10 is not complete.
