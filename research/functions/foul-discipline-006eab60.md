# Funkcja dyscyplinarna 006EAB60 (T14-C)

Data: 2026-11-07. Źródło: dekompilacja `FUN_006eab60` (Ghidra, projekt
`cm.gpr`, kopia read-only) i disassembly z `objdump`. Rozmiar **572 B**.

## Wejście

Jedyny caller: `006CFD40`, wołany z `00716CCF` (ścieżka protestu po
specjalnym przyjęciu, komenda 6). Argumenty wywołania z `00716CC5`:

| argument | wartość |
|---|---|
| `this` | `match+0xF5B2` (pole +4 to token sędziego, `match+0xF5B6`) |
| `player` | zawodnik `p` |
| `&out` | adres bajtu wyniku na stosie |
| typ faulu (char) | **6** |
| flaga (char) | **0** |

Port `loop_receive_foul_warning` modeluje ten sam prefiks i kończy się
granicami `006EABFE`, `006EAC3C` i `006EACEF`, czyli wewnątrz tej funkcji.

## Semantyka

1. `severity = bounded(player[0x14])`.
2. Sędzia (`this+4`): atrybut `+0x25` daje `-2 / -1 / 0 / +1 / +2`
   dla progów `<=2, <=6, (7..12), (13..18), >=19`.
3. Typ 1/6: `severity += 4`, typ karty `= 5` (typy 2/3/4/5 dają
   `+10/+7/+100/+100` i typy `8/1/12/12`).
4. Jeśli `player[0x24] != 0`: `bounded(referee[0x24]) != 0` → `out=9`
   (ostrzeżenie) i wyjście.
5. Gałąź żółta: `bounded(15)`; gdy `severity <= roll+7`, albo od razu
   dla typu 1: `yellow = bounded(3*player[0x24]+5)`.
   - `severity > yellow+2` → **kartka**: ocena `+= delta`, licznik
     `player[0x24]`, `out = 2` (pierwsza) / `3` (druga), typ karty do
     `player[0x25]` albo `player[0x26]`.
   - w przeciwnym razie `out = 9`.
6. Gałąź poważna (`severity > roll+7`, tylko typ != 1): ocena `-= 1000`,
   `out = 4`, ten sam zapis licznika/karty.

## Wartość oceny za kartkę

Disassembly `006EACEF..006EAD32`:

```
movl (%edi),%eax              ; baza meczu
flds 0x968e70                 ; 1.0
ecx = (short)*(eax+0x8ED0)    ; zegar
edx = ecx / 11                ; magia 0x2E8BA2E9
if (short)edx > 45:
    fild edx; fdivrs 0x96d64c ; 45.0 / minuta
fmuls 0x96d648                ; * -225.0
call 0x945640                 ; __ftol (obcięcie)
addw %ax, player[0x35]
```

Stałe z obrazu: `0x968E70 = 1.0f`, `0x96D648 = -225.0f`,
`0x96D64C = 45.0f`. Czyli:

- minuta `<= 45`: `delta = -225`;
- minuta `> 45`: `delta = trunc(-225 * 45 / minuta)`.

## Kody wyniku i dalsza ścieżka

Caller `00716CD4` czyta `out` i skacze przez tabelę `0x716DF0`:

| `out` | znaczenie | cel | komentarz |
|---|---|---|---|
| 2 | pierwsza żółta | `006CF5` | `0x1FF9` |
| 3 | druga żółta | `006CEE` | `0x1FF7` |
| 4 | poważny faul | `006CFC` | `0x1FF8` |
| 5–8 | — | `006DD2` | — |
| 9 | ostrzeżenie | `006D03` | — |

Port musi więc po zapisach karty przejść do tej samej gałęzi komentarza,
a nie zatrzymać się na `006EACEF`.

## Czego brakuje przed portem

- Oracle: wywołać `006EAB60` z oryginalnego obrazu na jawnych przypadkach
  (typ 6, sędzia 0..20, licznik kart 0/1/2, zegar <45/45/>45), porównać
  zapisy `+0x24/+0x25/+0x26/+0x35` i `out` z implementacją Odina.
- Po oracle’u: zamiana trzech granic na pełną ścieżkę i komentarz callera.
