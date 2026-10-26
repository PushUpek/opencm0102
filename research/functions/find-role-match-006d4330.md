# `006D4330` — dopasowanie zawodnika po rolach

Data: 2026-10-26. Źródło: dekompilacja (1 006 B).

```text
jeśli źródło aktywne i role&1 == 0:
    skanuj PRZECIWNĄ stronę (0x4796 / 0x6A6E):
        dopóki kandydat niekompatybilny; pierwszy kompatybilny -> jego indeks
    jeśli wszystkie 20 niekompatybilne:
        005B73A0(rola źródła) -> (pierwszy, drugi)
        mapowania źródła:   2->0, 4->1, 8->2, 0x10->3, 0x20->4, 0x40->5
                            0x200->4, 0x80->1, 0x100->3, 0x400->5, 0x800->7
        skan ponownie (aktywni, role&1 == 0):
            mapowania kandydata: 2->6, 4->5, 8->4, 0x10->3, 0x20->2, 0x40->1
                                 0x200->4, 0x80->7, 0x100->5, 0x400->3, 0x800->1
            d1 = |drugi - drugi_kand|, d2 = |pierwszy - pierwszy_kand|
            w zakresie -> tabela[d2*9+d1], inaczej 1000.0
            wybierz minimum; zwróć indeks
zwróć -1
```

Kompatybilność (negacja zbioru niezgodności): `slot < 0`;
`(0x02|0x04)->0x40`; `0x08->0x20`; `0x10->0x10`; `0x20->0x08`;
`0x40->0x04|0x02`; oraz pięć par `0x80->0x800`, `0x100->0x400`,
`0x200->0x200`, `0x400->0x100`, `0x800->0x80` połączonych **AND**
(niezgodność tylko gdy wszystkie pięć par „nie obie”).

Port: [find_role_match.odin](../src/sim/match/find_role_match.odin),
[check_find_role_match](../tools/check_find_role_match/main.odin) —
**6/6**, `make find-role-match`.

Granice: brak (poza tabelą dystansu przekazywaną jawnie).
