# G2 — koniec rozgrywki przed publikacją po meczu, 2026-11-18

**G2 pozostaje otwarta.** Własny port kończy787 z788 natywnych wywołań,
clock0→1013, włącznie z przerwą, obiema bramkami i czterema zmianami.
Ostatnie wywołanie787 zatrzymuje się na006BD930 przed integracją FT.
Nie potwierdzono własnego końcowego powrotu, publikacji ani końcowej areny.

| Dowód17a | Wynik |
|---|---|
| Zakończone kroki portu |787, clock0→1013|
| Uporządkowane RNG pętli |610760 bez różnic|
| RNG wyświetlania komentarzy między krokami |68/68|
| Pełne rekordy40×446B i kolejka |1575 zgodnych próbek, ostatnia to wejście787|
| Zamknięte okno787 |1574 próbki,610760 RNG, exit0|
| Przerwa portu |root380, status4, clock495, period990|
| Zmiany zawodników |roots495,540,601,751|
| Akcje / command11 |767 zdarzeń /132 komendy zgodne do następnej akcji|
| Natywny pełny zapis |788 kroków,1576 próbek,610836 RNG wewnątrz, FT787/1014/0/2|

## Zmiany135

Capability135 zmienia wyłącznie tag134→135. Cały graf wejściowy, bank45
formacji, surowe rekordy i źródła odświeżania pochodzą z tego samego
wstrzymanego wejścia17a. Nie dodano odpowiedzi pomocników, wyborów gałęzi,
wyników RNG ani późniejszego stanu zawodników. Stare raporty i archiwa
zachowują swój zakres.

00700420 odtwarza ponowną reakcję bramkarza i jej flagę. Drugie losowanie
używa bieżącej signed16 oceny pierwszej reakcji. Flaga wyłącza późniejsze
flagi wyprowadzone wyłącznie z oceny. Wczesny powrót przy busy>1/NULL/roli
innej niż bramkarz zwraca AX0 bez losowania. Dodano osiągniętą ścieżkę
wysokiej oceny z niskim współczynnikiem oraz właściwą kolejność zapytań
komentarza i bonusów. Nieobsługiwane warianty zachowują jawne granice.

Ocena kondycji trenera rozpoznaje teraz dokładnie skończone małe normalne
i subnormalne rezerwy binary32, w tym rzeczywiste2BA00000. Rozszerzenie
jest ograniczone do tego pola; wspólny dekoder strzału nie został zmieniony.
Oracle uruchamia oryginalne006E50AD..006E5232 oraz0062C3D0:196608 przypadków,
PC24/53/64, powtórka, zachowanie CW/TOP i cztery wykryte mutacje wyjść.
Wynik: zero różnic. Zniesiono sztuczne ograniczenie taktyki do60.minuty
na osiągniętej ścieżce oryginału006DF460; zakres portu pozostaje do95.

Kolejne kontynuacje obejmują pojedynczy faul i specjalny epilog NULL,
odbiór fazy4, udany odbiór komendy1, wybór wykonawcy szerokiego wolnego,
komunikat zmęczenia po60.minucie oraz odrzuconą próbę skrzydłowego.
Komentarze obu bramek korzystają z własnych ocen, flag, asyst i skalowania
rezerw. Predykat00717C70 wymaga880 w obu maskach roli; nie zastępuje go
inna funkcja relacji. Odrzucenie ligi w późnym komentarzu następuje na
podstawie surowej niezgodności klubów, przed nieobsługiwanymi ścieżkami
czasowymi. Równe/ujemne prowadzenie i nieosiągnięte odmiany pozostają jawne.

## Raporty

Regresja: **554 PASS /7 KNOWN-RED /0 FAIL**, bez brakujących artefaktów
lub błędów kompilacji. Wszystkie9 pakietów Odin PASS. Archiwum28
`fixtures/loop-g2-late-match-2026-11-18.zip` zachowuje poprzednie27 archiwów.
Manifest zawiera SHA256 plików i pełnego łańcucha dowodów.

- `experiments/g2-formation-20261117a-coach135-context.json`: pochodzenie i SHA256.
- `experiments/g2-formation-20261117a-coach135-gate-check.json`: pełna próba; exit3 z brakiem końcowego FT, bez rozbieżności prefiksu.
- `experiments/g2-formation-20261117a-late135-follow-full-player-comparison.json`:1575 pełnych próbek, exit3 przy granicy006BD930.
- `experiments/g2-formation-20261117a-coach135-prefix787-window.json`: źródłowe okno787.
- `experiments/g2-formation-20261117a-late135-prefix787-full-player-comparison.json`:1574 pełne próbki, exit0.
- `experiments/coach-condition-tiny-2026-11-18.json`: oryginalny oracle małych rezerw.
- `experiments/g2-late135-core-regressions-2026-11-18.json` i `g2-late135-packages-2026-11-18.json`: regresja i pakiety.

## Ostatnie wywołanie — praca niezakończona

Prywatna próba integracji FT korzysta z surowego LGE1 tego samego wejścia.
Może częściowo ocenić004B0700 jako false: specjalne ID nie pasują, a rodzaj
ligi to0. Brakujący AE23D0 nie zmienia wyniku tej gałęzi, ale nie wolno
uzupełniać go z późniejszej sesji. Próba dochodzi do00896290, po pięciu
z76 końcowych losowań. Nie została dołączona do zatwierdzonego portu.

Pozostałe71 losowań pochodzi z006D1CC0→006D26B0 i007172D0 podczas
publikacji zawodników. Trzeba również odtworzyć00896290 z własnym stanem
statystyk oraz końcowe006D3610/006D3DE0 dla drużyn i menedżerów. Samo zużycie tych losowań ani zgodny wynik0:2 nie wystarczają:
potrzebny jest ostatni komplet rekordów, kolejka, poprawny powrót oraz
porównanie końcowego stanu objętego G2.

W `build/g2-keeper135-development/` zachowano próby, błędy i dekompilację
trzech funkcji z izolowanego projektu headless Ghidra. Włączenie oryginalnego
__ftol przywraca część wyrażeń x87, lecz dekompilacja nadal ma błędne
założenia ABI; wymaga sprawdzenia z asemblerem. Istniejący stary
`loop_full_time_rating.odin` i WIP oracle nie są dowodem zgodności tej funkcji.
Nie wolno użyć tego modelu do zadeklarowania FT.

Audyt wejścia (`g2-late135-publication-input-audit-2026-11-18.json`)
potwierdził obecność B74350 i pełnego52B menedżera historii przez CCR1,
a także limitu AE2364. Nie trzeba ponownie przechwytywać tych danych.
B67DC8 nie został zapisany: port musi wykazać brak wpływu każdej jego
osiągniętej gałęzi albo użyć nowego kompletnego wejścia. Nie wolno przyjąć
zera ani uzupełniać17a z aktualnej gry.
