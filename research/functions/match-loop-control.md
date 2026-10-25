# Szkielet pętli `006B98C0` (T9)

Data: 2026-10-25. Źródło: `clock.odin` + `period.odin` + `advance_clock`.

## Zakres

`loop_control` wykonuje ticki zegara i przejścia okresów:

- 12 ticków od `sub=-1` → 12 ticków, **11 jednostek**, 11 wywołań okresu;
- 55 ticków → **54 jednostki**;
- full-time (period 990, clock 990) → stop po 1 ticku, period 0.

To **szkielet sterowania**, nie pełna pętla: dispatch, ciało kolejki i
`006CE460` są jawnymi granicami. Nie ma 55 akcji ani posiadania.

Test: `tools/check_loop_control` — **3/3**.

## Granice

- Brak oracle; to arytmetyka zegara/okresów.
- G2 wymaga jeszcze dispatchu bez stubów i `006CE460`.
