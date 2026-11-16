# G2: wczesne predykaty komentarzy drużyny — 2026-11-16

**G2 pozostaje otwarta.** Commit `2c337676ac5cf5ce61e5dce35b54227a132aca7b`
z poprzednim etapem został wysłany na `origin/main`; zgodność potwierdzono
przez `git ls-remote`. Hook przed commitem:532 PASS/7 KNOWN-RED/0 FAIL.

## Model006D4B70

`goal_team_early` obsługuje odrzucające ścieżki kodów21A3..21AF do minuty30
(clock0..330). Korzysta z własnego006CE310 i dokładnych ograniczeń oraz
kolejności RNG. Udana bramka wymagająca0048F150 zwraca zależność, a nie
domniemany wynik kwalifikacji. Nie obejmuje późniejszych statystyk i historii.

Oracle wykonuje całe oryginalne006D4B70 w prywatnym relokowanym obrazie PE.
Nie podmienia odpowiedzi kwalifikacji: surowe wejścia menedżerów zapewniają
odrzucenie przez oryginał. Drugi przebieg obserwuje wejścia0048F150 i RNG,
zachowując oryginalne wykonanie obu funkcji. Kontrolowane są ABI, SEH,
CW, TOP oraz brak zmian w64KiB rekordu meczu.

19 968 przypadków w trzech precyzjach x87:14 607 losowań,917 rzeczywistych
wywołań kwalifikacji,0 różnic. Powtórzenie identyczne; mutacje wyniku,
liczby wywołań kwalifikacji i ograniczenia RNG zostały odrzucone.
[Raport](experiments/goal-team-early-2026-11-16.json).

Adapter pętli zachowuje kolejność13 kodów i stron z00708A46..00708D16.
Przed RNG sprawdza tożsamość grafu DOM1 i warunki lookupu bez sortowania
ani zapisu cache. Kwalifikację wylicza istniejącym modelem z surowego
kontekstu116. Brak danych zatrzymuje na0048F150; kwalifikacja dodatnia
zatrzymuje przed00757DA0. Po wszystkich odrzuceniach granica to00708D16.
Nie ma jeszcze dowodu zakończenia nowego obiegu z golem.

Starsze konteksty zachowują granicę00708A46; historyczne próbki i archiwa
nie są uzupełniane danymi z innego meczu. Regresja364 wpisów po integracji:
357 PASS/7 KNOWN-RED/0 FAIL. Obejmuje zachowane okno60, B257, D172,
F partial154732 oraz ligowy17e i jego częściowe sondy.

## Rozszerzenie pomiaru

Nowy collector `--story-registry` zapisuje pełną surową tabelę23-bajtowych
rekordów00757DA0 z zachowaniem kolejności i duplikatów. Osobne pakiety
wejścia/wyjścia są powtórnie odczytywane podczas zatrzymania procesu.
NULL manager, pusta tabela i brak kontekstu pozostają odrębnymi stanami.
Pakiet jest poza areną1MiB; istniejące zrzuty nie są modyfikowane.

Kontrolowane sprawdzenia collectora:9 PASS; istniejący collector zawodników:
5 PASS; test silnika tracera:16 trafień i poprawne odłączenie procesu.
[Raport collectora](experiments/story-registry-capture-2026-11-16.json).
Same te testy nie są dowodem odtworzenia meczu do HT/FT.

## Nowy pełny zapis i własny prefiks70

`g2-complete-20261116a`: St.Pauli–ManUtd, mecz towarzyski30 lipca2001,
wynik0:2 (HT0:1). Uruchomiony z widocznego Kick Off, bez zmian taktyki w trakcie;
normalne wznowienie po przerwie. Natyw:761 obiegów,1522 pełne próbki,
577222 losowania wewnątrz i82 pomiędzy obiegami. Clock0→1022,
HT w root363/status4, FT w root760/status2.0 luk RNG,0 wywołań obcego
wątku,6/6 instrukcji przywrócone. Pełne próbki zawodników odpowiadają
obu fizycznym zrzutom; nie ma zmian zawodników pomiędzy obiegami.
Zachowano24 źródła akwizycji z SHA. Dane renderera odczytane dwukrotnie
po zakończeniu:507 szablonów i73 glify.
[Integralność](experiments/g2-complete-20261116a-native-integrity.json),
[pełne próbki](experiments/g2-complete-20261116a-full-players.json).

Osobne pakiety story-input/story-output mają po2 rekordy, identyczne46
bajtów tabeli. Tabela nie jest pusta i nie została jeszcze podłączona do
predykatów w replayu. Historia zawodników ma kompletny graf dla rosteru.
Konteksty115/116 korzystają wyłącznie z tego wejścia. Kontekst117 typuje
93 pola nazw4/8/12 personelu i zachowuje surowy literał`Shearer\0`.
Porównanie00707529 korzysta z bajtów, bez podanej odpowiedzi strcmp.
Ta gałąź nie została jeszcze osiągnięta w nowym prefiksie.

Pierwszy replay116:root0/20 RNG/granica006C5ABF. Faktycznie osiągnięty
styl gospodarzy to3, bez menedżera. Port006C5E25..006C5FB5 dodał dobór
opcji defensywnych, komentarz2136 i ruch aktywnych zawodników. Uzupełniono
też neutralny zakres menedżera6..15/18 bez ogłoszenia. Pozostałe zakresy
zachowują granicę. Następny wynik:30 obiegów/61 pełnych próbek;
006F69E5 zatrzymał parowanie bramkarza we własnym polu karnym.
Kontynuacja006F6A4C..006F6B43 korzysta z istniejącego action_result,
zachowując próby10/200, różne flagi i opcjonalny wskaźnik bramkarza.

Końcowy wynik portu: **70 pełnych obiegów,clock0→98,54943 RNG** w zamkniętym
prefiksie. Z początkiem kolejnego:55548 RNG i **141 pełnych próbek zawodników,
kolejki i fizyki bez różnic**. Granica **006F8427**, przed006BB9A0:
rzadka ścieżka korzyści po drugiej próbie kierunku. Żadna natywna decyzja
ani stan częściowego obiegu nie jest podawany jako wejście.
[Gate117](experiments/g2-complete-20261116a-coach117-gate-check.json),
[pełne rekordy portu](experiments/g2-complete-20261116a-parry117-20261116-full-player-comparison.json),
[zakończony prefiks70](experiments/g2-complete-20261116a-coach117-prefix70-window.json).

Nie porównano własnego HT/FT ani końcowej areny.115/116/117 są układami
wejściowymi: zachowana surowa końcowa arena wymaga osobnego, poprawnego
typowania przed pełną akceptacją. Nowy prefiks nie zastępuje ligowego122
ani starszych B/D/F. Końcowa regresja365 wpisów:358 PASS/7 KNOWN-RED/0 FAIL;
9 pakietów make check PASS. Szczegóły są opisane w
[raporcie](experiments/g2-team-final-loop-regressions-2026-11-16.json).

Pakiet22 obejmuje nową akwizycję, źródła, oracle i diagnostykę prefiksu:
[manifest](experiments/loop-g2-team-capture-archive-2026-11-16.json).
Poprzednie21 archiwów pozostaje wymagane i niezmienione.

Dalej:006F8427/006BB9A0 w nowym zapisie, wejście do gola w minucie22,
podłączenie surowej tabeli historii,006D4B70 i00708D16, porównanie wyjścia
obiegu z golem, następnie HT/FT i rzeczywista końcowa arena.
