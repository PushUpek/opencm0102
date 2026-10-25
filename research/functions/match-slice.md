# Pionowy przekrój meczu — G1

Data: 2026-10-25. Kod: `src/sim/match`, narzędzia: `tools/run_match_state`,
`tools/run_match_slice`, `tools/trace/compare_trace.py`.

## Co zostało złożone

`src/sim/match` to pierwszy pakiet, który widzi **cały stan meczu** zamiast
pojedynczego helpera:

- `state.odin` — kontener CMM1, `Match_State`, `Match_Init_Report`, SHA-256
  fixture, digest stanu, walidacja PRNG;
- `scenario.odin` — adapter 1 MiB areny do zwalidowanego
  `geometry.Choice_Caller_Input`: 40 zawodników, taktyki, flagi, 216 komórek,
  dwa kluby, 96 wpisów, klasa/relacje, roster, kontekst, PRNG;
- `loop.odin` — jeden krok: `decision_choice_step` (realne 007110BB →
  006C6A30), aktualizacja RNG/ramki/posiadania, jawna granica `006CFE10`.

## Fixture

`tests/fixtures/match-snapshot-v1.json` + `build/fixtures/match-snapshot-v1.bin`
(1 049 472 B, SHA-256 `f7d0a50b…`). Źródło: case 20 korpusu seed-0
`decision-follow-seed0-pass-f178.bin`, subject 0, score 2–1, przechwycony
clock 990, period 1, precision 24.

**To nie jest migawka przed Kick Off.** To przechwycony stan przypadku decyzji
z 90. minuty. Dlatego `Match_State.clock` startuje od 0 (clock plastra),
a `captured_clock` pozostaje osobnym polem. Nie wolno ich utożsamiać.

## Wynik przebiegu

`make slice` → `build/traces/slice-v1.jsonl`,
`research/experiments/g1-slice-result.json`:

- decyzja wykonana (`decision=true`, `exit_id=0`), 56 losowań;
- posiadanie `0x20004796`, RNG `(9562822, 7950, 17) → (9562822, 7979, 17)`;
- 1 jednostka zegara, potem **jawna granica `006CFE10`**:
  „action execution and the next scheduler step are not ported”;
- ślad ma 4 wiersze: init, decision, clock, boundary; **żadnego wiersza po granicy**.

`make state` daje identyczny digest przy dwóch niezależnych wczytaniach
(`0x711c178d…`), `missing=0`.

## Czego ten przekrój nie robi

- nie uruchamia pętli `006B98C0` ani kolejki aktywnych zawodników;
- nie wykonuje akcji po wyborze (granica `006CFE10`);
- nie przechodzi okresów `006BD930`;
- nie jest śladem pełnego meczu ani minutą od kickoffu;
- nie jest porównaniem z live (T8 zablokowane — patrz
  [raport](../experiments/g1-live-blocked.json)).

## Odtworzenie

```bash
make fixture          # tylko gdy trzeba odtworzyć fixture z korpusu
make state
make slice
make trace-selftest   # 6/6 mutacji
make trace-compare
```

## Następny krok

T9: pętla `006B98C0` (zegar, kolejki, gałąź okresu), a potem T10/T11. Dopiero
wtedy `run_match_slice` może iść dalej niż jeden krok bez wymyślania stanu.
