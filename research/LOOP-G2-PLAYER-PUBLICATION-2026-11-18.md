# G2 — publikacja ocen zawodników, 2026-11-18

**G2 pozostaje otwarta.** Zatwierdzona pętla nadal kończy787 kroków17a,
610760 losowań,1575 pełnych próbek do wejścia787. Nowy komponent nie
jest jeszcze podłączony do ostatniego wywołania; wynik syntetyczny nie
stanowi własnego FT ani dowodu końcowej areny.

## Nowy model

`src/sim/records/late_player_publication.odin` odtwarza osiągalny zwykły
wariant006D26B0 oraz zmianę player17 przez007172D0. Model przyjmuje pola
surowych parametrów: oceny, potencjał, siłę rozgrywek i przeciwnika,
tokeny krajów, sumę/liczbę historii, flagi spotkania, aktywność oraz RNG.
Nie przyjmuje natywnej końcowej oceny, wyboru gałęzi lub wyniku losowania.

Trzy oceny publikowane do47/49/4B są ograniczane do1..10000.
Do[-20,20] przycinana jest osobna granica losowania przed zmianą player17.
Dekompilacja wymagała poprawnych rozmiarów sprzątania stosu w0076D940,
004CF5F0 i007172D0. Oryginalny __ftol jest rzeczywistym obcięciem x87;
nie zastępuje go funkcja round gospodarza. Port zachowuje osobne zapisy
binary32 i binary64 oraz precyzję każdego działania.

Obsługiwany zakres: nie-NULL wskaźnik zawodnika, zwykły etap<8,
zwykłe kluby, ocena0..10, wartości9/B/D0..10000, potencjał0..200,
średnia historii0.5..10 lub oryginalny fallback6.8. Warianty reprezentacji,
specjalne etapy, brak wskaźnika zawodnika i właściwe linki jakości są
jawnie nieobsługiwane. Dla base>10 port wykonuje wyłącznie wczesne NULL
004CF5F0 dające się udowodnić z surowego limitu, indeksu DB i głowy listy;
nie przyjmuje gotowej odpowiedzi tego pomocnika.

## Dowód komponentu

`experiments/late-player-publication-2026-11-18.json`:

- 196608 przypadków rzeczywistego006D26B0 i007172D0, zero różnic;
- PC24/53/64, zachowane CW i TOP, identyczna powtórka;
- trzy oceny,player17,CRT,indeks,bias,liczba wejść RNG oraz FNV32 kolejnych
 granic RNG, włącznie z granicą0;
- dziewięć mutacji wyjść wykrytych przez checker;
- cztery nieobsługiwane warianty odrzucane przed RNG.

Oracle mapuje kopię obrazu do pamięci procesu testowego; nie zmienia
oryginalnego pliku EXE. Każdy zmieniany operand jest sprawdzany przed
relokacją. Surowa pusta głowa listy jakości i indeks0 stanowią wejście
syntetycznych rekordów. W modelu nie zastępują natywnego wyniku.

Regresja: **556 PASS /7 KNOWN-RED /0 FAIL**,9 pakietów Odin PASS.
Raporty `g2-publication136-core-regressions-2026-11-18.json` i
`g2-publication136-packages-2026-11-18.json` utrwalają bieżące źródła.
Liczba136 w nazwach raportów oznacza rewizję prac; wejście17a zachowuje
capability135 i nie ma nowego zaakceptowanego FT.

## Brakujące dane i nowy kolektor

17a ma B74350 i pełny52B menedżer historii przez CCR1 oraz limit AE2364,
ale nie ma B67DC8 ani rekordu wskazanego przez match+478E. Faktyczny
fixture17a to Friendly, ID72,30=0,3A=1,40=1. Nie wolno utożsamiać30=0
z40=0 ani zakładać wyłączonego B67DC8. Przełącznik może sterować
przetwarzaniem zapisanej listy i dodatkowymi komunikatami po spotkaniu.

`capture_publication_context.py` zapisuje surowy przełącznik, oba wskaźniki
match, metadata80B oraz kompletną ograniczoną listę: header14B, węzły14B,
oddzielne payloady. Sprawdza powiązania, cykle, aliasy payloadów, budżet
oraz pełny ponowny odczyt na zatrzymanym wejściu. Nie interpretuje pustych
wskaźników jako odpowiedzi pomocnika. `--full-match` włącza ten kolektor
na wejściu i wyjściu. Pakiety są osobne, z SHA256 i tożsamością wstrzymanego
wejścia; nie zmieniają starych zrzutów. Test kontrolowanego czytnika ma
7 przypadków, w tym5 odrzucanych uszkodzeń; nie jest dowodem nagrania gry.

## Pozostałe kroki

1. Nowe pełne nagranie z surową publikacją i dotychczasowym kompletem wejść.
2. Własne00896290, przetwarzanie listy006D1CC0 oraz adapter nowego modelu.
3. Końcowe006D3610 i006D3DE0 dla drużyn/menedżerów.
4. Końcowy powrót, pełne rekordy, kolejka, uporządkowane RNG i końcowa arena.

Historyczny `loop_full_time_rating.odin` i stary WIP oracle nie stanowią
dowodu zgodności; nowy model nie korzysta z ich uproszczonego wzoru.
