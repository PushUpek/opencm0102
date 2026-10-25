# `006BCE20` — kwalifikacja kandydata w `007103E0`

Data: 2026-10-26. Źródło: dekompilacja (95 B) + `006F4600` (66 B).

```text
if player == NULL: 0
if player[0x102] == x and player[0x103] == y: 0
if i8(player[0x2B]) >= 2: 0
if player == match[0xF582] (posiadacz): 0
if player == match[0xF57A] (ostatnia akcja): 0
if 006F4600(player) == 0: 0
if match[0x8EB2] != 0: 0
return 1
```

`006F4600`:

```text
side = i8(player[0x27]); slot = i8(player[0x19])
bits = byte[match + side*0x18E3 + 0x91E2 + 0x5B4 + slot]   # 005B57C0
return (bits & 2) == 0 ? player[0x108] : player[0x10A]
```

Port: [candidate_gate.odin](../src/sim/match/candidate_gate.odin),
[check_candidate_gate](../tools/check_candidate_gate/main.odin) — **8/8**,
`make candidate-gate`.

## Poprawka konwencji wskaźników

`match+0xF582` i `match+0xF57A` to **wskaźniki gry** (`FIXTURE_BASE`), nie
offsety. Poprawiono `commentary_gate` w [player_lookup.odin](../src/sim/match/player_lookup.odin)
(przedtem traktował posiadanie jak offset areny) oraz checker
`check_player_lookup` — nadal **20/20**. Własne sloty portu (`match+0x4761`)
pozostają offsetami, zgodnie z `commentary_slot_write`.
