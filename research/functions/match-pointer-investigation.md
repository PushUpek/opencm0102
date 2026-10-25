# Gdzie jest wskaźnik meczu? (2026-10-25)

## Ustalenia

- `DAT_00B67A34` ma **28+ xrefów** (odczyt/zapis) i w live Bolton 3' wynosi **0**;
- `FUN_0068D370` (jeden z writerów) to inicjalizacja/registry, nie mecz;
- `006B98C0` jest wołane z `006B4360`, `006B5CE0`, `0084BE20`, `006B5260`, `006B6970`, `006B55C0`;
- `006B4360(param_1)` dostaje mecz jako **argument**, nie z `DAT_00B67A34`;
- czytanie `base+0xB67A34` (podwójne bazowanie) daje niealignmentowy word i śmieci — to nie pointer.

## Wniosek

Nie znamy globalnego wskaźnika meczu. `game_mem` oparty na `0xB67A34` jest **błędny** dla tej ścieżki.

## Następny krok

- breakpoint w `006B98C0` i odczyt `param_1` (this) z rejestru ECX;
- albo skan pamięci po strukturze: `i16 clock 0..600`, `i16 period 1..4` pod `+0x8ED0`.

## Nowy trop (2026-10-25)

`005CCCD0` tworzy `DAT_00B67A50 = FUN_006b3c10(...)` i woła
`FUN_006B4360(DAT_00B67A50)`. To **nie** `00B67A34`.

Odczyt w live Bolton 3':

```text
B67A50 = 0x0576C968
+8ED0  = 28928 (śmieci)
```

Czyli albo to wrapper, albo wskaźnik jest nieaktualny dla tej ścieżki.
Nie uznaję go za zweryfikowany.
