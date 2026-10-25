# Live clock JSONL (T8, częściowy)

Data: 2026-10-25.

## Plik

[g1-stpauli-clock-trace.jsonl](../experiments/g1-stpauli-clock-trace.jsonl) —
**`cm-live-clock-v1`**, nie `cm-match-trace-v1`:

- nagłówek: EXE SHA-256, mecz, źródło `live`, wideo 10 fps;
- 13 wierszy `kind:"clock"`, minuty **33–45**, `unit = minute*11`;
- `rng`, `positions`, `event` = `null`;
- każdy wiersz ma `unported` z powodem (brak odczytu pamięci).

Walidator: `tools/check_live_clock_jsonl.py` — **PASS 13 wierszy**.

## Ograniczenie

To **nie spełnia DoD T8**: brak RNG, zdarzeń, posiadania, pozycji i
porównania z `run_match_slice`. Nie wolno używać tego pliku jako
`cm-match-trace-v1`.
