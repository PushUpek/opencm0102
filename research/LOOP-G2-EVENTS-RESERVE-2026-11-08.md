# G2: zdarzenia po ryzyku, rezerwa i dalszy prefiks strzału — 2026-11-08

Praca wyłącznie na zapisanych wejściach, zgodnie z decyzją użytkownika.
**G2 pozostaje otwarta.** Dwa nowe pełne obiegi okna `g4-live-20261108l`
nie stanowią potwierdzenia pełnego meczu.

## Wynik na zapisanym meczu

`g4-live-20261108l` przechodzi z zera do **2 pełnych obiegów**, zegar
**242 → 244**, z **1657 zgodnymi losowaniami**, **4/4 próbkami pierścienia
komentarzy** i **4/4 próbkami zapisanych pól fizycznych**. Dłuższy prefiks
trzeciego obiegu ma **2233 zgodne losowania** i po 5 zgodnych próbek.
Nie oznacza to porównania całej areny: zrzut zawiera wybrane pola graczy,
liczności komórek oraz pierścień, bez końcowej pełnej areny.

Kolejna granica: **0070E0B8**, następne natywne losowanie **0070E0BF**.
To gałąź przechwycenia przez zawodnika tej samej strony. Dalszy port wymaga
przeniesienia argumentu odległości z `006CC540` przez `006CD3D0`
(wywołanie przy `006CD42E`):
oryginał skaluje nim początkowe losowanie przed wyznaczeniem kolejnej granicy.
Obecny `loop_shot_intercept` pomija tę wartość. Nie wolno zastąpić jej oceną
strzału ani granicą odczytaną z odpowiedzi natywnego RNG.
[Audyt zależności i instrukcje](experiments/g2-next-intercept-dependency-2026-11-08.json):
dzielnik to odległość od pierwotnej komórki + binary64 1.0; wymagane jest
również odtworzenie warunku wejścia `match+8EAE == player.side`.

[Pełny raport okna](experiments/g4-live-20261108l-gate-check.json),
[pochodzenie krótszego okna](experiments/g4-live-20261108l-prefix2-window.json).

## Zaimplementowane przejścia

- Wspólna kontynuacja `loop_post_risk_events` obsługuje pętlę zdarzeń dla
  pojedynczego źródła po ryzyku: polecenia 16 oraz 108. Korzysta z istniejącego
  portu rejestracji, rzeczywistego stanu właściciela i uporządkowanego RNG.
  Obejmuje scalanie wpisów i zwalnianie alokacji. Wskaźnik nieznanego rejestru
  pozostaje odróżniony od znanego pustego rejestru.
- Niska energia wykonuje natywne zdarzenie `code=-1, severity=0` także bez
  rejestru. Ta ścieżka nie odczytuje identyfikatora personelu ani metadanych;
  adapter nie wymaga więc tych nieużywanych wskaźników.
- Kierunek przy pojedynku i drugim odbiorze korzysta z wcześniej sprawdzonej
  analizy zależności od brakującego kontekstu. Taktyka jest ładowana także
  przy braku grafu kontekstu; wynik zależny od niego nadal jawnie zatrzymuje port.
- `006F2893..006F28EF`: mnożenie rezerwy przez f32 `1.05`, porównania
  niezaokrąglonego iloczynu x87, dolny próg `2*(25-staff5D)`, górny próg 100,
  następnie rzeczywisty komentarz `211D`.
- Bramka strzału fazy 3: rzeczywiste RNG(15), porównanie odległości z binary64
  2.1 oraz istniejąca kontynuacja dryblingu/strzału w obsługiwanej dziedzinie.
- Odtworzone wywołanie strzału ma **sześć argumentów**. Piąty pochodzi ze
  starego `frame+78`; jego niezerowy młodszy bajt pomija opcjonalne zapytanie
  `0070A8C0` przy `00703596`, pozwalając dojść do kolejnego RNG(10).

## Dowód natywny

| Zakres | Przypadki | Wynik |
|---|---:|---|
| Pętla zdarzeń, standard | 12 288; w tym 2208 wywołań adaptera | 0 różnic |
| Pętla zdarzeń, polecenia 16/108 | 12 288; w tym 2208 wywołań adaptera | 0 różnic |
| Zdarzenie niskiej energii | 24 wywołania adaptera z korpusu 24 576 przypadków | 0 różnic |
| Rezerwa `006F2893` | 20 736 | 0 różnic |
| ABI wywołania strzału | 8 | 0 różnic |

Profile zdarzeń porównują wszystkie 446 bajtów zawodnika, stan rejestru,
liczniki, flagi i uporządkowane RNG. Przypadki adaptera są podzbiorem korpusów,
nie dodatkowymi próbkami żywego meczu. Test niskiej energii obejmuje dwa
warianty wywołującego i nieodczytywane, niepoprawne wskaźniki metadanych.

Oracle rezerwy wykonuje oryginalny blok x86, zatrzymując go przed komentarzem.
Sprawdza wszystkie 256 wartości staff5D, 27 wzorców wartości i PC24/53/64,
w tym oba zera, skrajne liczby normalne i okolice progów; zmienia się tylko
`player+1A2`. Nie rozszerza dowodu na NaN, nieskończoności ani subnormale.

Generatory wykonano dwukrotnie z identycznym wynikiem. Celowe mutacje
oczekiwanych zapisów wykryły checkery zdarzeń i rezerwy. Dowód ABI wykonuje
oryginalne instrukcje push oraz selektor pustego slotu, ale odbiorca strzału
jest obserwatorem argumentów: nie jest to oracle całej funkcji strzału.

Raporty: [zdarzenia](experiments/loop-event-integration-2026-11-08.json),
[rezerwa](experiments/carrier-advantage-reserve-2026-11-08.json),
[ABI](experiments/shot-caller-abi-2026-11-08.json).

## Dlaczego rejestru nie można odzyskać z G4

Sprawdzono surowe rekordy wejścia, rekordy tylko do odczytu i grupy odświeżeń
wszystkich pięciu okien e/i/l/m/n. Żaden zapis nie obejmuje słowa właściciela
`manager+28` i nie ma jawnego eksportu rejestru. Późniejszy odczyt procesu
nie odtworzyłby historycznego wejścia. [Audyt](experiments/g2-event-registry-input-audit-2026-11-08.json).
Okno n nadal wymaga tego wejścia na dodatnim zdarzeniu w obiegu 14; pusty
rejestr byłby niepotwierdzonym założeniem.

## Odtwarzanie

```bash
python3 -B tools/penalty_oracle/run_loop_event_integration.py
python3 -B tools/penalty_oracle/run_carrier_advantage_reserve.py
python3 -B tools/penalty_oracle/run_shot_caller_abi.py
python3 -B tools/runtime_probe/check_loop_series_capture.py g4-live-20261108l
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py g4-live-20261108l 2
python3 -B tools/audit/run_checks.py --profile core --out research/experiments/regression-g2-events-reserve-core-2026-11-08.json
make check
```

Pełne okno l ma oczekiwany kod wyjścia 3: raportuje jawną granicę,
nie zakończoną walidację. Dwukorzeniowe okno w core ma przechodzić.
Generatory oracle wymagają prywatnej kopii oryginalnego EXE i Wine/CrossOver.
SHA256 EXE: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

## Końcowa regresja

**Core 463/463 PASS**, bez brakujących korpusów i błędów kompilacji;
`make check`: **9/9 pakietów PASS**. [Raport core](experiments/regression-g2-events-reserve-core-2026-11-08.json).
Sprawdzone hashe wszystkich źródeł trzech nowych raportów odpowiadają
końcowym plikom. `git diff --check` i składnia trzech generatorów Python przechodzą.

Ponowny replay pozostałych źródeł zachowuje wynik:

| Zapis | Pełne zgodne obiegi | Zgodny prefiks RNG / pierwsza przeszkoda |
|---|---:|---|
| G4 e | 1 | 1635 / 006D0980, brak rejestru |
| G4 i | 4 | 3993 / brak późnego kalendarza |
| G4 m | 2 | 2428 / 006E9B8A, wynik zależny od brakującego grafu |
| G4 n | 14 | 11038 / 006D0980, brak rejestru |
| 20261107-refresh | 55 | 44000 RNG w pełnym zgodnym oknie; pierwsza różnica losowanie 44554 przy 00711EFC |
| full-regulation | 176 | 139199 / 006EECB0, brak zachowanego wejścia odświeżenia |

Ślad refresh wykonuje później łącznie 63 powroty portu, ale po pierwszej
różnicy nie są one zgodnymi obiegami. Nie zwiększamy tym wyniku 55.
Nowy pakiet: `research/fixtures/loop-g2-events-reserve-2026-11-08.zip`;
manifest: [hashe i kontrola archiwum](experiments/loop-g2-events-reserve-archive-2026-11-08.json).
Poprzedni pakiet `loop-g2-new-captures-2026-11-08.zip` pozostaje osobnym
źródłem dowodów dla n/prefix14 oraz natywnego replay wyboru przy zegarze 94.
