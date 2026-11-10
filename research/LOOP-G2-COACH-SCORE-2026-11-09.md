# G2: składanie oceny trenera — 2026-11-09

**G2/T10 nadal otwarta:257 pełnych obiegów,515 pełnych próbek zawodników.**
Cztery kolejne bloki006E2F20 przeniesiono i porównano z oryginalnymi
instrukcjami. Nie zostały jeszcze połączone z pełną funkcją ani produkcyjnym
wyborem zmian. Nie przybył pełny obieg G2 ani nowy zapis całego meczu.

## Sprawdzony kod

| Blok | Zakres oryginału | Walidacja |
|---|---|---|
|Bieżąca i potencjalna ocena|006E3623..006E3C0E|196608 przypadków,0 różnic|
|Wkład historii do oceny|006E3DCF..006E4321|196608 przypadków,0 różnic|
|Korekty taktyczne|006E4321..006E4860|196608 przypadków,0 różnic|
|Kondycja i wcześniejsze zwroty|006E50AD..006E5232|196608 przypadków,0 różnic|

Każdy blok wykonano w PC24/53/64, powtórzono bajtowo identycznie i
sprawdzono zachowanie CW/TOP. Kontrolne mutacje wszystkich obserwowanych
pól wyniku są wykrywane:4/2/1/4. To kontrolowane wejścia komponentów,
nie obserwacja pełnej decyzji trenera w działającym meczu.

Blok umiejętności wykonuje rzeczywiste006E86D0 i004CF5A0, na surowych
rekordach i grafie database/link. Uwzględnia bieżący występ, ławkę,
czas wejścia jako signed byte, okres495, związek klubowy oraz oryginalne
mieszanie potencjału przez16-bitowe IMUL AX. Zakres: brak jawnego trenera,
club+CF=NULL, brak korekty daty dołączenia i progu minimalnego;
policy1/20/40/80/100. Gałęzie4/10 nie są obsługiwane przez ten blok.
Odpowiada to części kontekstu domowej drużyny B; nie dowodzi całej funkcji.

Blok historii wywołuje rzeczywiste007C1E30/007C3920/007C2150. Obejmuje
ograniczenie dla wieku>33 z agregatów menedżera, binary32 zapisy, signed-byte
wkłady, historię klubową/krajową i skalowanie średniej. Korekta daty
dołączenia przy jawnym trenerze pozostaje nieobsługiwana.

Cały blok taktyczny zachowuje kolejność testowania bitów64-bitowych opcji,
slotu i drużyny oraz signed atrybuty i oryginalne CRT FTOL. Wysokie32 bity
opcji nie wpływają na ten fragment, co także sprawdzono.

Blok kondycji wykonuje rzeczywiste0062C3D0 na31-bajtowym rekordzie recovery.
Uwzględnia energy+2*reserve, signed-short konwersję, bonus okresu495,
korektę formy, kwadrat kondycji i wcześniejsze zwroty dla niskiej kondycji
oraz slotu-2. Kończy się **przed mutującym lookupem urazu0062ED70**.
Początkowa kondycja dla braku rekordu meczu jest wejściem rejestru tego
fragmentu; ten test nie potwierdza0062C590.

[Umiejętności](experiments/coach-ability-score-2026-11-09.json),
[historia](experiments/coach-history-score-2026-11-09.json),
[taktyka](experiments/coach-tactical-score-2026-11-09.json),
[kondycja](experiments/coach-condition-score-2026-11-09.json).

## Rola i regresja

Dodano oryginalne005B7D20, które wyznacza rolę z surowego rekordu70B.
W pierwszej pętli próg spada15→10; próg bocznych pozycji pozostaje15.
196608 przypadków porównano obok dopasowania pozycji. Implementacja
`records.player_actual_role` ma alias `geometry.coach_actual_role`;
przeniesienie do records unika cyklu importów geometry→records→geometry.
[Oracle roli](experiments/coach-role-fit-2026-11-09.json).

Świeża regresja wybranych komponentów: **7/7 PASS**. `make check`: **9/9 PASS**.
Nie uruchomiono całego obecnego manifestu513 wpisów; wcześniejsze504 PASS
pozostaje dowodem ze starego archiwum. Ciągły replay B nadal zatrzymuje się
na006E1415, next RNG006BBC4E; świeża prywatna kopia checkera dopasowała515
pełnych próbek bez różnic. Kod produkcyjnego trenera nie wykorzystuje
jeszcze nowych wyników.
[Regresja](experiments/regression-g2-coach-score-components-2026-11-09.json),
[pełne rekordy](experiments/g2-full-live-20261109b-coach-score-20261109-full-player-comparison.json).

## Pozostałe połączenie

1. Złożyć początek006E2F20 z rolą, umiejętnościami, historią i taktyką na
   jednym rzeczywistym kontekście wejściowym; zachować wszystkie gałęzie
   nieobsługiwane jako jawne granice.
2. Połączyć rzeczywisty0062ED70/0062C680 i korektę urazu po006E5232, premie
   kapitana/preferencji drużyny oraz końcowe wagi i wynik. Nie pomijać
   efektów mutable recovery tylko dlatego, że test matematyki jest czysty.
3. Podłączyć rzeczywistą macierz ocen do sprawdzonego006E2000, następnie
   zapisy slotów/zmian, bramkarza i006E1AA0.
4. Nagrać nowy mecz od kickoffu z `--coach-history`. B nie ma AE236C/B74350;
   osobny zrzutFT1022 nie może uzupełnić jego wejścia.

Odczyt GUI CrossOver powiódł się po długim oczekiwaniu; próba otwarcia
samego okna izolowanej gry zakończyła się timeoutReached;
nie rozpoczęto ani nie uzbrojono nowego tracera. Skrót cm-analysis został
sprawdzony: wskazuje wyłącznie build/runtime-game/cm0102.exe z -windowed
-seed12345 -nonetwork. Brak aktywnego tracera z tej kontynuacji.

[Archiwum](fixtures/loop-g2-coach-score-components-2026-11-09.zip),
[manifest](experiments/loop-g2-coach-score-components-archive-2026-11-09.json).
Poprzednie15 archiwów G2 pozostaje zachowanych.
