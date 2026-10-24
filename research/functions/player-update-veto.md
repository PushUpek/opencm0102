# Full player-update veto00866F60: B1–B10 — 2026-10-23

`records.player_update_veto` ports the entire00866F60 helper for canonical,
present source/player/club records with nonnegative source IDs. The function
has287 instructions, no callees and no RNG. Its two absolute references point
to the actual source and club tables. Inventory, relocation operands and bytes
are checked by objdump and independent PE reads.

Reproduce:
`PYTHONDONTWRITEBYTECODE=1 python3 tools/penalty_oracle/run_player_update_veto.py`.
[Machine report](../experiments/player-update-veto-result.json).

## Ten substeps and results

| Step | Domain | Cases | Veto results |
| --- | --- | ---: | ---: |
| B1 | Source is CF/D3 or flags are zero: early exits | 2048 | 0 |
| B2 | Signed byte comparisons and modulo256 score | 2048 | 477 |
| B3 | Morale and signed source61+B thresholds5750/7250 | 2048 | 484 |
| B4 | Seven flag families and count-dependent penalties | 2048 | 1795 |
| B5 | Source59<15 and player4E low bit | 2048 | 1028 |
| B6 | Scores25/18 for flag families1000002/20020/200 | 2048 | 1130 |
| B7 | Flag4 with source57>15/source5B<10 | 2048 | 1066 |
| B8 | Families2808/82200 and player40 bit8 | 2048 | 833 |
| B9 | Unconditional flags1/10/100 and final morale threshold | 2048 | 1651 |
| B10 | Actual remove→update→veto→cleanup caller outside type5 | 2048 | 1781 |

20480 cases /0 differences;10245 vetoes. The repeated corpus is identical,
all684 controlled output mutations are rejected, and observer-enabled final
state agrees with the original without observers. Every true-return site
(11 sites) and the false return are observed. Count covers0–7 and the corpus
contains255 distinct score bytes. Native IDs are0–7, so all remainders modulo7
are exercised; larger positive IDs are not separately tested.

## Algorithm

If the actual source pointer equals club+CF or club+D3, or the player's flags
are0, the helper returns0 without computing a score. Otherwise its base is
`source.id %7 + source59 + source5A + source5B`, calculated modulo256.
Adjustments for attributes equal to1, signed values below6, morale bonuses,
and signed source61+B thresholds also operate on this wrapped byte.
The optional source61 pointer can be null. Exact thresholds5750/5751 and
7250/7251 and high-bit words32768/65535 are covered with independent pointer
presence, avoiding a fixture correlation that would skip a threshold.

Six flag families contribute one count each:20000,40000,1000002,200600,2840,14.
The seventh contributes once if player40 bit8 is set or flags4582208 are
present. Count>1 adds the common and attribute-dependent penalties. Signed
score, source attributes and morale then select the ordered guard conditions.
All11 true branches are compared against their actual machine-code exit;
the final condition is signed morale < -70 - signed source59.

The port returns veto, score/count, whether score was computed and the selected
exit. These diagnostic values are not expected results supplied as inputs:
the native harness reads DL/CL at00867107 and separately observes the11
MOV EAX,1 return sites.
The score observer replays the original MOV AL,[ESI+59]/CMP AL,15 while
preserving other registers and flags. Each exit observer replays the original
MOV EAX,1. Direct native return EAX must also equal the unobserved result.

## Continuous original caller beyond type5

B10 executes008674E0, which removes the requested mask and calls00867240.
These fixtures use player+35 low6bits0, a consistent club ID, a present
source61, player4E bit8 set and player49=0. Thus the real lookup/cache path
reaches the real00866F60; a transparent thiscall observer forwards the actual
player pointer and captures the real return value.

Both return values occur. On veto,00867240 exits immediately. On no veto,
it reaches its subsequent player4F high-nibble70 guard and exits there.
00549D60 then executes actual first-match schedule cleanup. Only the selected
flag word, cache pointer and matching schedule pair may change. Cleanup is
called even if the requested player flag was already clear. The entire source,
player, club, auxiliary and mapping buffers are guarded; exact permitted
changes are compared both by native checks and the independent Odin checker.

This is the complete veto helper plus a continuous **guarded** caller. It does
not execute the updater beyond every guard. Unexpected8C5450/4D9460 or RNG
entry is fatal, never replaced by a constant result. Source/player tables use
consistent IDs and backreferences; no selected helper result is stubbed.

## Verification and remaining scope

Each case compares boolean result, score-observed marker, wrapped score,
flag count, actual exit, caller-helper call count, final flags/cache, and both
schedule pairs. Unobserved and observed final state must agree. ESP/nonvolatile
registers, x87CW/TOP and SEH are preserved. This integer-only helper consumes
no RNG, and native RNG entry is guarded as forbidden.

Fresh checker regressions against existing original corpora: active type81
10240/0 and continuous expiry/parent-alternate2624/0. Records package, Python
syntax, source/corpus hashes and diff checks pass. Repeat/mutated corpora are
removed; one2.5MiB reference corpus remains. Original EXE is unchanged, no game
entrypoint or code in the running game is invoked.

Still open: full00867240 updates past the remaining guards, event00419840,
continuous reaction/queue/expiry composition and live evidence. The prior
active81 API retains its explicit type5 domain; this work does not silently
extend that API to every player state.
