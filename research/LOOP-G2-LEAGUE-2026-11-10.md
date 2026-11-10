# G2: graf ligi i pełny pomiar F — 2026-11-10

**G2 pozostaje otwarta.** Natywny F jest zakończony i zachowany. Port odtwarza
196 pełnych obiegów, clock 0→207, oraz początek obiegu 197: 154732 zgodne
losowania. 393 pełne próbki zawodników nie wykazują różnic. Dalsza granica
`00707529` to porównanie nazwiska w komentarzu po golu; F nie zawiera bajtów
tego nazwiska. Nie uzupełniono wejścia danymi z późniejszego stanu gry.

## Cały zapis natywny

HSV–Man Utd, 28 lipca 2001: 0:1, van Nistelrooy19. Sędzia: Roland Groth.
824 wejścia/wyjścia,
822 zwykłe obiegi, 1648 próbek po 40×446 B. HT root411/status4/clock495/
period990; FT root823/status2/clock1019/period0. 645468 losowań wewnątrz
pętli i 76 po stronie wywołującej. Tracer zakończony, 6/6 instrukcji przywrócone.
Trace SHA256: `9e11d9da6cd93b7fe2c917b4eb275d3d3407a10a044413c8c082ad888e751bb5`.
[Audyt rekordów](experiments/g2-full-live-20261110f-full-players.json),
[zamrożone surowe SHA](experiments/g2-full-live-20261110f-acquisition-integrity.json).

Zachowano 21 dokładnych źródeł collectora z nagrania w
`build/g2-full-live-20261110f-acquisition-source`. Wariant E anulowano przed
uzbrojeniem (0 RNG, error27); nie jest pełnym pomiarem. Jedyna zmiana readonly
F dotyczy nieużytego w konsumowanej ścieżce bloku manager-table; kontrola
rzeczywiście czytanych wejść wyboru przeszła. Graf historii: 31 info, 31 indeksów,
11 rekordów i 76 wierszy. Nowy zapis ligi należy tylko do F, nie dołączono go do D.

## Kwalifikacja ligi i kontekst 116

0048F150/007E6F20/005C6710 na zakresie bez osiągniętego obiektu statystyk:
32768 przypadków oryginału, 0 różnic, powtórzenie i mutacja PASS. Obejmuje
korzenie NULL/non-NULL, sześć ID rozgrywek, drugą ligę, próg liczby rozgrywek,
signed sloty podlig, listy typów 1/2 ligi głównej i podlig oraz statusy wpisów.
Statystyki/sortowanie pozostają jawnie nieobsługiwane.
[Oracle](experiments/coach-league-eligibility-2026-11-10.json).

Collector zapisuje surowe korzenie B74434/AE2C74/ADADFC, AE2378, sześć ID,
nagłówki 181 B, listy i ewentualne standings. Powtarza odczyt grafu przy held
entry. 5 kontrolowanych sprawdzeń i 16-hit test silnika PASS.
[Collector](experiments/coach-league-capture-2026-11-10.json).

Adapter 116 zachowuje oddzielne 114/115. Nagłówek FF828/LGE1 zawiera dane
surowe; 006E1318 wywołuje własną kwalifikację. W F fixture/competition ID=72,
league+4 i secondary-header+4 są równe: 005C6710 zwraca1, 0048F150 kończy0,
wybierana jest polityka8A1CB. D bez nowego grafu nadal zatrzymuje się006E1318.

Naprawiono przygotowanie aliasu `coach-league-fixture`, który nadpisywał
znormalizowane wskaźniki klubów w meta+1C/+20. Wszystkie aliasy muszą teraz
być bajtowo zgodne przed normalizacją. Odrzucone, niezwiązane konteksty i SHA
zachowano w `build/g2-f-unbound-context-20261110`; nie są dowodem replayu.

## Kontynuacje portu i walidacja

Port F kolejno: 90→149 obiegów po komunikacie odległości strzału007035DA;
149→150 po pojedynczym faulu006F7347 i wznowieniu; 150→196 po obsłudze
centralnego wznowienia kind6/side1/y5..8 przez006C4B00. Następnie ścieżka gola
00706DFD obejmuje statystyki strzelca/bramkarza, dolny próg oceny, odświeżenia,
asystę, komunikat1FFF i zwykły komentarz1FCC. Produkcja korzysta z własnych
obliczeń i RNG; nie otrzymuje macierzy wyników oryginału.

Obecnie 196 zakończonych obiegów / 154104 RNG w zamkniętym oknie oraz
154732 RNG z początkiem kolejnego. Ten ostatni prefiks kończy się00707529,
przed porównaniem tekstu. Następne natywne RNG:00707CFA. Zgodność RNG w tym
fragmencie nie oznacza porównania całej areny ani ukończenia obiegu z golem.
[Gate](experiments/g2-full-live-20261110f-coach116-gate-check.json),
[pełne rekordy](experiments/g2-full-live-20261110f-goalnotice-20261110-full-player-comparison.json),
[okno196](experiments/g2-full-live-20261110f-coach116-prefix196-window.json),
[prefiks częściowy](experiments/g2-full-live-20261110f-coach116-partial154732-window.json).

B zachowuje 257 obiegów / 515 pełnych próbek, D172 / 345 pełnych próbek
na aktualnych źródłach, bez różnic. 6 wybranych regresji (liga, ocena, przydział, D172, D partial135085, F196)
i osobny F partial154732 PASS. 9 pakietów `make check` PASS.
[Regresje](experiments/g2-goal-prefix-regressions-20261110.json),
[prefiks gola](experiments/g2-goal-partial-regression-20261110.json).
Manifest 524 wpisy nie oznacza 524 uruchomionych testów.

## Następny pomiar

Nowa opcja `--shot-names` collectora zachowuje surowe rekordy i teksty
4/8/12 wszystkich zawodników oraz literalA16110, z limitem255 B i ponownym
odczytem przy held entry. 4 kontrolowane sprawdzenia PASS. Nie wykonano jeszcze
nowego natywnego pomiaru z tą opcją ani adaptera tych danych do replayu.
[Sprawdzenia collectora nazwisk](experiments/shot-name-capture-2026-11-10.json).

Dalej: pomiar od Kick Off z kompletem grafów i `--shot-names`, osobny adapter
nowych surowych tekstów, pełna ścieżka gola, wznowienie i pozostałe obiegi aż do
HT/FT oraz porównania końcowej areny w jednym przebiegu. Sam zapis natywny do FT
ani bieżący prefiks nie zamykają G2.

Pakiet dowodów19: [manifest](experiments/loop-g2-league116-archive-2026-11-10.json).
Poprzednie18 archiwów pozostają niezmienione i są wymagane przez łańcuch SHA.
