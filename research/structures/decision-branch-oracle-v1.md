# Decision-to-action prefix and normal continuation oracle formats

Target hash and native/compiler source fingerprints are in the accompanying
reports. All integer fields below are little endian. Generated sources remain
in build/; the generators and source fragments are tracked. No input EXE or
running game is modified.

## Standalone action prefix APR1

Header: magic31525041, count12288, row_size540, all u32.
Each row: id/PC/active/argument/side/field4d (6 dwords), two presence masks,
PRNG before/after (6 dwords), counters before/after (4 bytes), 40 input f32
bit patterns, 40 signed record+5D bytes, 40 output f32 patterns, side-helper
call count, continuation flag, signed stack delta, EBX/EBP/EDI, physical frame
56 bytes, then a 40-byte RNG record (site/depth/bound/result/before/after).
Argument stores all 32 native bits; only its byte is consumed by the port.

The native bridge poisons local storage before entry, captures the ED1F
boundary and uses the original callee epilogue to return. Rejection naturally
executes that epilogue without touching the ED1F stop. Delta=-56 is measured
at ED1F; delta=+8 is measured after actual RET4 relative to callee-entry ESP.
All caller nonvolatile registers must be restored after return. Unobserved
and observed passes compare complete frame/arena/PRNG outputs. Odin compares
only initialized local bytes, not poison/saved-register storage.

Known zero bytes of the 56-byte callee frame:12,13,18,1C,20..23,30..33 (hex).
Saved nonvolatile registers at0..0F and other locals are not invented by the
port. Full first RNG result is EBP at ED1F, EDI=0, ESI=source and BL=argument.
Higher EBX bits are inherited. The continuous wrapper exports their explicit
known mask derived from the preceding independent port.

## Standalone normal continuation DNC1

Header: magic31434E44, count24576, row_size2052.
Each row: id/PC, source446 bytes, tactics[2][11]u16, before/after frames768
bytes each, role-call count, ftol-call count, raw pre-ftol f80 (10 bytes).
The original role query and integer converter execute. The bridge checks
that the whole arena and EBX/EBP/ESI/EDI remain unchanged, plus CW and x87 TOP.
The port's raw arithmetic uses exact 2^-40 units. Source+9D is validated only
when the numeric branch is reached; ignored NaN inputs are allowed.

## Continuous DCP3 / DCP4

These extend the previous DCP2 row and retain its 1 MiB raw input arena,
768-byte parent frame, legacy outputs, payloads, 40 players/caches, 32-byte
late metadata and 44-byte ordered RNG records. Headers contain magic33504344
(DCP3) or34504344 (DCP4), count52, frame_size768, draw_size44.

After late metadata, both add 104 bytes:

| Offset | Field |
| --- | --- |
| 0 | prefix called |
| 4 | prefix continuation |
| 8 | signed callee stack delta |
| 12 | actual stack argument |
| 16,20,24,28 | EBX, EBP, EDI, ESI at ED1F |
| 32 | side-helper call count |
| 36 | two output counters, packed low16 |
| 40 | EBX observed at action entry, independently checked against the preceding port |
| 44 | physical-boundary verification marker1 |
| 48..103 | physical callee frame56 |

DCP4 adds a further26 bytes: four u32 fields (normal_called, role_calls,
numeric_calls, verification marker1), then raw numeric f80 (10 bytes).
RNG records follow that metadata.

The original `007139CB/007139CD` instructions call the real action entry.
At ED1F, a stop captures state and jumps through the original epilogue. The
parent is stopped at7139D2, before source+198=0x10. This controlled unwind
allows the bridge to read the parent frame; it does not execute or validate
the remainder of the action. The prefix's saved local frame and its measured
ESP describe the true interior boundary before that unwind.

DCP3 ordinary edge stops at711A87. DCP4 executes the entire original normal
continuation and stops at711B1A. Legacy late metadata still identifies which
late edge was selected; the outer report identifies the final boundary.
The port receives only initial raw state and PRNG, not checkpoint answers.
Full player/frame/list payload outputs, caches, counters, helper counts,
meaningful register bits and every ordered RNG record are compared.

Three native passes: original helpers, observed helpers, then changed incoming
scratch at the late block. Only promised register/frame bits are compared in
the perturbation pass; helper observers may not change outputs or call order.

Checkers explicitly use `-o:none`: a local compiler profile showed LLVM
EarlyCSE spending minutes on large nested aggregate values at optimized
levels. No optimized-build performance claim is made for these new wrappers.
Each runner retains the original corpus and deletes exact repeat/temporary
mutation copies after successful comparison. `--replay-existing` on the two
continuous runners verifies the original corpus, native EXE and all recorded
native source fingerprints before rebuilding the checker.
