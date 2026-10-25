# Łańcuch akcji i drugi word roli

Data: 2026-10-26.

## `006C38F0` — drugi word roli

Ten sam odczyt co `006C38C0`, ale z tabel pod `match+0x8EC4`/`+0x8EC8`:

```text
slot = i8(player+0x19); side = i8(player+0x27)
if slot not in 0..10: return 0
table = *(u32*)(match + side*4 + 0x8EC4)
return u16[table + slot*2]
```

Port: `role_query_secondary` w [role.odin](../src/sim/match/role.odin).

## Test łańcucha `006CD770` → `006CD490`

[check_action_chain](../tools/check_action_chain/main.odin) — **5/5**:

1. posiadanie ustawione → `action_result` zwalnia je i kończy na granicy
   `0x006CD490`; `action_follow` przy cellu w zakresie zwraca `0`
   i czyści stronę;
2. piłka na `y = -1` → `action_follow` ustawia **stan 4**, stronę 0
   i komentarz `0x1F77`;
3. niezerowy stan → `action_result` kończy wcześnie, `action_follow`
   zwraca `1` bez zmian;
4. `x` poza lane'ami → `action_result` wymusza `x = 9`, `action_follow`
   ustawia **stan 2**, stronę 1 i `0x1F76`;
5. `role_query_secondary` czyta `0xBEEF` z tabeli `+0x8EC4`.

To jest ciągłość **na poziomie jednostki** (posiadanie + przejścia stanów),
nie jeszcze 5 minut C9 — brakuje pętli i kolejki akcji.
