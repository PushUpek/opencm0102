# G2 — pełny własny mecz, 2026-11-18

**G2 domknięta dla zapisanego przebiegu `g2-publication-20261118a`.**
Własny port138 odtwarza Friendly1.FC Köln–Manchester United0:3 z11Aug2001
od zatrzymanego Kick Off przez przerwę i publikację do końcowego powrotu.
To odbiór tego scenariusza, nie wszystkich możliwych meczów ani całego etapu5/G4.

| Porównanie z oryginałem | Wynik |
|---|---|
| Pełne wywołania pętli |739/739|
| Przerwa |root366,status4,clock495,period990|
| Koniec |root738,status2,clock1027,period0|
| Wynik |0:3|
| Losowania wewnątrz pętli |575609, kolejność/stan/granica/PC zgodne|
| Losowania wywołującego |80, te same kroki/stan/granica/PC;281 zapytań renderera|
| Pełne rekordy zawodników |1478 próbek40×446B,0 różnic|
| Kolejka i fizyka |1478/1478 próbek zgodnych|
| Końcowa arena adaptera |1048576B,0 różnic, bez masek|
| Końcowy rejestr zdarzeń |zgodny;222→228 wpisów|
| Powtórka |dwa pełne uruchomienia z identycznym wyjściem|
| Kontrole negatywne |4 celowe uszkodzenia wykryte|

Pełna regresja: **560 PASS /7 KNOWN-RED /0 FAIL**,9 pakietów Odin PASS.
Wpis `loop_g2_publication_20261118a_publication138_full_match` ma oddzielny
korpus i oczekiwanie `full_arena=true`. Starsze136/152,137/570 i17a/787
pozostają osobnymi kontrolami. Brakującej publikacji17a nie uzupełniamy.

## Co umożliwiło końcowy powrót

Capability137 dodała kontynuacje do570 kroków, opisane w
[poprzednim raporcie](LOOP-G2-MATCH-FOLLOW-2026-11-18.md). Capability138 dodaje:

1. Koszt ruchu006F3D14..43 liczy dystans z pozycji odczytanej po reakcjach.
   Reakcje mogą ponownie przesunąć tego samego gracza. Poprzedni adapter
   używał wcześniejszego celu, co rozchodziło energię graczy18/27 w kroku570.
2. Zakończenie004B0700/006BE120 wynika z surowego LGE1: brak specjalnych ID
   i niespełniony wariant kind2. Nie podajemy gotowej kwalifikacji z natywu.
3. PUB2 wnosi surowy B67DC8, pusty nagłówek listy, limity klasyfikacji i sesję
   człowieka z tego samego zatrzymanego wejścia.00896290 oblicza kontrolę
   człowieka, a006D1CC0 wywołuje zweryfikowane modele publikacji zawodników,
   menedżerów i klubów. Każdy model ma196608 przypadków oryginału bez różnic.
4. Gałąź skargi po zmianie odtwarza wcześniejsze losowania przed testami cech.
   Wszystkie31 rekordów tej kadry mają oba warunki emisji powiadomień fałszywe;
   przypadek emitujący lub niepusta lista zachowuje jawną granicę.
5. Club+69 jest wskaźnikiem stadionu. Normalizujemy go w tej samej przestrzeni
   co fixture+18 i weryfikujemy równość na surowych wejściach. To usuwa błąd
   jednego punktu końcowej oceny klubu; nie dostarcza gotowego wyniku.
6. Bezpośredni004CF5A0 jest tylko odczytem. Syntetyczny ślad jego wywołania
   w138 trafia do `Match_State.loop_link_trace`, poza arenę natywnych danych.
   Starsze capability zachowują poprzednią reprezentację FF818..FF823.
   Żaden bajt końcowej areny nie jest wyłączony z porównania; mutacja FF818
   w oczekiwaniu zostaje wykryta tak samo jak zmiana oceny klubu.

Przy FT nie ma zwykłego przebiegu kondycji/energii: checker wymaga obu liczników0
zamiast wymagania liczby aktywnych graczy dla końcowego powrotu. Status2 i okres0
są niezależnie porównane z zapisem i wykazane w raporcie.

## Końcowy stan i rozdzielenie wejścia od oczekiwania

`prepare_publication_follow_context.py` czyta wyłącznie surowe wejście i jego
manifesty. Nie czyta końcowego zrzutu. Nie przekazuje ocen, gałęzi, wykonawców,
wyników helperów ani losowań oryginału. Fixture40=1 wyklucza odczyt B74318;
wartość tego nieprzechwyconego globalu nie jest zgadywana.

Oddzielny `prepare_match_terminal_expectation.py` przygotowuje **wyłącznie
oczekiwanie checkera**. Całe64KiB struktury meczu normalizuje według jawnych
pól wskaźnikowych. Identyczność tej normalizacji sprawdza najpierw na wejściu.
Osiągnięty dodatkowy slot40 kolejki8F7E+4*index także jest typowany jako wskaźnik;
jego niezainicjalizowane bajty na wejściu pozostają niezmienione.

Kolektor ponownie odczytał wszystkie541 mutowalne rekordy i3311 rekordów
readonly. Poza strukturą meczu zmieniły się wyłącznie skalarne fixture43..46
(trzy aliasy) i bajty kolejki komentarza (dwa bloki). Generator stosuje wszystkie
te rzeczywiste zmiany do znormalizowanego wejścia i odrzuca nowy, nieznany typ
zmienionego rekordu.3311 rekordów readonly jest niezmienionych. Listę publikacji
porównujemy z osobnym pakietem końcowym; tutaj pozostaje pusta.

Arena1MiB jest przestrzenią adaptera obejmującą64KiB oryginalnego meczu,
przechwycone rekordy oraz niezmienny kontekst. Nie oznacza1MiB ciągłej pamięci
oryginalnego procesu. Porównanie obejmuje każdy bajt tej areny. Końcowa arena
i rejestr są odczytywane przez checker dopiero do porównania po wykonaniu;
nie sterują symulacją. Osobny comparator sprawdza wszystkie rekordy40×446B
na każdym wejściu i wyjściu, z jawną normalizacją typowanych wskaźników.

## Granice odbioru

Obsługiwany przypadek to zwykły mecz towarzyski, nienarodowe kluby, etap1,
fixture40=1, przechwycona kontrola człowieka i nieemitujące cechy powiadomień.
Pozostałe warianty zachowują granice zamiast przyjmować brakujące dane.
Nie jest to walidacja dogrywki, serii karnych, wszystkich lig ani aktualizacji dnia.
G4 i pełne M10 wymagają osobnego zestawu pełnych meczów/scenariuszy.

Surowe nagranie739 kroków pozostaje w niezmienionym archiwum31. Archiwum32
zachowuje stan137/570 i osobny historyczny prototyp. Źródła138, końcowe wejścia,
pełne porównanie, mutacje i raport regresji mają osobny zestaw dowodów.
Oryginalny i uruchamiany EXE mają nadal SHA
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
