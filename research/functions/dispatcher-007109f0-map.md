# Dispatcher `007109F0` — instruction-level map

Status: **analysis only. `007109F0` is not ported as a dispatcher.** Several
interior spans are ported (table in §4.2), but the entry, the `match+8EB2`
switch, cases 2–8 and everything after `00711A87` have no Odin implementation.
Nothing in this document changes `src/`, `tests/` or other reports.

Evidence base (2026-10-25):

- `/tmp/dec_007109F0.json` — Ghidra decompilation, `decompiled_code` is
  byte-identical (70 913 bytes, sha256 `34f30fb682971eab…`) to a fresh
  `http://127.0.0.1:8089/analyze_function_complete?function=007109F0`.
- Live disassembly `http://127.0.0.1:8089/disassemble_function?address=007109f0`:
  3 824 instructions, `007109F0..00713D55`, 211 `CALL` instructions,
  46 distinct direct targets, 59 direct `CALL 0x0090CFC0`.
- `research/functions/random-match-callers.json` also lists exactly 59
  `0090CFC0` call sites for `007109F0`; the address set matches the
  instruction scan.
- Repo contracts and ports cited inline (all under `src/sim/`).
- Calling context: `FUN_007103E0` calls it at `00710654` with `PUSH 0x0`;
  `FUN_006BE710` calls it at `006BED20` with `PUSH 0x4`. `006B98C0`
  (`/tmp/loop_dec.c`) is only the outer match loop and is **not** analysed here.

Notation used below:

| symbol | meaning (as recovered from the decompilation/instructions) |
| --- | --- |
| `P[n]` | signed byte at `this+n` (the subject player) |
| `W[n]` | signed word at `this+n` |
| `F[n]` | signed byte at the local dispatch frame `[ESP+0x…]` |
| `D` | `fVar23`, `f32` frame `+0x18`: goal distance (table at `0xA15E44` or `006F09B0`) |
| `M` | `local_258` frame `+0x60`: `006C3950` minimum distance |
| `Q` | `local_288` frame `+0x30`: running choice/score accumulator |
| `S1`,`S2`,`S3` | `local_2a8`, `local_2a4`, `local_274`: score accumulators (`+0x10`,`+0x14`, third) |
| `C` | `local_260` frame `+0x58`: `00700BD0` short result (0 = none) |
| `R` | record `*(this+0x69)` |
| `trunc` | original `00945640` `__ftol` (signed 64-bit; callers consume EAX) |

Byte/word semantics are operations, not claimed football meaning. Names such
as "lane" or "score" are descriptive labels for observed usage only.

---

## 1. The switch on `match+0x8EB2`

Dispatch site (one compare chain, one jump table):

```
00710A93  EAX = [this+0x19E]                  ; match
00710AA0  ECX = (signed byte)[EAX+0x8EB2]     ; state
00710AA7  ECX -= 2
00710AAA  CMP ECX, 6
00710AAD  JA  00710ABD                        ; default: state 0,1,9..255
00710AAF  JMP dword ptr [ECX*4 + 0x713D5C]    ; 7-entry table
```

Jump table `0x713D5C` (verified by memory read, little-endian dwords):
`00710B86, 00710AE5, 00710C59, 00710D16, 00710E14, 00710D64, 00710AB6`.
Index is `state-2`:

| state | entry | region size | first actions of the case |
| --- | --- | --- | --- |
| 2 | `00710B86` | 66 instr, `00710B86..00710C58` | 1. `match[0x8EB2] = 0`.<br>2. read `match[0x8EA7]/[0x8EA8]` into frame.<br>3. `cm_choice_caller(match, +8EA7, +8EA8, …, '6')`.<br>4. if it returns 0: lane `= match[0x8EA8] - 1` (side 1) or `+ 1` (other), clamped 0..11; `RNG(4)` at `00710C14`/`00710C22` chooses `cell = draw` or `8 - draw` per `match[0x8EA7]`.<br>5. `this[0x198] = 0x36`; `FUN_006FA250(this, '6', …)`. |
| 3 | `00710AE5` | 51 instr, `00710AE5..00710B85` | 1. `match[0x8EB2] = 0`.<br>2. read `+8EA7/+8EA8`.<br>3. `cm_choice_caller(…, '4')`.<br>4. if null: `RNG(3)` at `00710B38`, `cell = 5 - draw`; lane `= 0` if side 1 else `11`.<br>5. `this[0x198] = 0x34`; `FUN_006FA250(this, '4', …)`. |
| 4 | `00710C59` | 59 instr, `00710C59..00710D15` | 1. `match[0x8EB2] = 0`.<br>2. `cm_choice_caller(…, 'Z')`.<br>3. if null **or** `Q < 2000`: `RNG(7)` at `00710CB4`, `cell = 7 - draw`.<br>4. then `RNG(3)` at `00710CCD` (side 0 → lane `draw+6`) or `00710CDD` (side ≠ 0 → lane `5-draw`).<br>5. `this[0x198] = 0x5A`; `FUN_006FA250(this, 'Z', …)`. |
| 5 | `00710D16` | 28 instr, `00710D16..00710D63` | 1. `match[0x8EB2] = 0`.<br>2. `frame+0x37 = 0x33`; `00700BD0(this, &frame+0x37, &frame+0x64)`.<br>3. `RNG(100)` at `00710D38`.<br>4. push 6 commit args; draw 0 → code 5, draw ≠ 0 → code 1.<br>5. `JMP 00713CBE` (commit `00702050`, see §4.4). **No `FUN_006FA250`, no `+0x198` write.** |
| 6 | `00710E14` | 111 instr, `00710E14..00710F8A` | 1. `match[0x8EB2] = 0`.<br>2. if `1 < P[0x102] < 7` and `D < 3.1`: `RNG(trunc(f32[P+0xA1]+20))` at `00710E5E`; compare `D` with `(draw + P[0x109])/3`.<br>3. if smaller: `match[0x8EB1] = 6`, `frame+0x37 = 0x35`, `00700BD0`, `RNG(100)` at `00710EB6`; then code 6 (draw 0) or code 1, `JMP 00713CBE`.<br>4. otherwise `cm_choice_caller(…, '7')`; null or `Q < 2000` → `cell = 4`, lane `= match[0x8EAF]-2` (side 0) or `match[0x8EB0]+2`.<br>5. `this[0x198] = 0x37`; `FUN_006FA250(this, '7', …)`. |
| 7 | `00710D64` | 51 instr, `00710D64..00710E13` | 1. `match[0x8EB2] = 0`.<br>2. `cm_choice_caller(…, '7')`.<br>3. if null or `Q < 2000`: `cell = 4`, lane as in case 6.<br>4. `this[0x198] = 0x37`.<br>5. `FUN_006FA250(this, '7', …)`. **No RNG.** |
| 8 | `00710AB6` | 1 instr + fallthrough | 1. `match[0x8EB2] = 0`.<br>2. **falls into `00710ABD`**, i.e. the same body as default. |
| default (0,1,9..255) | `00710ABD` | 10 instr head + 3 359 instr body | 1. **does not clear `match[0x8EB2]`**.<br>2. `if (param_1 == 4)`: `frame+0x74 = 4`, `frame+0x36 = (side==0 ? 11 : 0)`, jump `0071101C` (skips `006C2BE0`/`00715F50`).<br>3. else `FUN_006C2BE0(match, this, &frame+0x74, &frame+0x36)`, then `FUN_00715F50(this, frame+0x74)`.<br>4. `FUN_006CB700(match, side, y, 0)`, `cm_goal_predicate`.<br>5. `cm_minimum_distance`, `cm_spatial_preparation`, `cm_keeper_lookup`, `cm_score_context`; then the scoring body `00710F8B..00713CC4`. |

Hard facts a port must reproduce:

1. Every case from 2 to 7 **consumes** the state (`= 0`) as its first store.
   The default edge does not; case 8 consumes it and then joins default.
2. Cases 5 and 6 never fall through to the default body. They jump straight to
   the commit call at `00713CBE` with their own arguments already pushed
   (`00710D50`, `00710D5F`, `00710ECE`, `00710EDD`).
3. Cases 2, 3, 4, 6, 7 end with `FUN_006FA250`; case 5 and one arm of case 6
   end at `00702050`.
4. The dispatch is on a **byte**; only 2..8 have dedicated arms.
5. `param_1` (the `[ESP+0x2BC]` byte) is the caller mode: 0 from `007103E0`,
   4 from `006BE710`. Mode 4 changes the default prologue (step 2 above) and is
   also tested at `007110E7`, `00711562`, `00711904`, `00711F19`, `007122D1`,
   `0071294B`, `00713486`, `00713690`, `007138E0`, `0071397F`, and read by the
   decision code at `00713749`, `00713B67`, `00713B95`.

---

## 2. Every direct RNG call site (59)

All sites are `CALL 0x0090CFC0` (cdecl, one dword bound, caller cleans).
Nested draws inside callees (`006BBA80` → `RNG(200)`, `00715F50` →
`RNG(0x15)`, `00700BD0`, `00702050`, `006FA250`, `006FA490`, `0070EC80`) are
**not** in this table and are not counted in the 59.

### 2.1 Sites reached only through a state case (9)

| # | site | bound | purpose (observed use) | case |
| --- | --- | --- | --- | --- |
| 1 | `00710B38` | `3` | fallback cell when `cm_choice_caller` returns null: `cell = 5 - draw` | state 3 |
| 2 | `00710C14` | `4` | case-2 fallback cell, `match[0x8EA7]==0`: `cell = draw` | state 2 |
| 3 | `00710C22` | `4` | case-2 fallback cell, `match[0x8EA7]!=0`: `cell = 8 - draw` | state 2 |
| 4 | `00710CB4` | `7` | case-4 fallback cell: `cell = 7 - draw` | state 4 |
| 5 | `00710CCD` | `3` | case-4 fallback lane, side 0: `lane = draw + 6` | state 4 |
| 6 | `00710CDD` | `3` | case-4 fallback lane, side ≠ 0: `lane = 5 - draw` | state 4 |
| 7 | `00710D38` | `100` | test draw for commit code: 0 → code 5, else code 1 | state 5 |
| 8 | `00710E5E` | `trunc(f32[P+0xA1] + 20.0)` | case-6 first gate; compared with `D` | state 6 |
| 9 | `00710EB6` | `100` | case-6 second gate (after `match[0x8EB1]=6`): code 6 vs 1 | state 6 |

State 7 has no RNG site. State 8 runs the default body below (after clearing
`match[0x8EB2]`).

### 2.2 Sites in the default body (50)

`case` is `default` for all rows (reached from state 0, 1, 9..255, and from
state 8 after its clear). Qualifiers such as "mode 4" are conditions inside the
body.

| # | site | bound | purpose (observed use) | case |
| --- | --- | --- | --- | --- |
| 10 | `007111A9` | `(C+500)/3` (signed, only when `C < -500`) | softens a strongly negative pressure value; result `-500`, clamp `[-2000,32000]`, then `*0.75` truncated into `P+0x29` | default |
| 11 | `0071137E` | `5` | tactical-word bit `0x400` gate; draw compared with `P[0x106]` | default |
| 12 | `00711527` | `3` | `D > 1.5` branch: `local_290 = P[0x109]/7 + draw + 3` | default |
| 13 | `00711574` | `50` | mode 4 only: when `P[0x109] <= draw`, take the `-500` score path | default, mode 4 |
| 14 | `007115C2` | `trunc(75*D - 4*P[0x106])` | first draw of the action-score block (after `00700BD0`) | default |
| 15 | `007115F5` | `-(draw14 + trunc(4*P[0x106] - 75*D))` | paired second draw; **negative bound**, first draw still pushed (`[ESP+0x1C]` aliases frame `+0x18`) | default |
| 16 | `00711714` | `2*(3*(F[0x4B]-F[0x4A]) + R[0x5B])` | score-margin draw; `draw == 0` decrements `P[0x100]` | default |
| 17 | `007117BF` | `4` | distance-adjust, `match[0x8EA9]==2`: `frame+0x20 = draw+1` factor | default |
| 18 | `00711896` | `trunc(f32[P+0x99]*10)` | distance-adjust second correction, first draw | default |
| 19 | `007118AF` | `trunc(f32[P+0x95]*10)` | second draw; `second-first` stored to `frame+0x20` | default |
| 20 | `00711921` | `20` | late gate: `EBX = draw+70`, compared with `clock/11` | default |
| 21 | `007119B5` | `R[0x5C]` | late-gate eligibility draw A | default |
| 22 | `007119BE` | `10` | late-gate draw B; requires `A < B` | default |
| 23 | `00711B87` | `trunc(20*D)` | role/other-player score: draw vs `P[0x10B]+5`, `S1 += 1500` | default |
| 24 | `00711BF5` | `trunc(D)` | score subtraction gate: draw vs `P[0x10B]+5` | default |
| 25 | `00711C66` | `trunc(3*D*D)` | score subtraction gate: draw vs `P[0x10B]-10+P[0x17]` | default |
| 26 | `00711D08` | `trunc(10*D)` | after `00713D90` returns false: draw vs `P[0x10B]` | default |
| 27 | `00711EEA` | `trunc(3000 - 1000*M)` | early hand-off gate, draw 1 (only entered when `M < 1.0`) | default |
| 28 | `00711EFC` | `Q + 2000` | hand-off draw 2; `draw1 > draw2` → `FUN_006FA490`, function returns | default |
| 29 | `0071260C` | `trunc((local_291+1)*(D+20)*D*D*D*200)` | `role&0x40 == 0`: `S1 += P[0x109]*325 - draw` | default |
| 30 | `0071265B` | same bound as #29 | `role&0x40 != 0`: `S1 += P[0x109]*500 - draw` | default |
| 31 | `007126FA` | `trunc(f32[P+0xE1])` | rare-event roll (`draw == 0` gate before the power block) | default |
| 32 | `0071271C` | `4` | second zero test in the same gate | default |
| 33 | `00712895` | `trunc(f32[P+0xB1])` | `2.0 <= D < 4.5` score add (`S1 += 0x9C4 + (W[P+0x29]+draw*200)*2`) | default |
| 34 | `00712A26` | `2*P[0x106] + 20` | `D >= 2.0` gate (tactical bit `0x0200_0000`): draw compared with `D` | default |
| 35 | `00712C71` | `trunc(f32[P+0xB1])` | tactical-flag `0x20000000` score add | default |
| 36 | `00712D16` | `300*P[0x2D]` | subtracted from `S1` inside the `00713E90`-based gate | default |
| 37 | `00712DFB` | `trunc(10000*D)` | fourth-power gate; compares `P[0x109]^4` with `draw` | default |
| 38 | `00712EEC` | `trunc(pow(f32[P+0x95],3) + 3*W[P+0x29] + 10000 - Q)` | long-range attempt gate | default |
| 39 | `00712F3B` | `500` | `5 <= D < 7`: 1-in-500 roll | default |
| 40 | `00712F57` | `trunc(10*D)` | if #39 returned 0: draw, clamped `>= 10`, becomes a divisor | default |
| 41 | `00712F71` | `400000 / max(10, P[0x109])` | score add from the clamped divisor | default |
| 42 | `00712FEE` | `trunc(30*P[0x106])` | `D < 1.0` first draw | default |
| 43 | `00712FFA` | `200` | second draw; `draw2 < draw1` enters the neighbour loop (#44) | default |
| 44 | `00713088` | `trunc(100*P[0x17] + 125*f32[P+0x95])` | per-neighbour add to `S2` inside the #43 branch | default |
| 45 | `0071322C` | `S1` | if `S1 > 2000`: add `draw` to the running total | default |
| 46 | `00713241` | running total | if `P[0x106] == 0`: replace total by `draw` | default |
| 47 | `0071334A` | `50*(20 - P[0x106])` | jitter 1 → `Q` | default |
| 48 | `00713370` | `50*(20 - P[0x106])` | jitter 2 → `(S2 - total) + draw` | default |
| 49 | `00713396` | `50*(20 - P[0x106])` | jitter 3 → `S3 + draw` | default |
| 50 | `007133B8` | `50*(20 - P[0x106])` | jitter 4 → `S1 + draw` | default |
| 51 | `007134A5` | `10` | re-roll gate: draw 0 → back to `00713333` (re-run #47–#50); else `FUN_006FA490` and return | default |
| 52 | `00713528` | `2` if `W[P+0x198] != 0x10`, else `10` | fallback decision code: draw ≠ 0 → code 4, draw 0 → code 2 | default |
| 53 | `007135B1` | `15` | code-3 arm, `match[0x8EA9]==3`: draw vs `P[0x109]` | default |
| 54 | `0071367B` | `120` | code-3 arm, `x` outside 2..6: draw vs `P[0x109]` | default |
| 55 | `007136F0` | `trunc(f32[P+0x95])`, narrowed by `MOVSX AX` (i16) | code-3 arm: draw vs `P[0x109]` sum | default |
| 56 | `007136FE` | `50` | code-3 arm: paired draw | default |
| 57 | `007137FF` | `2` | code 4, side 0, `frame+0x74 < 5`: `cell/lane` override (0 vs 8) | default |
| 58 | `00713839` | `2` | same override for side ≠ 0 | default |
| 59 | `00713995` | `10` | code 4: draw ≠ 0 + failed `006CB9B0` gate diverts to the code-2 path; otherwise `+0x198 = 9` then `006FA490` | default |

Derived bounds worth flagging (decompiler elides the x87 operand):

- #14/#15: `007115C2` computes `trunc(75*D - 4*P[0x106])`; `007115F5` then
  computes `trunc(4*P[0x106] - 75*D)` while the first bound is still on the
  stack, so its `[ESP+0x1C]` operand is the same `D` (`frame+0x18`). The final
  bound is the negated sum. The repo port documents this alias explicitly in
  `src/sim/geometry/decision_action_score.odin`.
- #38: the x87 stack is `pow(f32[P+0x95],3.0) + 3*W[P+0x29] + (10000-Q)`.
- #44: integer part is `100*P[0x17]` (`LEA` chain), float part is
  `125*f32[P+0x95]`.
- #54: `400000 / max(10, P[0x109])` uses signed `IDIV`.

---

## 3. Direct callees (46)

"status" = what exists in `src/sim` today (searched, not assumed):

- **ported** — an Odin file is annotated as the port of that address and exists;
- **partial** — only a sub-range, reduced domain or legacy model exists;
- **not ported** — no `src/` implementation.

| address | Ghidra name | calls | role (one line) | status |
| --- | --- | --- | --- | --- |
| `005A8F60` | `FUN_005A8F60` | 1 | error-path cleanup before the noreturn exit | not ported |
| `005B5270` | `FUN_005B5270` | 6 | 64-bit tactical word at `block+0x188B+side*8`; bits `0x0200_0000`/`0x0800_0000`/`0x2000_0000`/`0x4_0000_0000` | partial — `src/sim/geometry/tactical_flags.odin` (normalized row read only) |
| `005CC7D0` | `FUN_005CC7D0` | 1 | error-path helper (no arguments) | not ported |
| `005E8290` | `FUN_005E8290` | 1 | diagnostic message print/message box | not ported |
| `0068D020` | `FUN_0068D020` | 1 | zero the local 14-byte list header | partial — header modelled in `src/sim/records/event_registry.odin` |
| `0068D040` | `cm_owned_list` | 2 | destructor: walk nodes, free payload + node | ported — `src/sim/records/owned_list.odin` |
| `006BBA80` | `FUN_006BBA80` | 1 | last-event/commentary selector from `match+0x475A..`; contains nested `RNG(200)` | not ported |
| `006BCBD0` | `cm_pressure` | 1 | signed pressure count + short sum + optional snapshot list | ported — `src/sim/geometry/pressure.odin` |
| `006BCE80` | `cm_neighbor_choice` | 1 | neighbour cell choice, writes two bytes | ported — `src/sim/geometry/neighbor_choice.odin` |
| `006BD5B0` | `cm_forward_guards` | 2 | forward-guard predicate | ported — `src/sim/geometry/forward_guards.odin` |
| `006C2BE0` | `FUN_006C2BE0` | 1 | clamp `match[0x8EA7]/[0x8EA8]` + subject position into the ordered cell | not ported |
| `006C38C0` | `cm_role_query` | 13 | role word lookup from the tactical word table | ported — `src/sim/geometry/action_post_direction.odin`, `action_post_helpers.odin`, `action_post_phase_resume.odin` |
| `006C38F0` | `FUN_006C38F0` | 3 | secondary role/flags word from `match[0x8EC4+side*4]` by slot | partial — legacy `src/legacy/match/positions.odin` only |
| `006C3950` | `cm_minimum_distance` | 1 | minimum distance with tactical low-bit/busy filter | ported — `src/sim/geometry/minimum_distance.odin` |
| `006C3A00` | `cm_spatial_preparation` | 1 | weighted count of nearby opponents | ported — `src/sim/geometry/spatial_preparation.odin` |
| `006C4180` | `FUN_006C4180` | 1 | lane delta: `match[0x8EB0]-y` (side 1) or `y-match[0x8EAF]` | not ported |
| `006C6A30` | `cm_choice_caller` | 7 | primary action-choice query (out cell, dir, lane, score, score2) | ported — `src/sim/geometry/choice_caller.odin` |
| `006CB700` | `FUN_006CB700` | 1 | scan 20 roster records relative to a y line, return count/flag | not ported |
| `006CB780` | `cm_goal_predicate` | 1 | goal-facing predicate, returns 0/1/2 | ported — `src/sim/geometry/goal_predicate.odin` |
| `006CB910` | `FUN_006CB910` | 1 | central-lane predicate (true when `x` outside 2..6) | not ported |
| `006CB930` | `FUN_006CB930` | 2 | own-third predicate (`y<3` side 1, `y>8` side 0) | not ported |
| `006CB9B0` | `cm_angle_gate_006CB9B0` | 1 | angle-gate variant used before the fallback decision code | ported — `src/sim/geometry/angle_gate.odin` |
| `006CC070` | `cm_corridor` | 1 | corridor byte (0/1) | ported — `src/sim/geometry/corridor.odin` |
| `006CE110` | `cm_keeper_lookup` | 1 | nearest-opponent/keeper lookup | ported — `src/sim/geometry/keeper_lookup.odin`, `role_cache_step.odin` |
| `006CE310` | `cm_score_context` | 2 | five-byte score context | ported — `src/sim/geometry/score_context.odin` |
| `006D42A0` | `cm_decision_eligibility` | 2 | decision-eligibility fixture gate | ported — `src/sim/records/decision_eligibility.odin` |
| `006D6F70` | `cm_commentary_queue` | 2 | queue a commentary/event record | ported — `src/sim/geometry/commentary_queue.odin` |
| `006F09B0` | `cm_distance` | 1 | pitch distance from the `0xA15E44` table | ported — `src/sim/geometry/distance.odin` |
| `006F09F0` | `FUN_006F09F0` | 3 | set the action word `P+0x198` and the `0x0F/0x11/0x12` event state | not ported |
| `006F4920` | `FUN_006F4920` | 2 | player position/angle setter | ported — `src/sim/geometry/action_carrier_angle.odin` (complete) |
| `006F9F90` | `cm_angle_gate` | 5 | angle gate | ported — `src/sim/geometry/angle_gate.odin` |
| `006FA250` | `FUN_006FA250` | 6 | event start: `P+0x2B++`, `006FAD40`, follow-up state; **terminal boundary** | not ported |
| `006FA490` | `FUN_006FA490` | 8 | action queue/dispatch → `006FAD40`; **terminal boundary** | not ported |
| `00700BD0` | `FUN_00700BD0` | 5 | special-action/shot evaluation, returns short + out byte | partial — `src/sim/geometry/shot_selection.odin`, `shot_base.odin` (prefix; scoring after `00701311` separate) |
| `00702050` | `FUN_00702050` | 1 | action commit (ECX + 6 stack args; calls `007103E0`, has its own RNG) | not ported |
| `0070EC80` | `FUN_0070EC80` | 1 | decision execution (1 788 instructions, 27 direct RNG sites) | partial — `src/sim/geometry/action_prefix.odin` (`0070EC80..0070ED1F`) |
| `00713D90` | `FUN_00713D90` | 1 | position relation predicate (same cell / behind) | not ported |
| `00713E90` | `FUN_00713E90` | 1 | angle/threshold predicate, returns 0/1/2 | ported — `src/sim/geometry/action_direction.odin` (complete) |
| `00715F50` | `FUN_00715F50` | 1 | ordered-cell selection; contains nested `RNG(0x15)` | not ported |
| `0090CFC0` | `FUN_0090CFC0` | 59 | bounded RNG core | ported — `src/sim/random/stream.odin` |
| `0090D130` | `FUN_0090D130` | 1 | diagnostics formatter | not ported |
| `00944C9F` | `FUN_00944C9F` | 1 | sprintf-style formatter | not ported |
| `00944CFF` | `FUN_00944CFF` | 1 | splitpath | not ported |
| `00945640` | `__ftol` | 51 | x87 truncate to signed 64-bit | ported as numeric primitive (`sb_ftol` in `src/sim/numeric/dyadic.odin`, used by the decision ports) |
| `00945934` | `FUN_00945934` | 1 | process exit (noreturn) | not ported |
| `00945FF0` | `FUN_00945FF0` | 4 | x87 `pow` | partial — `src/sim/numeric/choice_power.odin`, `action_direction_power.odin` (specific bases/exponents) |

Note: `research/STATUS.md` reports "`007109F0`: 16/20 callees". The live
inventory here is 46 distinct direct targets (211 `CALL`s); the 20-item figure
is a reduced dependency set, not this call graph.

---

## 4. Minimal porting order for the reference scenario

### 4.1 Reference scenario (explicit definition)

"Normal open-play action" is defined here narrowly as **the reference entry
the repo already witnesses**: `FUN_007103E0` → `00710654` with `PUSH 0x0`
(mode 0), `match+8EB2 == 0`, i.e. the default arm `00710ABD` / `00710F8B`.
The target deliverable of the order below is one pass through that body ending
at an action boundary: `00702050` (`00713CC0`), `0070EC80` (`007139CB`), or
`006FA490`. This definition says nothing about which football action results.

### 4.2 What is already ported (interior spans only)

| span | file | evidence |
| --- | --- | --- |
| `00711046..00711095` | `src/sim/geometry/spatial_preparation.odin` | `research/functions/spatial-preparation.md` |
| `007110BB..007111F9` (mode-4 exit `00711339`) | `src/sim/geometry/decision_step.odin` | file header |
| `00711370..00711442` | `src/sim/geometry/decision_tactic_gate.odin` | file header |
| `00711442..007116A7` (bounds inferred; header gives no explicit span) | `src/sim/geometry/decision_action_score.odin` | file header + RNG sites `0x7115…` |
| `007116A7..00711761` | `src/sim/geometry/decision_score_margin.odin` | file header |
| `00711761..007118EA` | `src/sim/geometry/decision_distance_adjust.odin` | file header |
| `007118EA..00711A87` | `src/sim/geometry/decision_late_gate.odin` | file header |
| `00713CC5..00713CDB` + epilogue `00713BDE..00713BF0` | `src/sim/geometry/decision_dispatcher_cleanup.odin` | file header (`00713CC5 -> 00713BDE`) |

The entry (`007109F0..00710F8A`), the gap `00711095..007110BB`, and everything
from `00711A87` to `00713CC5` are **not** ported.

### 4.3 Ordered slices

Each step is independently testable. Port the leaves before the slice that
first calls them.

| # | slice | new deps that must land first | reused ports | exit / boundary |
| --- | --- | --- | --- | --- |
| 1 | `007109F0..00710AB6` entry + state switch | none (`cm_distance`, list ctor already available) | `006F09B0`, `0068D020` model | switch reads `match+8EB2`; returns a case id |
| 2 | `00710AE5..00710C58` cases 3 and 2 | `cm_choice_caller` (ported) | `0090CFC0` | `FUN_006FA250` → **Unported** |
| 3 | `00710C59..00710D15` case 4 | — | `0090CFC0` | `FUN_006FA250` → **Unported** |
| 4 | `00710D64..00710F8A` cases 7 and 6 | `00700BD0` (partial: port the used prefix or stop) | `0090CFC0` | `FUN_006FA250` / `00702050` → **Unported** |
| 5 | `00710D16..00710D63` case 5 | `00700BD0` | `0090CFC0` | `00702050` → **Unported** |
| 6 | `00710ABD..007110BB` default prologue | `006C2BE0`, `00715F50`, `006CB700` | `006CB780`, `006C3950`, `006C3A00`, `006CE110`, `006CE310`, `0068D020` | hands `frame`/`EBP`/`pvVar14` to §4.2 spans |
| 7 | wire `00711046..00711A87` (the eight spans above) | — | all spans exist, but not composed into one dispatcher | exit ids `007111F9`/`00711339`/`00711A87` |
| 8 | `00711A87..0071217D` | `00713D90`, `006CB930`, `006C38F0` (legacy only) | `cm_role_query`, `cm_angle_gate`, `0090CFC0` | sites #23–#28; exits at `006FA490` (**Unported**) |
| 9 | `0071217D..007130A9` | — | `cm_neighbor_choice`, `cm_forward_guards`, `0090CFC0` | sites #29–#44 |
| 10 | `007130A9..0071373A` | `006CB910`, `006BBA80` | `006F9F90`, `00700BD0` (partial) | sites #45–#56 |
| 11 | `0071373A..00713CC5` decision switch | `006F09F0`, `00702050` | `006F4920`, `cm_commentary_queue`, `006CB9B0` | sites #57–#59; commit / `0070EC80` |
| 12 | terminal boundary | `006FA250`, `006FA490`, `00702050`, `0070EC80` (only a prefix exists) | — | one action finally committed/queued |

### 4.4 Explicit Unported boundaries

These are not optional decoration — they are where a dispatcher-only port stops
producing faithful output:

1. `FUN_006FA250` (6 call sites) and its chain `006FAD40`.
2. `FUN_006FA490` (8 call sites) and its chain `006FAD40`.
3. `FUN_00702050` (the commit at `00713CC0`; cases 5/6 jump into it at
   `00713CBE`). It calls `007103E0` and `cm_action_target_none`, and has its own
   RNG stream.
4. `FUN_0070EC80` (call at `007139CB`; only `0070EC80..0070ED1F` is ported).
5. `FUN_006F09F0` (3 call sites; sets `P+0x198` to `0x0F/0x11/0x12`).
6. Leaves: `006C2BE0`, `006CB700`, `006CB910`, `006CB930`, `006C4180`,
   `00713D90`, `00715F50`, `006BBA80`.
7. **RNG stream boundary:** `006BBA80` (`RNG(200)`), `00715F50` (`RNG(21)`),
   `00700BD0`, `00702050`, `0070EC80` (27 sites) draw from the same generator.
   Until they are ported, even a byte-perfect dispatcher slice cannot reproduce
   the original RNG sequence or `+8EB2`/`+0x198` side effects.
8. Return values are contractual: the normal tail `00713CC5..00713CDB` reaches
   the epilogue with `AL = 0`, while the mode-4 code-3 path
   `00713BC3..00713BDC` executes `CALL 0068D040` then `MOV AL,1` and jumps to the
   same epilogue `00713BDE`.

"Minimal" here means: the smallest ordered set of slices that can reach a
commit boundary with every dependency either ported or explicitly stubbed at a
named address. It does not mean the dispatcher becomes ported: steps 1–12
together are still not evidence that `007109F0` is complete.

---

## 5. The five riskiest branches

1. **Case 8 falls through to default** (`00710AB6` → `00710ABD`).
   The jump table sends state 8 to the same `MOV [EAX+0x8EB2],0` that every
   other case uses, then execution continues into default without a second
   transfer; the `JA` default edge reaches `00710ABD` *without* clearing. A port
   that merges 8 with default, or that clears state on the default edge,
   changes what `007103E0`/`006BE710` observe on the next call and may re-enter
   a stale case. This is a one-store difference with state-machine consequences.

2. **Cases 5 and 6 jump into the middle of the commit call** (`00713CBE`).
   Four jumps (`00710D50`, `00710D5F`, `00710ECE`, `00710EDD`) land *after* the
   normal argument setup at `00713CA3..00713CBD`. The case pre-pushes six dwords
   — commit code `0x33`/`0x35`, the `00700BD0` short (as EDI and again from the
   `frame+0x64` slot), the draw-selected code 1/5/6, and two zeros — then enters
   at the `CALL 00702050`. Modelling them as `break` or as `FUN_006FA250`
   changes the action code, the short value and the `+0x2B` counter inside
   `00702050`, and skips the `+0x198` word these cases never write.

3. **Paired draws `007115C2` / `007115F5` (bound of the second depends on the
   first).** The first bound `trunc(75*D - 4*P[0x106])` stays on the stack while
   the second is computed, so `[ESP+0x1C]` aliases frame `+0x18`; the second
   bound is `-(draw14 + trunc(4*P[0x106] - 75*D))`, i.e. normally **negative**.
   A port that recomputes `D` from a different slot, normalises the negative
   bound to positive, or pops the first argument early will desynchronise every
   later draw. `decision_action_score.odin` documents the same alias; the RNG
   contract for zero/negative bounds must be reused exactly.

4. **Decision-code switch `0071373A..00713CC5` (codes 1/2/3/4).**
   `code 1` requires `C != 0` and commits at `00702050`; `code 2` calls
   `0070EC80` and writes `+0x198 = 0x10`; `code 3` under `param_1 == 4` destroys
   the local list and **returns 1 without any action**; `code 4` writes player
   coordinates through `006F4920`/`006F09F0` and sets `+0x198 = 0x0F/0x11/0x12`.
   Two overrides sit on top: `W[P+0x198] == 0x3B` forces code 3, and
   `param_1 == 4 && (code 1 || code 2 || local_275 == 0)` forces code 3. A
   single inverted condition changes whether an action exists at all and which
   return value (`0` vs `1`) the caller sees.

5. **The `007134A5` re-roll loop.**
   `RNG(10)` at `007134A5` either falls through to `FUN_006FA490` (function
   returns) or jumps back to `00713333`, re-running all four jitter draws
   (#47–#50) and then re-evaluating the same gate. The loop is only taken when
   `P[0x106] != 0`. A single-pass port silently consumes 1 draw instead of
   1+4·k draws and can emit an action the original rejects; it also changes
   `Q`, `S1`, `S2`, `S3` accumulated by the jitters.

Adjacent, lower-ranked but still easy to get wrong: the `param_1 == 4`
prologue bypass at `00710ABD` (skips `006C2BE0`/`00715F50` entirely), and the
`local_260 != 0 → code 1` assignment at `0071349C`.

---

## Appendix — reproduction

```bash
# decompilation (identical to /tmp/dec_007109F0.json)
curl -s 'http://127.0.0.1:8089/analyze_function_complete?function=007109F0&include_disasm=false&include_completeness=false'

# instruction listing with operands (3 824 instructions)
curl -s 'http://127.0.0.1:8089/disassemble_function?address=007109f0'

# jump table at 0x713D5C (7 dwords)
curl -s 'http://127.0.0.1:8089/read_memory?address=0x713d5c&length=28'

# per-callee name / plate comment / port annotation
curl -s 'http://127.0.0.1:8089/analyze_function_complete?function=006C6A30&include_disasm=false&include_completeness=false'
```

What was **not** verified here: live execution of any of these branches, an
oracle for the dispatcher as a whole, and the football meaning of any field.
`+0x8EB2` values outside 0..8 were not observed; the map only states the
instruction semantics. The 46 callee roles are descriptive, derived from
signatures, plate comments and the dispatcher's call sites.
