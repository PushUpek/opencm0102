# DCP2 — binarny oracle ciągłego dispatchera do 00711A87

2026-10-21. To format kontrolowanego oracle, osobny od wersji JSON tracerów
live. Nie oznacza rozszerzenia rejestratora działającego meczu.

Nagłówek little-endian: cztery u32 — magic `0x32504344` (DCP2), liczba
przypadków 576, rozmiar ramki 768 i rozmiar zdarzenia RNG 44. Starsze tryby
DCP1 (`0x31504344`, 432 przypadki) nadal obsługuje ten sam checker.

Rekord DCP2 zachowuje kolejność pól DCP1 trybu distance:

1. Osiem u32: indeks, ID fixture, PC24/53/64, rozmiar areny 1 MiB,
   token wejściowego cache i trzy słowa wejściowego PRNG.
2. Surowa arena wejść 1 MiB oraz ramka wejściowa 768 bajtów.
3. Czternaście u32 wyników wcześniejszego kontraktu, ramka wynikowa,
   dwa payloady po 446 bajtów, 40 wynikowych zawodników po 446 bajtów
   i dwa u32 tożsamości cache bramkarzy.
4. Nowa metryka granicy — osiem u32, opisana poniżej.
5. Tyle zdarzeń RNG po 44 bajty, ile wskazuje wynikowy licznik.

Nowe osiem słów, z offsetami względem początku metryki:

| Offset | Pole |
| --- | --- |
| +00 | Adres wyjścia: `00711A87` albo `007139CB` |
| +04 | Signed delta ESP: 0 albo −4 |
| +08 | Pozostawiony argument: 0 albo 1 |
| +0C | Liczba wywołań `006D42A0` (0/1) |
| +10 | Liczba nowego wywołania `006CE310` (0/1) |
| +14 | Pełny bazowy EBX oryginału |
| +18 | Maska gwarantowanych bitów EBX (`FF` albo `FFFFFFFF`) |
| +1C | Potwierdzona próba zmiany scratch i pomiaru ESP (1) |

EBX jest zapisywany w całości jako obserwacja oryginału; Odin jest zobowiązany
odtworzyć tylko bity maski. Pełny wynik wymagany jest po losowaniu zegara,
a BL zawsze. Maskę wyznacza port z własnego przebiegu, nie kopiuje jej ze
śladu. Adres wyjścia i signed delta są sprawdzane niezależnie od ramki.

RNG zachowuje stary układ 11 słów: site, depth, candidate, signed bound,
signed result, trzy słowa stanu przed i trzy stanu po. Strumień obejmuje
cały odcinek od `007110BB`, bez resetowania lub rozdzielania na bloki.

Wskaźniki listy w ramce oraz cache są normalizowane według wcześniejszego
kontraktu; slot adresu powrotu ramki jest reprezentowany zerami. Pozostałe
porównywane bajty ramki i zawodników są zachowane. Źródła globali modułu
oraz reguły adaptera fixture są jawnie przypisane w źródłach i manifestach;
format nie jest przenośnym, kompletnym zapisem stanu całego meczu.

Checker wymaga poprawnej wersji i rozmiarów, pełnego rekordu oraz zależności
w surowej arenie. Brak wymaganego kalendarza, rekordu źródłowego lub końca
śladu jest błędem. Nieznany format nie jest interpretowany jako starszy.

[Port, pokrycie i ograniczenia](../functions/decision-late-step.md).
