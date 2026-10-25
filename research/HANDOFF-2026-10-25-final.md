# Handoff — 2026-10-25 (G1–G3)

## G1

- 13 kolejnych minut **33–45** z wideo 10 fps: [trace](experiments/g1-stpauli-clock-trace.json),
  [JSONL](experiments/g1-stpauli-clock-trace.jsonl), [montaż](experiments/g1-stpauli/clocks-33-45.png).
- T8 **partial**: brak RNG/possession/positions i porównania z `run_match_slice`.
- Próby pamięci: `00B67A34`=0, `00B67A50` odrzucony, skan kandydatów fałszywy,
  `winedbg --gdb` wisi. Patrz `experiments/g2-debugger-attempt-2026-10-25.json`.

## G2

Gotowe i przetestowane:
`loop_control` 3/3, dispatcher 2–8 + default + router 9/9, `ball_cell` 4/4,
`tactic_cell` 3/3, `tactic_side` 7/7, `tactic_lookup` 2/2,
`boundary_reaction` 4/4, `selection_trigger` 5/5, `boundary_event` 5/5.

Otwarte: pełne `006FA250` (commentary `0x1F78`, `006BB9A0`), `006BD930`
(12 KB), pełny default `00710ABD`.

## G3

Gotowe: tabele z EXE, `table_distance` 4/4, `path_distance` 5/5,
`choice_angle` 4/4, `pass_target` 8/8, `pass_validity` 5/5, `accept_ball` 6/6.

Otwarte: pierwsza klasa akcji end-to-end, posiadanie/kolejka/5 min ciągłe.

## Następny krok

1. lldb/patcher na `006B98C0` → `this` i RNG, albo
2. dalszy port `006FA250`/`006BD930`.
