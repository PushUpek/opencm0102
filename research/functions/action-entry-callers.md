# 006CFE10: first-player invariant at the seven direct call sites

The seven recognized direct callers cannot reach CALL with first=null on
ordinary successful control flow, assuming the null page is unmapped. This
also excludes first=null/second!=null, regardless of the second pointer.

| CALL | Containing function | First argument | Required preceding operation |
|---|---|---|---|
| 006C9E72 | 006C9CD0 | EDI | 006C9E48 TEST EDI,EDI; 006C9E4E JZ 006CB41A |
| 006F72FE | 006F6C00 | ESI | 006F72F5 read [ESI+19E] |
| 006FB512 | 006FAD40 | ESI | 006FB508 read [ESI+19E] |
| 0070EDA1 | 0070EC80 | ESI | 0070ED8E read [ESI+19E] |
| 006F0B0C | 006F09F0 | ESI | 006F0AF7 read [ESI+19E] |
| 006F0E75 | 006F09F0 | ESI | 006F0E69 read [ESI+19E] |
| 007024B4 | 00702050 | ESI | 007024A3 read [ESI+19E] |

The last PUSH supplies the first player. In the explicit-check block the
intervening MOV preserves flags, and the zero branch leaves the call block.
In the other six blocks ESI=0 would fault at address 0x19E before reaching
CALL. No intervening instruction changes the player register or calls another
function. Stack-local writes after PUSH do not replace the first argument.
The second pointer is supplied by EBP at 006C9E72/006FB512, EDX at 006F0B0C,
and EDI at the other four sites; its value does not weaken this proof.

Ghidra reports seven call references. An independent whole-image objdump scan
confirms precisely these seven direct CALL instructions and no direct tail JMP
to 006CFE10. All 47 instruction starts after the precondition through CALL
have no explicit incoming Ghidra references. The independent disassembly scan
also finds no direct branch/call entering these interiors. The retained export
contains only the setup blocks, rather than six entire function bodies.

Reproduce from the repository root:

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/choice_audit/action_entry_callers.py
```

The audit verifies the original image SHA256, exported instruction bytes,
contiguous block coverage, call inventory, first-argument PUSH, preconditions,
register preservation and direct alternate entries. Ghidra reference absence
is retained evidence, not a fresh Ghidra query performed by the script.
[Machine-readable result](../experiments/action-entry-callers-audit.json).
[Retained Ghidra export](action-entry-callers-static.json).

This is a bounded static proof for recognized direct callers, not a live-match
trace, a proof against arbitrary computed indirect entry, memory corruption,
exception handlers changing execution context, or mapping the null page.
A null receiver can fault earlier in a caller: this result does not make those
callers null-safe. Both-null remains an isolated valid callee test even though
these seven ordinary call paths require a nonnull first argument.

The [first-null oracle](action-first-null.md) demonstrates the callee fault for
invalid synthetic input. Together these findings justify keeping first-present
contracts in the full-entry ports. Point 10 remains open for cold refresh paths,
remaining helper dependencies, full caller/epilogue integration and live checks.
