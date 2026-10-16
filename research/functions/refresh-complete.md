# Odświeżanie roboczych floatów do oryginalnego RET

Zakres: `006EC010..006EECA9`, 34 pola `float32` `+71..+F5`,
18 bloków korekt/warunków. Granica obejmuje teraz cały oryginalny kod funkcji;
zweryfikowany zbiór wejść pozostaje ograniczonym syntetycznym fixture.
Pełny port znajduje się w `src/legacy/match/refresh_complete.odin`.

## Relacja z wybranym zawodnikiem: 006EEA76..006EEBD9

Oryginał wybiera własny klub i oblicza `alternate=(record[40+side]==0)`.
Wywołuje rzeczywisty selektor `00897590(club,alternate,0)`, a następnie czyta
wskaźnik staff wybranego rekordu `match+4796+(side*20+slot)*1BE`, offset `+69`.
Porównuje go grupą Manager_28, a w razie braku trafienia grupą Manager_1C.
Nazwy grup opisują wcześniej rozpoznany układ; ta sama funkcja obsługuje tutaj
wskaźnik zawodnika. Nie zastępujemy wskaźnika ID bazy ani etykietą społeczną.

Pierwsza grupa odejmuje `(25-signed(staff5B))*binary32(0.2)` od `+F5` i `+E1`.
Alternatywna grupa dodaje 5 do obu pól. Pierwsza ma pierwszeństwo.
Jeśli pierwsza grupa nie pasuje, oryginał ponownie wywołuje selektor przed
sprawdzeniem drugiej; port korzysta ze stabilnej migawki wejść, więc wynik jest
identyczny i nie wykonuje drugi raz czystej selekcji.

Port wymaga jawnej mapy tożsamości staff `[2][20]u32` i bajtu `record41`.
Fixture obejmuje oba boki i sloty 0..19, puste i sprzeczne relacje. Natywna
migawka po pierwszym końcowym wywołaniu selektora przechwytuje AL; checker
porównuje go z modelem. We wcześniejszym wyjściu model i fixture mają slot -1.
Relacje obejmują również inne obiekty staff z takimi samymi ID bazy, co
zabezpiecza przed utożsamianiem ID i wskaźnika.

## Końcowe ilorazy: 006EEBDA..006EECA9

Źródłem jest wskaźnik zapamiętany w oryginalnym `ESP+2C` przy `006EC3A9`.
Nie jest to automatycznie bieżący `object+1A2`. Oryginał pomija zapamiętanie
przy klasyfikacji klubu `0053B900` (ID >= clubs-2*extra_clubs); w zwykłym
przypadku pochodzi on z `004CF5F0(staff,own_club)`.
API przyjmuje jawną migawkę obecności rekordu i jego trzech signed int32.
Ogólny resolver aliasów/rodziców nie został przez ten etap domknięty.

Dla rekordu niepustego i `d=record+0C > 0` dwie uporządkowane gałęzie czytają
odpowiednio `n=record+10` i `n=record+14`. Każda pomija `n<0`.
Liczą `ratio=round_p(round_p(n*40)/d)` i stosują korektę tylko, gdy
`ratio > binary64(1.01)`, którego bity to `3FF028F5C28F5C29`.
FCOM nie zaokrągla stałej do precyzji kontrolnej PC24/53/64.

Kwota wynosi `round_p(round_p((25-signed(staff5B))*ratio)*binary32(0x3E088889))`.
Pierwsza gałąź odejmuje ją od `+E1` i zapisuje binary32; druga dodaje do już
zapisanego wyniku i ponownie zapisuje binary32. Stała mnożnika nie jest
zastępowana dokładnym ułamkiem. Oba zachowania zera ze znakiem są zachowane.
Końcowe korekty i relacje nie dodają żadnych wywołań PRNG.

## Walidacja

| Test | Przypadki | Porównania | Różnice |
| --- | ---: | ---: | ---: |
| Cztery wcześniejsze bloki relacji, izolowane | 98 304 | 3 342 336 | 0 |
| Ciągły przebieg przez cztery bloki relacji | 98 304 | 16 809 984 | 0 |
| Ciągły przebieg przez wybranego zawodnika | 98 304 | 20 250 624 | 0 |
| Końcowe ilorazy, dwa izolowane punkty końcowe | 221 184 | 7 520 256 | 0 |
| Pełny przebieg do oryginalnego RET | 98 304 | 23 986 176 | 0 |

Każdy test obejmuje x87 PC24/53/64 z nearest-even i maskowanymi wyjątkami.
Test ilorazów obejmuje signed int32 min/max, liczby wokół 2^24, niedodatnie
mianowniki, ujemne liczniki, oba zera float, staff5B=25 oraz granicę
`101*40/4000` z sąsiednimi mianownikami 3999 i 4001.
Pełny fixture zachowuje oryginalny epilog i wcześniejsze wyjścia.
Migawki zachowują wszystkie dotychczasowe punkty kontrolne; stan PRNG,
slot selektora i wszystkie 34 końcowe pola są porównywane bitowo.
Natywna migawka przy `006EC3A9` zapisuje faktyczny wskaźnik linku; na końcu
checker niezależnie porównuje jego obecność i trzy signed int32 z wejściami API.

Uruchomienia:

- `python3 tools/penalty_oracle/run_refresh_through_selected_relation.py`
- `python3 tools/penalty_oracle/run_final_balance.py`
- `python3 tools/penalty_oracle/run_refresh_complete.py`

Raporty i hashe źródeł: `research/experiments/*-result.json` o odpowiadających
nazwach. Testy wykonują oryginalny kod wyłącznie w prywatnym obrazie PE.
SHA-256 pliku gry jest sprawdzany przed i po każdym uruchomieniu.

## Granice dowodu i następne zadania

Nowe korekty przyjmują skończone floaty zero lub `2^-32 <= abs(value) <= 2^32`;
to ograniczenie dokładnego akumulatora, nie ustalenie o regułach gry.
Pozostałe wcześniejsze moduły zachowują własne jawne kontrakty.
Ciągły fixture ma current staff59=0, record41=0, zwykły klub3 i pierwszy link;
inne signed staff59 są sprawdzone w izolowanych wcześniejszych korektach.
Brak rekordu końcowego i granice obu ilorazów są sprawdzone izolowanie.
Nie deklarujemy pokrycia każdego połączenia wariantów, ogólnych rodziców/aliasów,
rzeczywistych wejść meczu ani rzeczywistej kolejności wywołań PRNG całej gry.
Warstwa 63 int16 i jej wejścia, połączenie z karą pozycyjną oraz GUI pozostają
osobnymi zadaniami. Wyjście 34 floatów jest teraz gotowym punktem ich integracji.
