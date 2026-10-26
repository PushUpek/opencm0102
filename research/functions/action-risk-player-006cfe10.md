# `006CFE10` — blok ryzyka jednego zawodnika (kontuzja wstrzykiwana)

Data: 2026-10-26. Źródło: dekompilacja.

```text
risk = 4.0; class = -1
jeśli injured:
    risk = 6.0; class = injury_class
    jeśli rng(0x19) != 0: severity <<= 1
risk = action_risk_scale(energia, club+0x2D) * risk
jeśli refresh:
    f = refresh * 0.5 + 1.5; f = min(f, 3.0)
    risk *= f
```

Oryginał bierze `injured`/`class`/`refresh` z `DAT_00b63D28` i
`0062EC00/0062ED70`; w porcie są **jawnymi wejściami**, żeby arytmetyka
i kolejność RNG były testowalne bez globalnego rejestru.

Port: [action_risk_player.odin](../src/sim/match/action_risk_player.odin),
[check_action_risk_player](../tools/check_action_risk_player/main.odin) —
**6/6**, `make action-risk-player`.

Granica: sam system kontuzji (global) pozostaje poza portem; to wejście
modeluje jego wynik.
