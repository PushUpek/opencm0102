# Starcie po wyborze przeciwnika — 2026-11-04

Kontynuacja [wyboru przeciwnika](LOOP-NOTICE-CARRIER-2026-11-04.md).
**29 pełnych /30 podjętych /55 żądanych** wywołań roota bez resetu.
Pełna arena1 MiB i **22875 uporządkowanych wywołań RNG bez różnic**
na006F131F. Poprzednia granica006F0E5D miała22861 RNG.
Trzydziesty obieg pozostaje częściowy. **Punkty3–4 i G2/G3 otwarte.**

## Ryzyko pary zawodników

Po wybraniu przeciwnika oryginał wywołuje006CFE10 na006F0E75 z aktualnymi
argumentami: źródło200053C8/komenda18, przeciwnik20007324/komenda19,
flaga0. Zamiast traktować wybranego przeciwnika jako koniec portowanego
fragmentu, adapter przechodzi przez istniejący **loop_pair_risk**.

Wykorzystuje surowe rekordy obydwu zawodników, ich metadane, rekordy
odzyskania, klasy i tablicę urazów, aktualną energię, komendy, stan meczu
oraz generator. Wykonuje wspólne moduły ryzyka, korekt i wyboru zdarzeń.
Na osiągniętej ścieżce nie ma rejestracji zdarzenia; taka gałąź pozostaje
jawną granicą. Po powrocie na006F0E7A **22870 RNG**, pełna arena i
zainicjalizowane pola wyboru zgadzają się z oryginałem.

Oryginalny obserwator przechodzi przez faktyczne wywołanie ryzyka i zatrzymuje
się dopiero na jego powrocie z niezerowym przeciwnikiem. Wcześniejsze
wywołania bez przeciwnika przechodzą dalej. Nie zastępuje się helpera
odpowiedzią z korpusu ani nie usuwa jego efektów pamięci.

## Komentarz pojedynku1F4D

Poprzedni stan źródła17 prowadzi do006F124F. Przeciwnik nie jest bramkarzem,
więc obliczane są rzeczywiste sloty i strony obydwu zawodników do komentarza
1F4D na006F1291. Istniejący moduł komentarza wykonuje wpis kolejki i dwa
kolejne losowania. Na006F1296 **22872 RNG** i arena są zgodne.
Dla bramkarza ten komentarz jest pomijany zgodnie z oryginalnym testem roli.
Niereprezentowana ścieżka wcześniejszego stanu źródła pozostaje granicą.

## Pełne wywołanie kierunku

Wybrany przeciwnik ma wynik110, a posiadacz44. Oryginalne porównanie na006F129A
kieruje bez dodatkowego RNG5 do006F12FC. Wspólna ścieżka przy niższym wyniku
przeciwnika zachowuje warunkowe losowanie5; jej dalsza alternatywa pozostaje
jawną granicą. Osiągnięte wywołanie006CFC60 na006F131A ma kolejność:

| Argument | Wartość |
|---|---|
| Pierwszy zawodnik |20007324|
| Drugi zawodnik |200053C8|
| Komenda, signed byte |19|
| Argument4 |−1|
| Wejściowa flaga30 |0|

Adapter korzysta z **action_direction_complete** i wspólnego budowania
kontekstu **loop_pair_direction_input**, wydzielonego z dotychczasowego
adaptera dryblingu. Kontekst pozostaje obliczany z surowych rekordów,
aktualnej piłki, fazy, sędziego, taktyk i zachowanego kontekstu klubów.
Dotychczasowy drybling zachowuje wrapper oraz własne argumenty i diagnostykę.

Wywołanie zapisuje wyniki obu zawodników, fazę, bilans i stan RNG do
bieżącego Match_State. Na006F131F oryginał i port mają:
**AL=0, wyjście1=0, flaga30=0**, zgodną arenę i22875 RNG.
Nie przypisuje się tu jeszcze dalszego wyniku pojedynku ani własności piłki:
pozostaje kod callera wykonywany po powrocie helpera.

## Ścisłość porównania

Komenda w ABI jest signed byte. Jej nieinicjalizowane górne bajty słowa
stosu nie są wejściem modelu. Wyjście0 helpera jest nietknięte przyAL=0
i nie jest porównywane. Wyjście1 resetuje sam helper, a flaga30 została
zainicjalizowana w prefiksie callera. Obydwa bajty iAL są porównywane.
PrzyAL niezerowym diagnostyka obejmuje również zapisane wyjście0.

Nowe pola diagnostyczne mają osobny zakres1340..1360, bez kolizji ze starszą
diagnostyką dryblingu. Próba bez obserwatora musi zachować identyczne
zainicjalizowane pola, całą pamięć i uporządkowaną sekwencję RNG.
Nie pomija się rozbieżnych pól zainicjalizowanych ani różnic w pamięci gry.

## Weryfikacja

| Profil | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| carrier-pair-risk |29/30|22870|006F0E7A|
| carrier-pair-message |29/30|22872|006F1296|
| carrier-pair-direction |29/30|22875|006F131F|

Trzy scenariusze na końcowych źródłach mają identyczne powtórzenia oryginału
i neutralny obserwator. Świeżo zbudowany checker: **272/272 regresji pętli
PASS**. Próby przekłamań: **102/103/103 wykryte**; nieaktywne deskryptory
**2/2/2** wydzielone. Sprawdzono wszystkie obserwowane argumenty i wyjścia,
domeny nowych adapterów, surowe umiejętności i zachowanie losowań z zakresem0.

Archiwum komentarza ma **1577 surowych plików /199 etykiet**,
rejestr **415 kontroli**. Odtworzenie siedmiu archiwów w czystym katalogu
potwierdziło SHA **2086 surowych /1035 pochodnych** plików.
Próba zachowania różniącej się lokalnej tablicy RNG zakończyła się poprawnie.

Raport: [carrier-pair-integration-20261104.json](experiments/carrier-pair-integration-20261104.json).
[Regresje](experiments/regression-carrier-pair-loop-batch-2026-11-04.json).
[Odtworzenie](experiments/loop-carrier-pair-clean-restore-20261104.json).
Raport zbiorczy sprawdza aktualne hashe źródeł, wejść, instrukcji, checkera,
skryptu prób przekłamań i archiwum. Chronione EXE gry, zapis i tablica RNG
oraz wejście composite mają hashe zgodne z poprzednim etapem.

Odtwarzanie: restore_loop_scenarios.py, następnie replay_loop_graph.py ze
źródłem `loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`, flagą profilu z tabeli i `--calls 55`.
Profile trzeba uruchamiać sekwencyjnie. Dla każdej etykiety wynikowej
check_loop_continuation_guards.py przyjmuje `--commentary --audit-unused-scope`.

## Następny osiągnięty krok

**006F131F**: powrót z helpera musi przejść przez testy callera. Przy aktualnym
AL=0 i fladze30=0 ścieżka prowadzi do006F1E59, gdzie oryginał zapisuje komendę
przeciwnika, zwiększa jego licznik i zmienia ocenę, po czym kontynuuje
porównanie wyników. Te efekty oraz dalsza obsługa piłki pozostają do połączenia.

To prywatne wykonanie oryginału z jawnego composite, bez nowego pomiaru live.
Nadal29 pełnych obiegów wobec55 wymaganych dlaG2. Obiegi roota nie stanowią
serii co najmniej20 akcji tej samej klasy wymaganej dlaG3.
