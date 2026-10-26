# `emit_action` — kompozycja akcji `00716630`

Data: 2026-10-26.

```text
resolve_cell_attempt(actor, candidate, record+0x1A)
  -> final_commentary(kod, stan, param)
  -> jeśli 006CFC60 się powiodło: queue_action_entry(aktor, kandydat, stan,
                                                    delta, flaga)
```

Port: [emit_action.odin](../src/sim/match/emit_action.odin),
[check_emit_action](../tools/check_emit_action/main.odin) — **4/4**,
`make emit-action`.

Granice: `006BB950` (skalowanie strony) i `006CFC60` (delta/flaga) są
raportowane/wejściowe; kolejka i komentarz są sportowane.
