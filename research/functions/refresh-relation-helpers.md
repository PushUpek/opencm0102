# Predykaty relacji zawodnika

Oryginał: `cm0102.exe`, SHA-256 zgodny z raportem eksperymentu.
Wszystkie cztery funkcje wykonują porównanie wskaźników, bez odczytu ID celu.
`staff+0x65` wskazuje rekord relacji. Każda grupa ma trzy wskaźniki.

| Funkcja | Kolejność argumentów | Offsety w rekordzie relacji |
| --- | --- | --- |
| `0x00547D60` | staff, klub | `+04`, `+08`, `+0C` |
| `0x00547D30` | staff, klub | `+10`, `+14`, `+18` |
| `0x00547810` | menedżer, staff | `+1C`, `+20`, `+24` |
| `0x00547840` | menedżer, staff | `+28`, `+2C`, `+30` |

Wynik wynosi 1, gdy staff, rekord relacji i cel są niepuste oraz przynajmniej
jedna pozycja wybranej grupy jest identycznym wskaźnikiem. W pozostałych
przypadkach wynosi 0. Port używa tokenów tożsamości `u32` z zerem jako null;
nie jest to deklaracja fizycznego układu rekordów ani użycie ID bazy gry.
Nazwy grup odnoszą się do offsetów, bez przypisywania im niepotwierdzonych etykiet.

## Walidacja

`python3 tools/penalty_oracle/run_relation_helpers.py` buduje prywatny obraz PE,
wywołuje rzeczywiste cztery funkcje i porównuje wyniki z portem Odin.
98 304 konfiguracje / 393 216 porównań / zero różnic.
Sprawdzono wszystkie 4096 masek trafień w dwunastu miejscach, osiem wariantów
obejmujących null staff/rekord i puste lub inne wskaźniki w pozostałych miejscach,
a także trzy cele: null i dwa różne obiekty z takim samym ID. Są także duplikaty
trafień i trafienia w innych grupach. Oryginalny plik gry pozostaje niezmieniony.
Raport: `research/experiments/relation-helpers-result.json`.

To raport walidacji funkcji pomocniczych. Późniejsze połączenie ich z korektami
i pełnym odświeżaniem do `0x006EECA9` opisano w
[raporcie pełnego przebiegu](refresh-complete.md).
