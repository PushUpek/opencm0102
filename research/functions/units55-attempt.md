# 55 jednostek — próba na obecnym porcie (G2/T9)

Data: 2026-10-26. Narzędzie: `tools/run_units_55`
([main.odin](../tools/run_units_55/main.odin)), `make units55`.

```text
fixture: build/fixtures/match-snapshot-v1.bin
55 × match_step:
    clock 0 -> 55
    każda jednostka: advanced=true, boundary=0x006CFE10
    reason: "action execution and the next scheduler step are not ported"
```

Raport: [units55-attempt-2026-10-26.json](../experiments/units55-attempt-2026-10-26.json),
pełny ślad: [units55-trace-2026-10-26.json](../experiments/units55-trace-2026-10-26.json).

**Wniosek:** pętla i łańcuch decyzyjny działają przez 55 jednostek i zegar
rośnie 0→55, ale **każda** jednostka zatrzymuje się na wykonaniu akcji
(`006CFE10`), więc posiadanie i kolejki się nie rozwijają — brama G2 nadal
otwarta. To dokładnie ten bloker, który trzeba sportować dalej
(`cm_action_entry`, 2 624 B, zależny od `DAT_00b63d28` i systemu kontuzji).
