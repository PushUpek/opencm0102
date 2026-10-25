# `006CD490` — następstwo wyniku akcji (G3)

Data: 2026-10-26. Źródło: dekompilacja (346 B).

```text
if match[0x8EB2] != 0: return 1
if match[0x8EAE] != -1: match[0x8EAE] = 0xFF
if match[0xF582] != 0: 006F0970(posiadacz)
x = i8(match[0x8EA7]); y = i8(match[0x8EA8])
if x in 0..8:
    if y < 0:
        param_1 == 1 -> state 4, side 0, commentary 0x1F77 (arg 0)
        else         -> state 3, side 1, commentary 0x1F75 (arg 1)
        return 1
    if y < 12: return 0
    param_1 == 1 -> state 3, side 0, commentary 0x1F75 (arg 0)
    else         -> state 4, side 1, commentary 0x1F77 (arg 1)
    return 1
state 2; side = (param_1 == 0); commentary 0x1F76 (arg = side); return 1
```

Port: [action_follow.odin](../src/sim/match/action_follow.odin),
[check_action_follow](../tools/check_action_follow/main.odin) — **9/9**,
`make action-follow`.

Granice: `006D6F70` (kolejka komentarza) jest żądaniem w wyniku, nie jest
wykonywana; `006F0970` używa sportowanego `carrier_release`.

Łańcuch `006CD770` → `006CD490` nie ma już nieportowanego sterowania;
pozostają tylko żądania komentarza i efekty keepera (`0070A910`/`0070C040`).
