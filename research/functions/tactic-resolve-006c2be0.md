# `006C2BE0` — komórka taktyki dla zawodnika (T11)

Data: 2026-10-25. Źródło: dekompilacja + disassembly (1 016 B).

## Przebieg

```text
x = clamp(i8[match+0x8EA7], 0..8)          # local_6
y = clamp(i8[match+0x8EA8], 0..11)         # local_5
cvar9 = 0
if match[0x8EAE] != (player_side == 0):    # 0xFF daje szansę
    if player_side != match[0x8EAE] and (match[0xF57A]==0 or last_action_side != player_side):
        in_zone = player_side==0 ? (1<x<7 and 9<y<12) : (1<x<7 and -1<y<2)
        if in_zone and i8[match+0x8EA9] != -1: cvar9 = 1
side_index = player[0x27] == 1
grid = *(u32*)(match + side_index*4 + 0xF56E)
index = (x + (cvar9 + player[0x19]*2)*9)*12 + y
*x = grid[index] & 0xF ; *y = grid[index] >> 4
if role_query(player) & 0xFFFF == 1: return
```

Potem, gdy `i8[match+0x8EB1] < 1`:

- `flags = *(u32*)(match + side_index*0x18E3 + 0x9766)`;
- `0x1000` i `match[side+6]==0` → `y += side ? +1 : -1`, clamp 0..11, **oraz** clamp x 0..8;
- inaczej `0x10000` i `cvar9!=0` → `y += side ? -1 : +1`, clamp y i x;
- inaczej `0x8000` i `cvar9==0` → `y += side ? +1 : -1`, clamp y i x;
- bez korekty x **nie** jest clampowane (nibble może dać 9–15);
- `0x4000` i (`cvar9==0` lub `match[side+6]!=0`): dla strony 1
  `y = min(max(y, ball_y+2, 9), ball_y+4)` i ewentualnie 11; dla strony 0
  `y = max(min(y, ball_y-2, 2), ball_y-4)` i ewentualnie 0;
- w przeciwnym razie `y ± 2` z clampem 0..11.

Gdy `i8[match+0x8EB1] >= 1`: `cvar9==0` → `00716310`, inaczej `00716270`;
niezerowy wynik podstawia `player[0x102]/[0x103]`, inaczej ten sam odczyt
siatki; na końcu clamp x 0..8, y 0..11.

## Pomocnicze

- `00716270`: `tactic_bits & 0x20000` → 1; `role==1` → 0; `& 0x40000000` → 2;
- `00716310`: `tactic_bits & 0x80000000` → 3 (gdy rola != 1); rola 1 → 0;
  `tactic_bits & 0x80000` → 4;
- `tactic_bits` = 8 bajtów pod `match + side*0x18E3 + 0x91E2 + 0x188B + slot*8`.

## Port

[tactic_resolve.odin](../src/sim/match/tactic_resolve.odin):
`tactic_cell_resolve`, `tactic_filter_first`, `tactic_filter_second`.
[check_tactic_resolve](../tools/check_tactic_resolve/main.odin) — **11/11**,
`make tactic-resolve`.

## Granice

- brak oracle; wartości z dekompilacji + disassembly;
- wskaźniki (`match`, siatka, tabela roli, akcja) muszą być w arenie —
  inaczej `ok=false` zamiast dereferencji;
- funkcja nie jest jeszcze wołana przez dispatcher (default `00710ABD`).
