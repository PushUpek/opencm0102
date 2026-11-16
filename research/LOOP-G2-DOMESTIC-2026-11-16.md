# G2: ligowy restart i odtworzenie17e — 2026-11-16

Stan pakietu20. [Dalsza kontynuacja gola i aktualna granica](LOOP-G2-GOAL-PUBLICATION-2026-11-16.md).

**G2 pozostaje otwarta.** Zapis G4 pełnego meczu ligowego17e jest użyteczny:
port przeszedł od root0/4 RNG/006DF9C8 do122 pełnych obiegów od Kick Off
(clock0→157). Zamknięty prefiks ma94578 RNG; z początkiem obiegu123
zgadza się95399 losowań. Kolejna granica00707582 rozpoczyna komentarze
po golu, przed publikacją i wznowieniem. Nie odtworzono jeszcze HT/FT ani
końcowej areny całego meczu.

## Materiał i zakres porównania

Bolton–Man Utd, g4-live-20261117e:831 natywnych obiegów,1662 próbek
40×446 B,645642 RNG w pętli i82 po stronie wywołującej. Ostatni indeks830
nie oznacza830 obiegów. Ślad SHA256:
`17e475aa36ad84420804570813e56606384ac7b06e988151872cca83d50dfcf1`.
Surowe input/output/jsonl nie były poprawiane ani uzupełniane stanem późniejszym.
Nie uruchamiano nowego meczu ani nowej akwizycji.

Aktualny replay porównuje245 próbek kolejki i stanu fizycznego bez różnic,
121 zdarzeń akcji w zgodnej kolejności oraz245 pełnych próbek zawodników
(122 wejścia/wyjścia i wejście kolejnego obiegu). Nie istnieje próbka wyjścia
portowanego obiegu z golem. Zgodność95399 RNG nie oznacza zgodności całej
areny na tej częściowej granicy. Porównanie całego caller display pozostaje
niepełne: port8 RNG, natyw82; nie jest raportowane jako pełne PASS.
Osobne porównanie ograniczone do122 ukończonych obiegów daje8/8 RNG
i zgodne liczby pomiarów szerokości (12/12/13 w root59/84/99). To nie
jest porównanie pikseli ani caller display całego meczu.
[Caller prefiksu122](experiments/g2-domestic-display-prefix122-2026-11-16.json).

[Gate](experiments/g4-live-20261117e-gate-check.json),
[pełne rekordy](experiments/g4-live-20261117e-league-goal122-20261116-full-player-comparison.json),
[okno122](experiments/g4-live-20261117e-prefix122-window.json),
[częściowe95399](experiments/g4-live-20261117e-partial95399-window.json).

## Domestic: korekty ustaleń i własne modele

Oryginalne004A4850 wykonuje wyszukanie po signed ID w posortowanych
wierszach118 B. Nie buduje rekordu. Obsługiwany zakres: tabela uporządkowana,
cacheNULL; inne przypadki zachowują jawną granicę.

Instrukcja FDIVR używa stałej96AF40=22.0: baza to22/league[3E],
a przy count<=0 —1.0. Dawne notatki G4 z count/5 są niepoprawne.
Mnożnik z=1+x³/(status²*50+250) jest ograniczany do[1,10]; nie ma
bezwarunkowego mnożenia przez10 przy z<1. Dalej pozostaje form[0.25,5].
Opcjonalny mnożnik reputacji i kolejność spillów odpowiadają instrukcjom EXE.
Istniejący mnożnik0.825 nie został zdublowany.

Nowe pow(v,1.5) modeluje używany ciąg CRT/x87 dla dodatnich binary64
0.01..1024 i PC53. Różnica przy odejmowaniu całkowitej części logarytmu
została naprawiona lokalnie, bez zmiany wspólnego sb_sub. Testuje się wynik
potęgowania konsumowany przez caller: diagnostyczny idealny FYL2X może
różnić się o1 extendedULP i nie jest deklarowany bitowo zgodny.

Trzy prywatne oracles uruchamiają rzeczywisty kod oryginalnego PE:
lookup, CRTpow i fragment006DF9FC..006DFB74. Operand fingerprints przed
relokacją, brak podmienianych wyników helperów i brak przyłączania do gry.
8192 przypadki każdego komponentu, razem24576/0 różnic; powtórzenie identyczne,
jednobitowe mutacje wyniku odrzucane. To dowód komponentów, nie pełnego meczu.
[Raport](experiments/domestic-rank-factor-2026-11-16.json).

## Kontynuacje i przygotowanie wejścia

Styl trenera1 używa rzeczywistych napisów formacji, opcji i006D10A0.
Doszły: komunikat walki o piłkę z caller store+198, ponowne wejście offball
po utracie piłki, odzyskanie rezerwy w dwóch miejscach, osiągnięty pierwszy
faul w pojedynku, wyniki niecelnego strzału3/4 i wybór odbiorcy dla command59.
Początek gola wykorzystuje istniejący port: czyta match/meta/player, więc
nie wymaga nieużywanego tu grafu kwalifikacji ligi116. Zachowano granice
kartek, karnego i dalszych nieobsługiwanych wariantów.

Player+1A/+1E/+39 są skalarami, nie wskaźnikami; podobne pola staff są
wskaźnikami. Stary normalizer mógł zmienić bajt oceny nieaktywnego gracza36,
gdy scalar przypadkiem wskazywał czytelny adres. Naprawiono typowanie,
a team+2B (napis formacji już w arenie) jest teraz normalizowany również113.
122 sprawdzenia rzeczywistego wejścia PASS. Odrzucony raport style zachowano
jako diagnostykę, bez używania go jako pozytywnego dowodu.
[Normalizacja](experiments/g2-domestic-pointer-normalization-2026-11-16.json).

Collector pobiera teraz club/nation/secondary z staff.5 kontrolowanych
sprawdzeń obejmuje deduplikację, brak staff i zakaz odczytu scalarów gracza;
nie jest to nowa walidacja collectora na żywym meczu.
[Collector](experiments/loop-staff-capture-2026-11-16.json).

## Walidacja i dalsza praca

Pełna regresja na zamrożonych źródłach:531 PASS,7 KNOWN-RED,0 FAIL,
bez brakujących artefaktów. Zachowano okno60 z końcową areną, B257, D172
i F196/partial154732. Raport jest zapisany w
[raporcie końcowym](experiments/g2-domestic-core-final-2026-11-16.json).
Wcześniejszy raport domestic-core jest mieszany: zawiera528 PASS i2 FAIL
starych oczekiwań dla postępu17c/e; nie zastępuje końcowego uruchomienia.
9 pakietów make check oraz składnia trzech zmienionych skryptów Python PASS.

17c pozostaje osobnym KNOWN-RED:17 zgodnych zwrotów/RNG, ale pierwsza
różnica kolejki w root7. Nie jest dowodem17 pełnych zgodnych obiegów stanu.
Nie przenoszono brakujących formatter/history/league/name danych pomiędzy
nagraniami. F nadal ma własną granicę00707529 bez wejściowego nazwiska.

Dalej:006D59B0/006D5A10 i komentarze od00707582, publikacja gola,
wznowienie, pozostałe zwykłe obiegi, HT i FT w jednym replayu. Dopiero
zgodność całego zapisu wraz z terminalną areną pozwoli ocenić zamknięcie G2.

Pakiet dowodów20: [manifest](experiments/loop-g2-domestic-archive-2026-11-16.json).
Poprzednie19 archiwów wymagane i zachowane bajtowo.
