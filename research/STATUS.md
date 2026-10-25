# STATUS — 2026-10-25

## Jedno zdanie

Etap 5 jest na **~30%**; bramka **G0 (warsztat) jest domknięta**, a następny
krok to **G1/T5** — format śladu i comparator pierwszej różnicy.

## G0 — warsztat (domknięta 2026-10-25)

| Zadanie | Stan | Dowód |
|---|---|---|
| T1. Czerwony `decision-follow case=63` | **domknięte jako `known-red`** | [raport](experiments/decision-follow-case63-failure.json); pełny korpus `ee5a…` w `build/evidence-g0/`; port daje `outgoing argc=9`, oryginał `0`; seed 0/1/COVER przechodzą |
| T2. Runner regresji | **domknięte** | [checks.json](../tools/audit/checks.json), [run_checks.py](../tools/audit/run_checks.py), `make audit`; 21/21 core, 1 slow, 1 known-red; [raport](experiments/regression-20261025-110137.json) |
| T3. Ghidra jako baza wiedzy | **domknięte z fallbackiem** | 50/50 nazw i tagów, [plan](ghidra-engine-annotations.json), [skrypt](../tools/ghidra/apply_annotations.py), [raport](experiments/g0-ghidra-annotations-result.json); dekompilator GUI nadal zepsuty → headless 12.2 |
| T4. Triage i STATUS | **domknięte** | [critical path](CRITICAL-PATH.md) (15 pozycji), [backlog](BACKLOG-STAGE5.md), ten plik |

## Regresje

```text
make audit        -> 21/21 core PASS, 0 fail
make audit-known-red -> 1 known-red (case 63), 0 unexpected
make audit-all    -> core + slow (build >5 min) + known-red
```

Raport: [regression-20261025-110137.json](experiments/regression-20261025-110137.json).
Test odporności runnera: podmieniony bajt w korpusie `pitch-distance` →
`geometry mismatch mode=2 x=8 y=11 tx=6 ty=11`, exit 3 (wykryte).

## Etap 5 — bramki

| Brama | Stan | Następne |
|---|---|---|
| M1 ślad | ~65% | T5: `match-trace-v1` + comparator |
| M2 stan | ~40% | T6: pakiet `src/sim/match` z migawki |
| M3 zegar/okresy | ~20% | T9/T10 |
| M4 decyzje/posiadanie | ~48% | T7/T11; granica `0070FC7B` przed `006CD770` |
| M5 wynik akcji | ~12% | T12/T13 |
| M6 przepisy | ~8% | T14 |
| M7 stan zawodnika | ~45% | T15 |
| M8 koniec | ~5% | T16 |
| M9 silnik bez GUI | ~5% | T7 |
| M10 dwa mecze | 0% | T17 |

## Pokrycie silnika (proxy)

- 18/86 funkcji z RNG w `src/` (21%), 273/1285 miejsc RNG (21%);
- `006CFE10`: 7/8 bezpośrednich callees (88%);
- `007109F0`: 16/20 (80%), ale sam dispatcher nie jest portem;
- `007103E0`: 5/9 (56%);
- `006B98C0` (pętla): **9/50 (18%)**.

## Ghidra

- program: `cm0102.exe` (`/older/cm0102.exe`), 9 286 funkcji;
- **50/328** funkcji silnika ma nazwę, tag i plate comment; 0 kolizji;
- dekompilator MCP: **nadal zepsuty** (`Decompilation did not complete`);
  disassembly, xrefs, nazwy i tagi działają;
- fallback: headless Ghidra 12.2 na kopii read-only;
- archiwum przed zmianami: `build/ghidra-cm-pre-g0.gar` (103 MB).

## Live

- proces gry żyje (CrossOver/wine, kopia `build/runtime-game`);
- EXE i zapis zgodne z manifestem (`0c78e7da…`, `f24ab61a…`);
- ostatni pełny pomiar: 77 wywołań, 80 RNG, 0 różnic;
- wcześniejszy crash `0xC0000005 @ 0x0090C510` — przyczyna otwarta;
- brak śladu pełnego meczu.

## Znana czerwień

- **case 63** z zachowanego korpusu `ee5a7e9b…`: `outgoing argc` 9 vs 0.
  Nie jest to regresja seed-0; parametrów generacji korpusu nie udało się
  odtworzyć. Wraca przy T12 (`006CD770`).
- **dekompilator GUI** — obejście: headless.

## Następne zadania

1. **T5** — `research/structures/match-trace-v1.md` + `tools/trace/compare_trace.py`.
2. **T6** — `src/sim/match` (stan z migawki, `Match_Init_Report`).
3. **T7** — `tools/run_match_slice`, 11 jednostek lub jawna granica.

## Linki

[Audyt](AUDIT-2026-10-25.md) ·
[TODO wykonawcze](TODO-EXECUTION.md) ·
[Critical path](CRITICAL-PATH.md) ·
[Backlog](BACKLOG-STAGE5.md) ·
[STAGE-5-TODO](STAGE-5-TODO.md#L1559)
