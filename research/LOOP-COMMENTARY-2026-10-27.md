# Ciągła integracja akcji i komentarza — 2026-10-27

Prywatny oryginał i port kończą **dwa pełne korzenie po 1584 uporządkowanych
RNG**. Ten sam proces i stan dochodzą w trzecim wywołaniu do ruchu posiadacza
`006F0CCF` po **2157 RNG**, bez różnic w całej arenie 1 MiB. Próba żąda 55
wywołań: podjęto trzy, ukończono dwa. Punkty 3–4 oraz G2/G3 pozostają otwarte.

## Dotychczasowe wejście live

`loop-choice-live-20261027` kontynuuje w prywatnym oryginale od kosztu akcji
przez dodatkowy gate i klasyfikację do rzeczywistego komunikatu `006FFAB7`:
479 uporządkowanych RNG, cała arena 1 MiB i obserwowane wartości ABI bez różnic.
Pomiar live nadal obejmuje tylko pierwsze 394 RNG; dalsza część jest prywatnym
wykonaniem z zamrożonego wejścia. Guards dla komunikatu wykrywają 101/101 mutacji.

## Nowy surowy scenariusz zatrzymanej gry

`loop-commentary-paused-v2-20261027` zawiera 192 regiony stanu i 3124 regiony
readonly: pełną kolejkę komentarzy, 677 definicji z rzeczywistymi wagami oraz
metadane rozgrywek odczytywane przez komentarz. Wszystkie dane odczytano ponownie,
sprawdzając niezmieniony PRNG. Korzeń wywołano syntetycznie z tego zrzutu;
**nie jest to nowy pomiar wejścia korzenia live**.

Wykonanie oryginalnych instrukcji w osobnym procesie jest powtarzane, a obserwacja
lokalnych wartości nie zmienia jego stanu ani losowań. Port nie dostaje wyników
helperów jako danych wejściowych.

| Odcinek | RNG | Wynik |
| --- | ---: | --- |
| Nowy zrzut, wejście do reakcji | 429 | arena i RNG zgodne |
| Nowy zrzut, prefiks dyspozytora | 691 | arena i RNG zgodne |
| Nowy zrzut, wybór kandydata | 731 | arena, RNG i lokalne wartości zgodne |
| Nowy zrzut, wynik akceptacji `006FAF21` | 751 | arena, RNG i ABI zgodne |
| Nowy zrzut, ranking `006FB4D2` | 753 | arena, RNG i ABI zgodne |
| Nowy zrzut, komunikat `006FFAB7` | 763 | arena, RNG i siedem argumentów zgodne |
| V2, powrót kolejki `006FFABC` | 765 | arena, RNG i lokalne wartości zgodne |
| V2, skutki piłki `006FFD85` | 767 | arena, RNG i lokalne wartości zgodne |
| V2, skan i powrót `006CCB60` | 770 | arena, RNG i ABI zgodne |
| V2, pełny powrót akcji i dyspozytora | 770 | arena, RNG i ABI zgodne |
| V2, pełny powrót korzenia | 800 | arena i RNG zgodne; jeden ukończony tick |
| V2, ciągłe wejście do odbioru `006F6C00` | 1281 | jeden pełny korzeń i drugi częściowy |
| V2, wybór odbiorcy `006F71E8` | 1285 | arena, RNG i ABI zgodne |
| V2, ranking i energia odbiorcy `006F7237` | 1289 | arena, RNG i ABI zgodne |
| V3, bramka sędziego `006F724E` | 1291 | arena, RNG i ABI zgodne |
| V3, dopuszczenie przeciwnika `006C8CCC` | 1295 | arena, RNG i ABI zgodne |
| V3, pełny selektor `006F72E6` | 1302 | wybrany przeciwnik, energia i ABI zgodne |
| V3, pełne ryzyko obu zawodników `006F7303` | 1308 | arena, RNG i ABI zgodne |
| V3, helper kierunku `006F7974` | 1310 | rzeczywisty wczesny powrót, brak wyniku jako wejścia |
| V3, zapis akcji przeciwnika `006F8DD1` | 1312 | arena, RNG i ABI zgodne |
| V3, kolejny komentarz `006F9152` | 1315 | rzeczywista kolejka i wariant, stan zgodny |
| V3, koniec odbioru `006F9DAD` | 1319 | przekazanie posiadania i wszystkie osiągnięte skutki |
| V3, dalszy dyspozytor `00712E20` | 1463 | pełny stan, RNG i aktualne lokalne wartości zgodne |

Pierwsze sześć porównań wykonano także na wcześniejszym zrzucie bez metadanych
rozgrywek. Zrzut V2 uzupełnia tę zależność; nie dopisuje wyników wykonania gry.

## Naprawione rozbieżności

- `006BC030`: premia 125 dotyczy odpowiedniej roli dodatkowej przy braku
  wykluczającej roli podstawowej. Skoki `006BCA33/59/77` prowadzą do innej gałęzi.
- `00713FC0`: boczne nadpisanie celu jest różne dla obu stron. Gałąź
  `00714639/3E` daje drugiej stronie `(0,0)`, potem działa korekta linii.
  Poprzedni ręczny test oczekiwał błędnego `(8,11)`; poprawiono go na podstawie
  instrukcji oraz zgodności całej areny w nowym scenariuszu.
- `00712559`: klasyfikacja pola karnego musi używać właściwego kierunku strony;
  błędna strona omijała RNG o granicy 3194400.
- Podłączono ogon wyboru sąsiada 4: odrzucone próby przechodzą do kolejnej gałęzi;
  warunek `+0x35 += 7` jest stosowany po akceptacji w rzeczywistym wykonaniu.
- Akcja `0x1F` korzysta ze wspólnej gałęzi rankingu i własnej rodziny komunikatów.
- Kolejka komentarzy korzysta z surowych danych i wspólnego PRNG; przenosi zapisy
  kolejki i oznaczenia meczu. Brakujące zależności nadal dają jawne granice.
- Po komentarzu połączono stan piłki, dodatkowy bajt, korektę stanu, kąt,
  liczniki strony i aktualizację celu. Górne nieistotne bity bajtowego argumentu
  współrzędnej nie są traktowane jako część kontraktu ABI.

## Regresje i następny odcinek

Pełna przebudowa: 217 PASS i jedno stare błędne oczekiwanie celu; po opisanej
korekcie testu jego przebudowa przechodzi. Następny pełny przebieg: **218/218 PASS**.
Raporty: `regression-loop-commentary-build-2026-10-27.json`,
`regression-loop-commentary-target-retry-2026-10-27.json`,
`regression-loop-commentary-2026-10-27.json` w `research/experiments/`.

Połączono rzeczywisty skan bez przejęcia (odwiedzony kandydat jest źródłem
`F576`, więc oryginalny helper wraca wcześnie), planowanie przybycia, powrót
`006FA250`, dyspozytora i korzenia. Oryginał wykonuje własne usuwanie listy
oraz HeapFree. Następny korzeń działa w tym samym procesie, a port zachowuje
Match_State oraz PRNG. Ranking odbiorcy wykonuje rzeczywistą zmianę energii.

Następne: `006CFCA0 → 006E9540`, selektor kolejnej akcji odbiorcy, dalsze
osiągnięte gałęzie i ciągła próba 55 ukończonych jednostek. Regresja 218/218
powyżej poprzedza nowe moduły odbioru; po ich zmianach wymaga ponowienia.
G2/G3 i punkty 3–4 nie są odebrane na podstawie tych prefiksów.

## V3 i odtwarzalność

V3 dodaje 64 surowe bajty rekordu sędziego spod `match+F5B6`: 193 mutable +
3124 readonly. Cały zrzut ponownie odczytano przy niezmienionym PRNG.
`F5B2/F5B6` są normalizowane wyłącznie dla nowych scenariuszy z tym rekordem.
Poprawiono `006CB930` w dyspozytorze: jest testem strefy końcowej, a nie połowy
boiska. Podłączono osiągniętą gałąź flag `02000000` z rzeczywistej taktyki.
Przy powrocie do dyspozytora porównywane są aktualne lokalne wartości;
wygasłe argumenty ABI poprzedniej akcji nie są przedstawiane jako aktualne.

Piąte archiwum `fixtures/loop-commentary-2026-10-27.zip`: 219 surowych plików,
28 etykiet (w tym dwa wejścia). Scenariusze nie zawierają wyników helperów
jako danych wejściowych. Guards: 60/60 dla ciągłej próby (w tym budżet wywołań,
brak słownika i zmieniona granica rzeczywiście użytego komentarza), 6/6 dla
pełnego korzenia. Self-test kolektora: 16 trafień, odłączenie i exit=0.
Czyste odtworzenie pięciu archiwów: **726/726 surowych i 361/361 plików replay
identycznych**. Zmieniony lokalny plik jest zachowywany i blokuje nadpisanie.
Pełna przebudowa: **244/244 PASS**, raport
`experiments/regression-loop-reception-2026-10-27.json`. Kolejne zmiany ścieżki
silnego zawodnika podlegają dodatkowej walidacji.

Następna granica: `00712E20`, gałąź dodatkowej punktacji silnego zawodnika.
Po jej usunięciu kontynuujemy tę samą próbę do pierwszej kolejnej granicy.

## Kolejna akcja po przejęciu — walidacja 2026-10-27

Ranking fazy 4 wykorzystuje faktyczne `pow(phase,3) * -200 → FTOL` bez
pośredniego FSTP64. Niezależny oracle: 1536 wejść (pełny signed-byte,
PC24/53/64, oba tryby CRT), 1036 obsługiwanych bez różnic, 500 jawnych
odrzuceń poza zakresem PC64 -1..4, 6/6 mutacji. Faza 4 daje -12800.

Podłączono osiągniętą gałąź silnego zawodnika i korektę wyniku -10000;
checkpoint `007130A9` jest kwalifikowany rzeczywistym wejściem do tej gałęzi,
co wykrywa osobna mutacja (61/61 guards). Wcześniejsze wywołanie tego adresu
w pierwszym korzeniu przechodzi dalej.

Nowy posiadacz wykonuje komendę `0x3D`: ranking, pominięcie selektora w fazie 4,
ryzyko, cztery RNG korekty celu, komentarz i właściwy wariant stanu piłki.
**1492 uporządkowane RNG**, cała arena oraz bieżące argumenty zgodne do
`006F5C4E`, pierwszej niebanalnej próby przechwytu przez zawodnika 21.
Zachowano diagnostyczny stop na tej granicy; nie podaje się przechwytu jako
ukończonego. Guards 104/104; piąte archiwum obecnie 236 plików / 30 etykiet,
z korpusem kosztu fazy. Czyste odtworzenie: 743 surowe i 369 replay identycznych.
Nadal jedno ukończone wywołanie i drugie częściowe z żądanych 55.

## Przechwyt, drugi pełny korzeń i trzecie wywołanie

| Scenariusz V3 | RNG | Granica | Ukończone / podjęte / żądane |
| --- | ---: | --- | --- |
| `intercept-prefix-calls55` | 1494 | `006F5E02` | 1 / 2 / 55 |
| `intercept-reject-calls55` | 1497 | `006F6028` | 1 / 2 / 55 |
| `intercept-complete-calls55` | 2047 | `006D6F70`, komunikat `21CC` | 2 / 3 / 55 |
| `carrier-route-calls55` | 2154 | `0071353C` | 2 / 3 / 55 |
| `uncontested-complete-calls55` | 2157 | `006F0CCF` | 2 / 3 / 55 |
| `uncontested-complete-calls2` | 1584 | normalny powrót `0` | 2 / 2 / 2 |

Wszystkie sześć prób: prywatny oryginał powtórzony identycznie, obserwator
lokalnych wartości nie zmienia stanu ani RNG, port zachowuje jeden Match_State.
Granice prefiksu/odrzucenia przechwytu, komentarza i routingu porównują również
osiągnięte wartości ABI. Przy ruchu i normalnym powrocie tabela ABI jest pusta;
pełna arena i uporządkowane RNG są nadal niezależnie porównane.

Port przechwytu obsługuje dopuszczenie zawodnika, rzeczywisty próg 614 / tryb 3,
wybór umiejętności i odrzucenie z aktualizacją zajętości. Następnie skan boiska
wraca do rodzica, drugi korzeń kończy się, a trzeci wykonuje rzeczywiste
`00713FC0` oczekującego odbiorcy. Zgodnie z instrukcjami timer jest tymczasowo
ustawiony na 1, potem zerowany. Po odbiorze kolejka zawodników odczytuje aktualną
akcję ponownie, tak jak oryginał przy `006BA565`.

Odbiór fazy 1 wybiera komendę `0x0D`. Brak przeciwnika prowadzi przez rzeczywisty
`set_carrier`, liczniki i kolejkę komentarza `21CC`. Kolejny dyspozytor przechodzi
przez flagę `0x20000000` (dystans 2..4.5 i premia), krótkodystansową premię
silnego zawodnika oraz odrzucenie strzału i wybór ruchu. Niewykonane gałęzie
pozostają jawnymi granicami, bez wyników helperów podanych jako wejścia.

W sondzie odkryto brak relokacji stałej nowo osiągniętego odcinka
`006F979B..006F9DB7`. Pierwsze porównanie kończyło się rozbieżnością licznika;
dodano cały zweryfikowany zakres instrukcji i powtórzono oryginał. Dopiero wyniki
po tej poprawce mają PASS i wchodzą do archiwum. Port zachowuje obliczenie x87;
nie dopasowano go do wadliwego uruchomienia sondy.

Piąte archiwum zawiera teraz 284 surowe pliki / 36 etykiet. Czyste odtworzenie
wszystkich pięciu daje **791 surowych i 393 pochodne pliki identyczne**, zachowując
odmienne pliki lokalne. Mutacje oczekiwań są wykrywane: przechwyt **108/108**,
routing **67/67**, dalszy ruch **7/7**, dwa normalnie zakończone korzenie **7/7**.
Dane nadal pochodzą z syntetycznego wywołania na zrzucie zatrzymanej gry;
zmierzony wcześniej prefiks live ma 394 RNG. Nie jest to odbiór G2/G3 ani 55 jednostek.

Po ostatnich zmianach przebudowano i wykonano **115/115 sprawdzeń PASS**:
[109 wcześniejszych odcinków](experiments/regression-loop-interception-2026-10-27.json)
i [6 nowych](experiments/regression-loop-interception-new-2026-10-27.json).
`git diff --check`, parsowanie sześciu narzędzi Python oraz tożsamość obu kopii
EXE i istniejącego zapisu gry również potwierdzone. Następny odcinek do portu:
ruch posiadacza od `006F0CCF`, przed jego kolejnym selektorem `006C87E0`.
