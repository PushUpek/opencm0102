# G2: zakończony obieg niecelnego strzału i renderer — 2026-11-08

**G2 pozostaje otwarta.** Na zapisanym `g4-live-20261108l` są teraz
**3 pełne zgodne obiegi**, zegar **242→245**, **2253 uporządkowane RNG**,
**6/6 próbek pierścienia komentarzy i pól fizycznych**. Wcześniej były dwa
pełne obiegi oraz częściowy prefiks 2237 RNG.

Dalszy fragment wchodzi w czwarty obieg: **2255 RNG wewnątrz obiegów** oraz
**3 odrębnie obliczone losowania wyświetlania między obiegami**. Porównanych
jest **7/7 rzeczywistych próbek kolejki i stanu fizycznego**. Nowa granica to
**006DF460**, przed zegarem, energią i kondycją czwartego obiegu. Nie oznacza
to czterech zakończonych obiegów ani zgodności całej końcowej areny.

## Nowe przejścia

- `00703FF7..007040B5`: korekta `match+4786`, z właściwym współczynnikiem
  zależnym od akcji, signed16 ocenami, flagą bramkarza oraz dzieleniem dla
  ujemnego marginesu / mnożeniem dla nieujemnego. Zachowane x87 PC i ftol,
  bez zaokrąglenia pośredniego do f32, z zawijaniem sumatora u32.
- Klasa 2 czystego toru: komentarz `1FBF`, warunkowe reakcje aktora oraz
  ścieżka niskiej oceny strzału. Odtworzone RNG(count²+4), pojedyncza pozycja
  listy presji, komentarz `2154`, reakcje na kopii gracza z tej listy,
  komentarze asysty i rzeczywisty `006CD490` kończący piłkę poza boiskiem.
  Lista używa skopiowanego payloadu z etapu presji, nie aktualnego rekordu
  zawodnika. Pozostałe klasy i niesportowane gałęzie zachowują jawne granice.
- Aktor `00717470`: adapter używa zapisanej daty, limitu personelu i rekordu
  staff. Gdy potrzebny jest niezapisany rejestr historii, zatrzymuje się na
  `007179E4`. Osobny skan `21A0` zatrzymuje się na `00717860`; nie jest
  traktowany jak pusty rejestr. Wspólny warunek odrzucenia `219E/21B1/21B2`
  można wykonać bez historii/daty, jeżeli wynik na pewno jest fałszywy.
- Renderer rozpoznaje `<t1>` i `<t2>` jako podstawienia drużyny, bez RNG
  trybu nazwiska. Natywne `006D8043` wybiera przeciwną drużynę dla sufiksu 2.
  Nie dodano domyślnej obsługi dowolnych nieznanych tokenów.

`006CE310` oblicza tylko lokalne wyniki punktacji/flag fikstury. Nie są one
obserwowane na obsługiwanej ścieżce niskiej oceny, więc ta ścieżka nie wymaga
podstawiania odpowiedzi tego helpera. Obie flagi wyjściowe bramkarza są zero
na obsługiwanej pierwszej odpowiedzi; inne odpowiedzi mają wcześniejsze granice.

## Porównanie z oryginałem

**24 576 przypadków** oryginalnego bloku korekty: wszystkie 256 bajtów akcji,
32 wzorce signed16, obie flagi, skrajne wartości sumatora i PC24/53/64.
**0 różnic**, identyczne dwa uruchomienia, poprawne CW/TOP x87. Generator
sprawdza wszystkie bajty rekordu zawodnika i 64 KiB meczu: zmienia się tylko
`match+4786`. Celowa mutacja oczekiwanego wyniku jest wykrywana.
[Raport](experiments/shot-outcome-intensity-2026-11-08.json).

Rozszerzony checker istniejącego natywnego korpusu aktora: **12 288 przypadków**,
w tym **8448 wywołań adaptera meczu**, **948 jawnych granic zapytania**,
**117 granic osobnego skanu** oraz **2262 niezależne od kontekstu odrzucenia**.
Sprawdza rzeczywisty zwrot/RNG z oryginału i zachowanie granicy, gdy wejście
historii jest nieznane. [Raport adaptera](experiments/shot-actor-adapter-2026-11-08.json).
Te liczby są przypadkami kontrolowanymi, nie dodatkowymi obiegami meczu.

## Odtworzone wejścia renderera

`events_eng.cfg` daje wszystkie 62 potrzebne pary kod/wariant. Każdy z **22
zapisanych surowych fragmentów tekstu** zgadza się z tym plikiem bajt w bajt.
Metryki fontu 5 (styl 0, rozmiar 18) pochodzą z trzech zachowanych kontekstów;
nakładające się metryki są identyczne. Użyto 70 zachowanych glifów. Odtworzone
metryki dają **22/22 zgodne szerokości** w niezależnym checkerze renderera.

To **pochodne wejście ze wspólnych statycznych zasobów**, nie nowy odczyt
procesu i nie surowe wejście fontu zapisane równocześnie z l. PID w kontekście
identyfikuje ślad korzystający z zasobów; pochodzenie glifów jest zapisane
osobno. Natywne szerokości służą wyłącznie do weryfikacji. Replay oblicza je
z tekstu i metryk; brak nieznanego glifu/tokenu nadal powoduje zatrzymanie.

Po trzecim obiegu port wyświetla 13 fragmentów, wykonuje 12 pomiarów nazwisk
oraz **3 rzeczywiste RNG(5)**. Kolejne wejście korzenia zgadza się z natywnym
stanem RNG i kolejką. Cały zachowany ślad ma 7 losowań renderera; dalszych
czterech jeszcze nie osiągnięto. Nie traktujemy ich jako wykonanych przez port.
[Zasoby i pochodzenie](experiments/g4-live-20261108l-formatter-context.json).

## Granica wznowienia i brakujące wejścia

`006DF460 → 006E86D0` wymaga grafu ocen zawodników/trenerów. W l oba wskazania
trenerów (`team+1B`, adresy `047668C0` i `0480ACB8`) nie mają zachowanych
110-bajtowych rekordów; brak też 34-bajtowych rekordów menedżerów (`team+1F`).
Rekordy klubów są zapisane. Globalne słowo `00DD7120` nie jest pokryte żadnym
rekordem w żadnym z pięciu zrzutów G4, także w grupach odświeżeń.

Linia poleceń wskazuje `-seed 12345`, ale adres `00DD7120` jest również
przekazywany do funkcji strumieniowych przy `0082ADE1` i `0082E7E3`. Sam PID
lub parametr startowy nie potwierdza późniejszej wartości pola po zmianie/
wczytaniu gry. Nie użyto starszego seeda ani starych rekordów trenerów jako
historycznego wejścia l. [Audyt i instrukcje](experiments/g2-g4-restart-input-audit-2026-11-08.json).

Następne natywne losowanie w śladzie to `006C5821`, ale wcześniejsze obliczenia
ocen muszą zostać odtworzone na rzeczywistym grafie wejścia. Rejestr zdarzeń,
późny kalendarz i graf kierunku pozostają niezależnymi brakami innych okien.
Pierwsza różnica starego refresh przy `00711EFC` również nadal wymaga rozwiązania.

## Regresja zapisanych okien

- `prefix3`: trzy rzeczywiste powroty, 2253 RNG, 6/6 pierścieni i pól fizycznych.
- `partial2255`: trzy powroty, rzeczywiste wejście czwartego obiegu, 2255 RNG
  korzeni oraz trzy obliczone RNG wyświetlania, 7/7 próbek, zatrzask granicy.
- Cztery mutacje wykrywane: nowy draw korzenia, ostatnia próbka fizyczna,
  oczekiwana granica i wyzerowane metryki fontu. Ostatnia zmienia obliczone
  losowania renderera, więc nie można przejść z podstawionymi pomiarami.

[Okno trzech obiegów](experiments/g4-live-20261108l-prefix3-window.json),
[źródła fragmentu](experiments/g4-live-20261108l-partial2255-window.json),
[sprawdzenie i mutacje](experiments/g4-live-20261108l-partial2255-check.json).
Narzędzie pochodnego fragmentu zachowuje teraz osobną kopię raportu źródłowego,
żeby kolejne rozszerzenie portu nie nadpisywało jego pochodzenia.

## Odtwarzanie

```bash
python3 -B tools/penalty_oracle/run_shot_outcome_intensity.py
python3 -B tools/runtime_probe/prepare_loop_formatter_assets.py g4-live-20261108l
python3 -B tools/runtime_probe/check_loop_series_capture.py g4-live-20261108l
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py g4-live-20261108l 3
python3 -B tools/runtime_probe/prepare_loop_partial_window.py g4-live-20261108l
python3 -B tools/audit/run_checks.py --only commentary_actor --only shot_outcome_intensity --only loop_g4_live_20261108l_prefix3 --only loop_g4_live_20261108l_partial2255
```

Pełny replay l kończy się nadal kodem 3 (jawna granica), a pochodne okna mają
przechodzić kodem zero. Statyczne zasoby nie oznaczają nowego live pomiaru.

## Końcowa kontrola

**469/469 core PASS**, bez pominięć, błędów kompilacji i brakujących korpusów.
[Raport pełnej regresji](experiments/regression-g2-shot-outcome-core-2026-11-08.json).
**9/9 pakietów `make check` PASS**. Składnia nowych narzędzi Python i
`git diff --check` są poprawne. Zasoby renderera przygotowują się ponownie
bajt w bajt identycznie; hashe źródeł raportów natywnych są aktualne.

Ponowne replaye innych źródeł zachowują wynik: e 1/1635, i 4/3993, m 2/2428,
n 14/11038 (pełne obiegi/dłuższy prefiks RNG). Full-regulation: 176/139199.
Refresh: 55 pełnych zgodnych obiegów i pierwsza różnica losowania 44554 przy
`00711EFC` (port 5386/native 5322). Nie rozszerzamy zgodnego okna do późniejszych
63 powrotów portu po różnicy.

Pakiet: `research/fixtures/loop-g2-shot-outcome-2026-11-08.zip`.
[Manifest, CRC i hashe członków](experiments/loop-g2-shot-outcome-archive-2026-11-08.json).
Zachowano trzy poprzednie archiwa; ich hashe są w manifeście. Nowy pakiet
zawiera źródła i wejścia nowych sprawdzeń, oryginalne źródła metryk fontu,
CFG i pochodny kontekst. Nie zawiera prywatnego EXE, wszystkich starszych
śladów źródłowych ani wszystkich korpusów całego profilu core.
