# G2: wybór celu i renderer w nowym pomiarze

Nowy korpus `gates-live-20261107-refresh` przechodzi **55 obiegów od kickoffu**,
zegar **0 → 93**, **44 000 uporządkowanych losowań**, **110/110 próbek
pierścienia** oraz **110/110 próbek stanu**. Próbka stanu dodatkowo sprawdza
40 bajtów `player+10A` i 216 liczników komórek boiska. Osobny test
`loop_refresh_prefix55_20261107` kończy się kodem 0.
[Pochodzenie okna](experiments/gates-live-20261107-refresh-prefix55-window.json).

To przedrostek rzeczywiście zapisanych powrotów. Zachowuje początkową arenę,
ale nie ma końcowej areny ani końcowego rejestru dla tego krótszego okna;
checker wypisuje `full_arena=false`. Nie jest to odbiór G2. Nie dodawać tych
55 obiegów do 176 z innego meczu `full-regulation`.

## Przeniesione instrukcje i poprawki

- `00713989`: `RNG(10)`, test `006CB9B0` i rzeczywisty wybór między stanem 9
  z `006FA490` a dryblingiem `0070EC80` ze stanem 16. Jawne checkpointy
  wcześniejszych korpusów pozostają zachowane.
- `006FA490..006FAB59`: wspólny wybór komendy i celu dla boków boiska,
  obu połówek, faz 4/255, flag kierunku i wariantu midpoint. Port korzysta
  z oryginalnej tabeli odległości i zapisuje rzeczywistą kolejność RNG.
  **331 776 przypadków / 1 028 808 losowań / zero różnic** z oryginalnym x86,
  z identycznym powtórzeniem i wykrytą mutacją wyniku.
  [Raport](experiments/selection-action-target-2026-11-07.json).
  Ten test używa jawnie zadanych losowań i zatrzymuje x86 przed akceptacją
  akcji. Nie przedstawia syntetycznych przypadków jako pomiaru live.
- W selektorze odbiorcy kontekst 21 zachowuje domyślne `ahead=1` z
  `006C880D`, także gdy istnieje źródło. `006C8CEF` pomija jego przeliczenie.
  Poprzednie `ahead=0` ustawiało błędną flagę i dawało 5970 zamiast 2470
  dla RNG `006C96BC` w obiegu 25. Gałąź bramkarza `006C8B70` korzysta
  z tego samego wzoru niezależnie od obecności źródła.
- `006F9261`: brak protestu przechodzi do wspólnych premii. Protest jest
  wymagany dopiero przy fladze kierunku oraz polu karnym źródła albo fladze
  selektora. Zakończenie oceny bramkarza powyżej 375 zachowuje pełną ocenę
  do późniejszej kontynuacji; sam zapis flagi nie zatrzymuje wykonania.
- Komentarz zejścia w lewą stronę `1F52` przechodzi do istniejącego wspólnego
  ogona, zgodnie z `006F3780 → 006F3A67`.

## Renderer i dodatkowe pomiary stanu

`capture_loop_formatter_context.py` odczytał z tego samego izolowanego PID
332 szablony i 64 metryki znaków fontu 5. Definicje zgadzają się z zapisanym
wejściem; wszystkie odczyty powtórzono. Dane są niezmiennymi wejściami
renderera odczytanymi po rejestracji, nie późniejszym stanem meczu.
[Kontekst](experiments/gates-live-20261107-refresh-formatter-context.json).

Wszystkie **105 zapisanych szerokości** odtworzono z tych metryk; wszystkie
105 pozycji tokenów i 30 losowań nazwy mają zgodny kontekst. Porównanie
obejmuje także zmiany pierścienia bez RNG. Początkowy komentarz `<t> Kick Off`
nie wywołuje losowania trybu nazwy gracza: `006D8034` rozwija nazwę drużyny.
Po dodaniu tego tokena pierwszy obieg i wejście drugiego mają zgodny pierścień.

Format serii `0x34533247` rozszerza istniejący format z budżetem w nagłówku
o obserwacje `p10a` i `cellcounts`. Odczytuje je wyłącznie checker; silnik nie
używa ich do obliczania wyników. Starsze formaty pozostają obsługiwane.
Stary `full-regulation` nadal potwierdza **176 obiegów / 139 199 RNG /
353/353 próbek pierścienia**, a teraz również **353 próbek tych dodatkowych
pól stanu**, bez różnic. Nadal kończy się na `006EECB0` bez pełnego kontekstu.

## Pierwsza pozostała różnica

Pełny replay nowego śladu dochodzi do powrotu obiegu 63, gdzie różni się
posiadacz. Nie należy uznawać 63 obiegów za zgodne: pierwsza rozbieżność
jest wcześniej, w **obiegu 55**, przy **losowaniu 44 554** na `00711EFC`.
Stan RNG jest wtedy identyczny, ale zakres wynosi **5386 w porcie / 5322
w x86**. To `frame+30 + 2000`, czyli wynik decyzji **3386 / 3322**.
[Pełne porównanie](experiments/gates-live-20261107-refresh-gate-check.json).

Następny krok: porównać wynik `choice_caller` i współczynnik ciśnienia/korytarza
przed zapisem `frame+30`, następnie jego późniejsze korekty. Różnica może też
pochodzić z wcześniejszej zmiany kondycji lub aktywności uczestnika; zgodne
`p10a` i liczniki komórek nie sprawdzają wszystkich pól zawodnika. Nie
zastępować wyliczanego zakresu wartością 5322 z pomiaru.

Ciągłe potwierdzenie pełnego refreshu po zmianie `+17`, dalsza część meczu,
końcowa arena/rejestr/status i publikacja `006D26B0` nadal wymagają odbioru.

## Regresja i zachowane wejścia

`make check` przechodzi dla wszystkich dziewięciu pakietów. Pełny profil
core: **457/457 PASS**, bez brakujących korpusów ani błędów budowania.
[Raport regresji](experiments/regression-g2-selection-core-2026-11-07.json).
Ponowne porównania wcześniejszych okien potwierdzają `20261106j`:
55/55 obiegów, 42 364 RNG i 110/110 próbek pierścienia; `halftime-edge`:
2/2 obiegi, 927 RNG i 4/4 próbki, z poprawnym statusem przerwy 4.

[Archiwum wejść](fixtures/loop-selection-prefix55-2026-11-07.zip) zawiera
nowy korpus wyboru celu, komplet wejść replayu 55 obiegów i raporty.
[Manifest](experiments/loop-selection-prefix55-archive-2026-11-07.json)
zapisuje SHA-256 każdego pliku i archiwum; sprawdzono również CRC ZIP.
Rozpakowanie z katalogu głównego repozytorium odtwarza ścieżki `build/`.
Surowy dłuższy ślad pozostaje w osobnym wcześniejszym archiwum
`loop-refresh-held-root-2026-11-07.zip`.

## Odtwarzanie

```sh
python3 -B tools/penalty_oracle/run_selection_action_target.py
python3 -B tools/runtime_probe/check_loop_series_capture.py gates-live-20261107-refresh --prefix-only
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py gates-live-20261107-refresh 55
python3 -B tools/audit/run_checks.py --only selection_action_target --only loop_refresh_prefix55_20261107 --hash
```

Drugie polecenie ma obecnie oczekiwany kod 3, ponieważ wykrywa opisaną
rozbieżność poza krótszym oknem. Pozostałe porównania kończą się kodem 0.
