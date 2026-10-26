# `00716630` — wpis kolejki akcji (`+0xB1`)

Data: 2026-10-26. Źródło: dekompilacja.

```text
lista: match+0xB1, wpis 0x0B bajtów:
    +0: wskaźnik aktora (4)
    +4: wskaźnik kandydata (4)
    +8: delta
    +9: stan
    +10: flaga
licznik: match+0x1A3

jeśli aktor już jest na liście: +8 += delta
inaczej: dopisz na końcu (aktor, kandydat, delta, stan, flaga), licznik += 1
```

Port: [queue_action_entry.odin](../src/sim/match/queue_action_entry.odin),
[check_queue_entry](../tools/check_queue_entry/main.odin) — **4/4**,
`make queue-entry`.

Granica: `006CFC60` (action direction prefix) wylicza `delta`/stan/flagę —
w porcie są **wejściami**; sama funkcja kolejki jest sportowana.
