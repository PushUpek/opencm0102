# `005B73A0` — maska ról → dwa indeksy ról

Data: 2026-10-26. Źródło: dekompilacja (480 B).

```text
pierwszy (drabinka priorytetów):
    bit0 -> 1, bit1 -> 2, bit2 -> 4, bit3 -> 8,
    bit4 -> 0x10, bit5 -> 0x20, bit6 -> 0x40
    w przeciwnym razie: błąd (proces kończy się)
drugi:
    bit7 -> 0x80
    bit8 -> 0x100
    bit9 lub bit0 -> 0x200
    bit10 -> 0x400
    bit11 -> 0x800
    w przeciwnym razie: błąd
```

Port: [role_pair_indices.odin](../src/sim/match/role_pair_indices.odin),
[check_role_pair_indices](../tools/check_role_pair_indices/main.odin) —
**5/5**, `make role-pair-indices`.

Granice: ścieżki błędne oryginału kończą proces; port zwraca `ok=false`.
Uwaga: `bit0` wymusza drugi indeks `0x200` (kolejność `bit9 lub bit0`).
