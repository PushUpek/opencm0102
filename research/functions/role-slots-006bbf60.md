# `006BBF60` — odświeżenie slotów ról (+ `005B5910`)

Data: 2026-10-26. Źródło: dekompilacja (198 B + 70 B).

```text
dla side 0..1:
  this = match + side*0x18E3 + 0x91E2
  slot bytes: match+0x47AF + (side*20 + index)*0x1BE  (strona 1 startuje 0x6A87)
  dla index 0..19:
    jeśli slot >= 0:
       bits = u8[this + slot + 0x5B4]           # 005B57C0
       jeśli bits & 0x10 oraz bits & 0x04:
           found = 006D4330(match, side, index) # wstrzykiwane
           źródło = match + (found + (side==0 ? 20 : 0))*0x1BE + 0x47FF
           u32[this + slot*4 + 0x5BF] = u32[źródło]
           u32[this + 0x187F] = 0
```

`005B5910` ustawia slot z adresu źródłowego albo `0xFFFFFFFF` i czyści
`+0x187F`.

Port: [role_slots.odin](../src/sim/match/role_slots.odin) —
`refresh_role_slots` (resolver wstrzykiwany), `refresh_role_slots_auto`
(rezolwer `006D4330`), `set_role_slot`;
[check_role_slots](../tools/check_role_slots/main.odin) — **4/4**,
`make role-slots`.

Granica: pierwszy wariant przyjmuje `006D4330` jako callback; wariant
`_auto` używa sportowanego `find_role_match` z tabelą dystansu (test w
`check_role_slots`).
