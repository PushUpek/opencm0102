# Live match acquisition — Arsenal v Barnsley, 2026-10-20

User authorized GUI navigation after inserting the CD. Verified isolated
`cm-analysis` process: Windows PID340, original EXE hash unchanged, module and
CWD both resolve to `build/runtime-game`. The CD dialog was accepted normally.
Created manager Codex Test, took Arsenal, arranged an accepted home friendly
against Barnsley for 21 July2001, selected eleven available players and started
at Highbury. Captain automatically selected by the game; no substitutes.

The match is left **paused in minute3 at 0:0**. Window-only screenshots:
`build/arsenal-barnsley-20261020-kickoff.png` and
`build/arsenal-barnsley-20261020-paused.png`.
[GUI evidence manifest](../experiments/arsenal-barnsley-20261020-gui.json).

## Measured live boundary

[Live report](../experiments/decision-live-20261020-result.json): 32 actual
invocations of 007110BB through before 007111F9 (the tracer also supports the
mode-4 exit before 00711339, not taken in this sample). Independently replayed
in Odin twice: **zero differences**, identical replay, seven RNG calls and
18 appended 446-byte payloads. The complete match prefix is unchanged outside
subject+29; fixture/tactics and x87 CW/TOP preserved. All seven patched bytes
independently verified restored after detach. The original EXE file is untouched.

This is real debugger-observed execution, not a private-PE synthetic fixture.
It does **not** include the later full choice at 006C6A30 or the boundary before
00711370/00711442. No full caller live or full-match equivalence is claimed.

## Real-input adapter correction

Initial conversion incorrectly treated all four potential link slots as player
pointers, even when signed player+101 was zero. Actual unused slots contained
values such as 0x0001E000, 0x0804E000, 0x52AA0000 and 0x0000FFFF. Original
00714C60 checks the signed count before reading a link. The adapter now maps
valid player pointers, rejects foreign pointers in used slots and retains
unread bytes exactly. The production pressure API validates only used subject
links; appended payloads preserve all remaining bytes. Composed choice input
normalization follows the same rule.

Acquisition code and native observations did not change. The report explicitly
records that the converter changed after capture, with current converter/model
hashes. Tracer/runner identity and restored instructions remain strict.

Regression: 1,536 original pressure cases with new opaque unused-slot fixtures,
3,146,112 numeric cases, zero differences and seven mutations detected;
432 composed dispatcher cases, zero differences and 13 mutations detected;
64 debugger self-test calls, zero differences. The negative domain test now
marks a foreign pointer as used before requiring rejection.

## Available state for the next capture

Fresh repeated reads of the paused match captured 50,389 prefix bytes,
65 baseline records, 81 relation/session records, 234 linked records and
122 context records. These are stable sequential reads, not an atomic
006C6A30 entry capture. Generic live capture/session reports now describe this
new match and must not be joined to old traces without matching identity/hash.

Next: extend entry-held dependency capture and output/RNG observations to the
full choice boundary before 00711370, then compare the independent caller.
The game/match prerequisite is now satisfied; remaining work is instrumentation.
