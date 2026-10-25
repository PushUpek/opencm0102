# `006BBE40` — korekta pozycji piłki

Data: 2026-10-26. Źródło: dekompilacja (287 B).

```text
if match[0xF582] != 0: return            # posiadacz
if match[0xF57A] != 0: return            # ostatnia akcja
state_angle = i8(match[0x8EAA])
if state_angle == 0: return
if match[0x8EB2] != 0:                   # stan meczu
    match[0x8EAA] = 0; match[0x8EA9] = 0; return
if state_angle < 2:
    if state_angle >= 1:
        a = rng(state_angle^2); b = rng(2)
        if a < b: goto clamp
match[0x8EAA] -= 1
if match[0x8EA9] != 0: match[0x8EA9] -= 1
angle = i16 match[0x8ED8]
if angle < 221 or angle > 319:            # x -= 1 w przeciwnym razie
    if angle < 41 or angle > 139:         # x += 1 w przeciwnym razie
        if angle < 131 or angle > 229:    # y -= 1 w przeciwnym razie
            if not (49 < angle < 311): y += 1
        else: y -= 1
    else: x += 1
clamp:
if x < 0 or y < 0 or x > 8 or y > 11:
    006CD490(match, i8(match[0x8EAB]))
```

Port: [ball_adjust.odin](../src/sim/match/ball_adjust.odin) — `ball_adjust`,
z `action_follow` dla wyjścia poza boisko.
[check_ball_adjust](../tools/check_ball_adjust/main.odin) — **9/9**,
`make ball-adjust`.

Granice: `006CD490` jest już sportowane; RNG wstrzykiwany (bound 1 i 2).

Pokrycie callees pętli: **15/51 (29%)**.
