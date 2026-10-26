# `00716630` — drabinka prób dla kandydata w komórce piłki

Data: 2026-10-26. Źródło: dekompilacja.

```text
dla code w (4, 3, 2):
    wynik = 007164B0(actor, code, candidate_pointer)
    jeśli wynik != 0: zwróć code
zwróć 0
```

`actor` to zawodnik wykonujący (`this`), `candidate_pointer` jest porównywany
z `actor+0x1A6` wewnątrz `007164B0`. Efekty gałęzi (komentarz, energia,
`006BB950`) są poza tym helperem.

Port: [step_attempts.odin](../src/sim/match/step_attempts.odin),
[check_step_attempts](../tools/check_step_attempts/main.odin) — **5/5**,
`make step-attempts`.

Granice: gałęzie sukcesu `00716630` (komentarz `0x20E2`/`0x2108`/`0x210B`,
energia, `006BB950`) nie są tu wykonywane; helper zwraca tylko numer próby.
