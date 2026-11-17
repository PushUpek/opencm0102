# G2 — surowy bank i ocena formacji, 2026-11-17

**G2 pozostaje otwarta.** Nowe komponenty przygotowują port006E0230.
Nie są jeszcze połączone z wyborem formacji w pełnym replay. Zgodny wynik
zapisu16a pozostaje210 pełnych obiegów i165068 RNG z częścią następnego,
do006E1AA0;421 pełnych próbek kończy się przed zmianą w obiegu210.
Własne HT/FT i końcowa arena nadal nie są potwierdzone.

## Oceny i szablony

- Całe oryginalne006E2F20 z politykami8C1/8800:49152 przypadki,0 różnic,
  PC24/53/64. Polityki pomijają początkowe recovery i późniejszy odczyt
  kontuzji; bonus kapitana wymaga rzeczywistego bitu2000. Starsze polityki
  zachowują dotychczasowe działanie.
  [Raport](experiments/coach-formation-score-2026-11-17.json).
- Oryginalne006E0A9A..006E0B81 i rzeczywiste CRT00945FF0:32768 przypadków,
  0 różnic. Port zachowuje kolejność działań i znak zera. PC53 wyłącznie;
  PC64 z resztami float80 zwracanymi przez CRT pozostaje poza zakresem.
  Półcałkowite sumy ról obejmują zakres0..16,5.
  [Raport](experiments/coach-formation-balance-2026-11-17.json).
- Cały fragment oceny pojedynczego szablonu006E0609..006E0B81, rzeczywiste
 00896570/005B2AE0/CRT:8192 przypadki,0 różnic, PC53, brak jawnego menedżera.
  Kontrolowane surowe maski, statystyki i macierz wejściowa; obejmuje
  priorytety nakładających się ról, wtórne role, strony i kolumnę bramkarza.
  Wtórna rola zmienia grupę oceny, lecz nie pierwotną stronę boiska.
  Waga ma signed16 i górny limit3000, metryka ma górny limit3.
  [Raport](experiments/coach-formation-template-2026-11-17.json).

Każdy oracle ma identyczną powtórkę, kontrolę CW/TOP i3 wykryte mutacje.
Ostatni sprawdza niezmienione wejścia szablonu i macierzy. Macierz jest
kontrolowanym wejściem testu komponentu; nie jest natywną odpowiedzią
przekazywaną do modelu meczu. Żaden z tych testów nie dowodzi własnego FT.

## Rezerwowi

Adapter121 rozwija22 szablony refresh do31 wyłącznie z istniejącego,
surowego grafu tego samego wejścia16a. Dodaje indeksy11..19.
Role, slot i flagi taktyki są wiązane dopiero przez loop_refresh_player
z rzeczywistego aktywnego miejsca po zmianie. Nie przypisujemy ławce
roli ani natywnego wyniku wyboru. Wcześniejsze22 przypadki są identyczne.
Granica replay pozostaje006E1AA0; nowe przypadki rezerwowych nie wykonały
jeszcze odświeżenia za tą granicą.
[Pochodzenie121](experiments/g2-complete-20261116a-coach121-context.json),
[gate121](experiments/g2-complete-20261116a-coach121-gate-check.json).

## Nowy pomiar

Nowe pełne nagranie ma etykietę g2-formation-20261117a. Zostało uzbrojone
na widocznym Kick Off0:0 przed pierwszym gwizdkiem w izolowanej cm-analysis.
Odczyt banku obejmuje17 domyślnych i28 własnych szablonów po6371 bajtów,
45 rekordów statystyk po40 bajtów, nagłówek i korzeń menedżera.
74 rekordy/290040 bajtów są czytane podwójnie, następnie cały plan jest
ponownie odczytywany przy zatrzymanych wątkach gry.

Nagranie jest zakończone: **788 pełnych natywnych obiegów,1576 pełnych
próbek,610836 RNG wewnątrz i68 pomiędzy obiegami,0 luk RNG**. Przerwa
wroot380,clock495,status4; FT wroot787,clock1014,status2/period0.
Wynik0:2,HT0:0. Przywrócono6/6 instrukcji.25 kopii źródeł pomiaru
zgodnych z hashem tożsamości. Pliki obu użytych zapisów gry mają
niezmienione SHA256. Banki i statystyki mają0 zmienionych bajtów między
wejściem a wyjściem tego nowego pomiaru.
[Integralność](experiments/g2-formation-20261117a-native-integrity.json),
[pełne próbki](experiments/g2-formation-20261117a-full-players.json),
[banki](experiments/g2-formation-20261117a-coach-formation-audit.json).

Każdy pakiet jest powiązany hashem z wejściem/wyjściem i tym samym held root.
Audyt sprawdza adresy, rozmiary, ciągłość banków i zakres indeksów szablonów.
Statystyk z tego pomiaru nie wolno przenosić do starego16a, nawet jeśli
dotyczy tego samego meczu. Nowa sesja ma własny stan RNG i własny przebieg.

Nowy graf wejściowy jest przygotowany osobno jako114..121, z własnymi
haszami i31 szablonami refresh. Pierwszy replay nowego17a zatrzymuje się
wroot62 na006F8C30 po48627 zgodnych RNG; brakuje dalszego komentarza po
przyjęciu piłki. Początkowa różnica kolejki była skutkiem braku wejść
renderera. Odczytano490 tekstów i72 metryki fontu w tej samej sesji,
z dwoma odczytami i sprawdzeniem definicji z wejścia. Po podłączeniu
125/125 próbek kolejki jest zgodnych. Nie jest to dowód nowego FT ani
zamiennik poprzedniego210. Surowy bank pozostaje poprawnym wejściem
tego nowego pomiaru, a wcześniejszą granicę trzeba obsłużyć,
aby dojść do wyboru formacji w tej sesji.
[Gate nowego121](experiments/g2-formation-20261117a-coach121-gate-check.json).

122 włącza006F8C30..006F8CD0:20DF, losowanie3, opcjonalne20E0,
a następnie warunkowe losowanie2 i20D9. Wszystkie komunikaty dotyczą
drużyny, bez przypisanego aktora. Arena121 zmienia tylko tag możliwości
na122 i powiązany hash; żaden natywny wynik losowania lub komentarza nie
jest wejściem do modelu. W tym przebiegu port kończy **68 pełnych obiegów,
53265 RNG z częścią68,137/137 kolejek i pełnych próbek zawodników**.
Kolejna granica006F3927. Nadal bez własnego HT/FT i końcowej areny.
[Gate122](experiments/g2-formation-20261117a-coach122-gate-check.json),
[137 pełnych próbek](experiments/g2-formation-20261117a-coach122-fixed-full-player-comparison.json),
[częściowe okno](experiments/g2-formation-20261117a-coach122-partial53265-window.json),
[regresja122](experiments/g2-formation-notice122-regression-2026-11-17.json).

Pełne porównanie wykryło1 ULP energii rezerwowego17 na wyjściu62.
006BB920/006BB932 przechowują współczynniki aktywnych i rezerwowych jako
binary32 przed wywołaniem00716450; poprzedni port zachowywał binary64.
Poprawiono oba przechowania.137 próbek nowego przebiegu oraz421 próbek
starego16a po ponownym sprawdzeniu jest zgodnych bez różnic.
Nie dopasowywano liczby do natywnego wyniku: granice przechowania wynikają
z rzeczywistych instrukcjiFSTP DWORD w oryginale.
[Sprawdzenie starego16a](experiments/g2-complete-20261116a-scale122-full-player-comparison.json).


123 włącza20D1 w tej samej ścieżce komunikatu ruchu z pola bramkowego,
z rzeczywistym aktorem/stroną i wspólną kontynuacją. Port dochodzi do
**83 pełnych obiegów/64586 RNG z częścią83 i167 pełnych próbek bez różnic**.
124 odtwarza006FD4DE..006FD5BA: odczyt faktycznego stored distance po
scatter, warunkową zmianę rodzaju akcji92/93 i odłożony komunikat211F.
211F jest emitowany po głównym komentarzu, przed dalszą obsługą piłki.
W tym przebiegu sprawdzono ścieżkę211F i dalsze16 RNG, łącznie64602.
Nie uznajemy tego za zakończony obieg83: następna granica006FFE37 jest
przed bramkarzem0070A910, którego pierwsze natywne RNG ma site0070A95B.
167 pełnych próbek124 kończy się na wejściu83 przed nową kontynuacją.
Gałąź krótkiego dystansu zmieniająca rodzaj akcji92/93 jest odtworzona
statycznie; ten pomiar nie stanowi osobnego dowodu wykonania tej gałęzi.
[Gate123](experiments/g2-formation-20261117a-coach123-gate-check.json),
[pełne rekordy123](experiments/g2-formation-20261117a-coach123-full-player-comparison.json),
[gate124](experiments/g2-formation-20261117a-coach124-gate-check.json),
[regresja124](experiments/g2-formation-goalline124-regression-2026-11-17.json).

W nowym natywie pierwsza zmiana składu następuje dopiero wroot495,
clock629; HT jest w380. Można więc najpierw doprowadzić własny port tego
przebiegu przez przerwę, a następnie integrować bank przy zmianach.
Wcześniej trzeba przejść bramkarza i ewentualne dalsze rzeczywiste granice.
Nie przenosimy formacji/statystyk17a do16a.

## Dalszy krok

Trzeba obliczyć macierz7×5 z aktualnych zawodników i polityki8C1,
wybrać pierwszy najlepszy szablon w rzeczywistej kolejności statystyk,
zapisać indeks wiersza wyboru008967D0 i skopiować6371 bajtów taktyki.
00896660 rozwiązuje zapisany indeks bezpośrednio do banku; indeks wyboru
jest numerem wiersza statystyk, a nie automatycznie jego polem template_id.
Dalej pozostają006DDAB0, ponowny przydział006E2000 z8800 oraz refresh
z flagąfalse. Dopiero potem można porównać stan po zmianie na końcu obiegu.

## Walidacja końcowa

Core: **547 PASS/7 KNOWN-RED/0 FAIL**, bez braków wejść i błędów budowania;
9 pakietów make check PASS. Wszystkie trzy nowe częściowe okna122/123/124
mają własne regresje PASS. Początkowy błąd testu122 polegał na użyciu
końcowej listy zdarzeń pełnego meczu jako oczekiwanego końca krótszego
okna. Poprawiono wejście na dokładny początkowy pakiet registry; nie
wymyślono pośredniego końca listy i nie uznajemy jego stanu za sprawdzony.
[Core](experiments/g2-formation-core-regressions-final-2026-11-17.json).

Profil all miał544 PASS/8 KNOWN-RED i1 timeout budowania dodatkowego
checkera decision_execution_post_helpers. Ten wpis jest jawnie w profilu slow,
poza core. Powtórka z limitem900s również zakończyła kompilację timeoutem;
nie uznajemy tego testu za PASS ani całego profilu all za zielony.
[Pełny przebieg](experiments/g2-formation-regressions-2026-11-17.json),
[powtórka slow](experiments/g2-formation-slow-retry-2026-11-17.json).
