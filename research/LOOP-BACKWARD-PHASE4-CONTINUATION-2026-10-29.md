# Czternaście pełnych obiegów po komendzie91 — 2026-10-29

**14 pełnych /15 podjętych /55 żądanych** wywołań roota, jeden proces
oryginału i jeden stan portu. Cała arena1 MiB i **11488 uporządkowanych RNG
bez różnic**. Poprzedni wynik wynosił12 pełnych i10043 RNG.
**Punkty3–4 oraz G2/G3 pozostają otwarte.**

## Połączona gałąź

Osiągnięte006FA490 z callera00711F33: slot22, strona1, pozycja(5,9),
kąt210, faza4, argumenty(4,0), niezerowy player+10B. Port przyjmuje wyłącznie
domenę tej gałęzi: strona1, y6..9, x2..6, kąt181..220, faza4, wariant0
oraz właściwy caller. Pozostałe rodziny zachowują granicę.

Gałąź006FA7F6 ustawia komendę91. Cztery RNG(2), w kolejności: przesunięcie
y o-draw-2, przesunięcia x o-left+right, wybór kotwicy x7/1. Kotwica y
zaczyna się od1 i rośnie, aż odległość od źródła wynosi najwyżej3.
Midpoint zachowuje signed truncation oryginału. Cel obliczony z wejścia
to(6,6); busy jest zwiększony. Na006FAB59 porównano rzeczywiste siedem
argumentów(5,9,91,1,NULL,6,6), arenę i10047 RNG.

Tablica006FAF21 mapuje komendy91 i92 na ten sam blok006FAF3C: WORD player+194
minus distance noise. Podłączono istniejącą akceptację, efekty, korekty,
klasyfikację oraz obsługę kolejki. Komenda91 ma osobny komentarz1F6F przy
celu wewnątrz boiska, wybrany przez006FD776. Alternatywne ścieżki celu poza
boiskiem pozostają granicą006FD7AF.

Dalsza aktualizacja piłki używa wspólnej gałęzi domyślnej006FFB3B;
006CCB60 mapuje91 na stały tryb4 bez dodatkowego RNG. Połączono ją z istniejącym
skanowaniem, przechwytem i powrotem do dispatchera. Trzynasty i czternasty
obieg kończą się bez resetowania stanu.

## Następna granica i weryfikacja

Piętnasty obieg osiąga **00713769**, decyzję2 dispatchera. Native harness
zatrzymuje się na instrukcji przed tablicą skoków tylko dla BL=2; pozostałe
decyzje wykonuje dalej. Fingerprint oryginalnych7 bajtów jest wymagany.
Port zatrzymuje się na tej samej brakującej rodzinie. Cała arena i11488 RNG
są identyczne, również po dwóch dodatkowych pełnych obiegach.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| later-backward-target |12/13|10047|006FAB59|
| later-backward-complete |14/15|11488|00713769|

Oba warianty wykonano ponownie na końcowych źródłach; powtórzenie i kontrola
neutralności obserwatora są identyczne. Standardowe kontrolowane przekłamania:
**52/52** i **103/103** wykryte; po jednym nieaktywnym deskryptorze zakresu
wykazano osobno. Nowe próby obejmują cofnięcie domeny do26 i wyzerowanie
surowego player+10B. Opcjonalna zmiana bound dawnego komentarza2024 nie wpływa
na wynik nowego punktu celu; nie jest zaliczona do wykrytych przekłamań.

Świeżo zbudowany checker: **225/225 regresji PASS**. Archiwum pętli:
**1201 surowych plików /152 etykiety**, rejestr368 kontroli. Czyste odtworzenie
siedmiu archiwów: **1710 plików surowych /847 pochodnych**, zgodne SHA256;
różniący się lokalny plik jest chroniony przed nadpisaniem.

Źródło pozostaje jawnym wariantem złożonym: wcześniejsze zatrzymane wejście
roota i osobno zachowane późniejsze odczyty kalendarza/klubów/story.
Nie jest to nowy równoczesny pomiar live. Brak zmian oryginalnego EXE,
runtime EXE, test.sav, tablicy RNG i pliku wejściowego — potwierdzono SHA256.
14 pełnych obiegów nie spełnia warunków odbioru55 jednostek ani G3.

Dowody: [raport integracji](experiments/backward-phase4-continuation-integration-20261029.json),
[regresja](experiments/regression-backward-phase4-loop-batch-2026-10-29.json),
[czyste odtworzenie](experiments/loop-backward-phase4-clean-restore-20261029.json).
