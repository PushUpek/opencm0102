# `00716450` — skalowanie energii z podłogą i sufitem

Data: 2026-10-26. Źródło: dekompilacja (93 B, bez callees).

```text
energia *= factor
podłoga = (25 - i8[club+0x5D]) * 2.0
jeśli energia <= podłoga: energia = podłoga
jeśli energia > 100.0: energia = 100.0
```

Port: [scale_energy.odin](../src/sim/match/scale_energy.odin),
[check_scale_energy](../tools/check_scale_energy/main.odin) — **5/5**,
`make scale-energy`.

Uwaga: to ten sam fragment co w prefiksie `006F4AA0` (`×0.85` jest jednym
z wywołań), ale funkcja jest osobna i wołana z `00716630`.
