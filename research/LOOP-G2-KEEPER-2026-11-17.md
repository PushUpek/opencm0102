# G2 — bramkarze, odświeżanie krycia i własne HT, 2026-11-17

**G2 pozostaje otwarta.** Osobny przebieg17a ma495 pełnych obiegów i381042 zgodnych RNG z częścią495,
granica006E1AA0 przed doborem formacji.991 pełnych próbek kończy się
na wejściu495 przed nową kontynuacją. Model przeszedł własną przerwę:
status4 wroot380,clock495,period990, a następnie27 pełnych obiegów drugiej
połowy. Okno408 ma313415 zgodnych RNG wewnątrz obiegów i816 zgodnych
próbek kolejki. Kontrola pełnych rekordów zawodników jest osobnym raportem.
Nie jest to zgodność końcowej areny ani własne FT.

## Kolejne ścieżki tego samego wejścia

| Możliwość | Pełne obiegi | Zgodne RNG z częścią następnego | Pełne próbki do wejścia następnego |
|---|---:|---:|---:|
|125|93|72084|187|
|126|153|117860|307|
|127|171|132471|343|
|128|181|139613|363|
|129|340|262428|681|
|130|340|262435|681|
|131|341|262629|683|

125 odtwarza normalną odpowiedź bramkarza0070A910 dla obsługiwanej gałęzi
bez ponownej próby. Próg pochodzi z własnych rng2000/rng1000, signed8
intensywności i rzeczywistego binary32 dystansu. Wynik klasyfikuje własny
kod; natywna ocena bramkarza nie jest wejściem replay. Gałęzie strzału
celnego i dalszego odbicia w0070A910 zachowują jawne granice.

Osobny oracle wykonuje oryginalny próg z rzeczywistym FTOL i klasyfikator:
**393216 przypadków,0 różnic**, wszystkie65536 wartości signed16,
obydwa style, PC24/53/64. Powtórka identyczna, CW/TOP zachowane,
3 mutacje wykryte. To walidacja komponentu liczbowego, nie całego bramkarza.
[Raport](experiments/goal-line-keeper-2026-11-17.json).

126 obejmuje wybicie obrońcy po niskim wyniku kontroli: rzeczywiste
006CD770, busy zastąpione własnym rng, bonus120/240 i dodatkowe rng7
przed opcjonalnym1F41.127 kontynuuje niski pojedynczy faul, zachowując
zainicjowany w oryginale współczynnik1.5, następnie komentarze drużyny,
skalowanie i karę25.128 odtwarza dodatkowe komunikaty drugiego faulu;
ścieżka usunięcia zawodnika nadal kończy się przed006CDA20.

129 czyta klub meczu również wtedy, gdy zawodnik nie ma powiązania
004CF5F0. Włącza też wybór2130/2131/1F80 akcji52 według rzeczywistego
dystansu i celu. Pierwsze nieudane wersje zachowano w raportach
before-message i before-role-id.

## Błąd identyfikatora w kryciu

006BBFE1 ładuje wskaźnik staff zplayer+69, ale005B591A dereferencjonuje
go i zapisuje identyfikator. Port refresh_role_slots kopiował sam adres.
Naprawiono obie wersje adaptera i przypadki regresji tak, aby wskaźnik
oraz przechowywany identyfikator były różne. Nie przenoszono natywnych
wyborów krycia. Po poprawce model przeszedł z181 do340 pełnych obiegów,
a681 pełnych próbek jest zgodnych.
[Regresja](experiments/g2-role-id-regression-2026-11-17.json),
[pełne rekordy129](experiments/g2-formation-20261117a-coach129-full-player-comparison.json).

## Własna bramka i doliczony czas

130 wywołuje0070C040 dla własnej strony.006CD9EB przekazuje literal1.0;
przekazujemy tę stałą, a nie dystans poprzedniej akcji. Wspólna odpowiedź
00700420 indeksuje tablicę odległości przez różnice współrzędnych:
piłka tuż poza linią jest dozwolona. Ogólna walidacja współrzędnych boiska
odrzucała takie wejście po trzech zgodnych losowaniach.

131 obsługuje zwykłe odbicie dla całkowitego ilorazu62..71 i oceny<=260:
1FE6,bonus140,własne rng3,006CD770 z zerowym rozrzutem,211B i1CD=1.
Pozostałe obrony, pochwały, rożny i gol mają jawne granice.
00704B02 jest natychmiastowym epilogiem strzału; po ustawieniu wznowienia
wracamy do rzeczywistego wywołującego dispatchera.

132 emituje21C1 z signed added_ticks/11 i minimum2, ustawia znacznik
8D48/49. Renderer rozpoznaje<N>: tabela skoków prowadzi do006D822B,
a następnie tego samego formatowania dziesiętnego co<d>. Ta ekspansja
nie wykonuje pomiaru nazwy ani losowania. Oryginał006C8C8E skraca również
granicę konkursu bramkarza do signed16;77770 staje się12234.

## Dowód przerwy i ograniczenia

[Okno408](experiments/g2-formation-20261117a-coach132-prefix408-window.json)
zachowuje dokładnie początkową arenę132, nagrane pary wejście/wyjście
oraz RNG do końca407. Narzędzie wymaga dokładnie jednego AL4 i sprawdza
przejścieclock495/period495→990. Status4 musi odtworzyć sam model.
[Regresja okna](experiments/g2-keeper-ht-prefix-regression-2026-11-17.json).

Krótsze okno nie ma natywnego rejestru zdarzeń na swoim wyjściu.
Do porównania pełnych rekordów używa więc wyłącznie identycznego pakietu
wejściowego registry-input, zweryfikowanego bajtowo z początkiem pełnego
pakietu. Rejestr zFT nie jest stanem końcowym okna408. Nie zmieniamy
wyniku silnika ani nie podajemy mu natywnego stanu po przerwie.

Stary16a zachowuje210 pełnych obiegów/165068 RNG i421 zgodnych pełnych
próbek; granica006E1AA0 nadal poprzedza dobór formacji. Dane statystyk45
formacji z nowego17a nie są przenoszone do16a. Natyw17a pozostaje788
obiegów/1576 próbek; pierwsza rzeczywista zmiana zawodnika wroot495.
Własne FT, pełny wybór formacji i końcowa arena nadal wymagają dowodu.

133 dodaje porównanie własnego rng(FTOL[source95]) z rng30 i wybór2173/1F4A
w ścieżce18. Po006CD770 trzeba wykonać006CD490 również wtedy, gdy piłka
ominęła bramkarza. Brak tego wywołania ujawnił się wroot494 jako brak
natywnego rng3 filtra1F84→1F75. Poprawka doprowadziła model do495.
[Gate133](experiments/g2-formation-20261117a-coach133-gate-check.json),
[991 pełnych próbek](experiments/g2-formation-20261117a-coach133-follow-full-player-comparison.json),
[okno495](experiments/g2-formation-20261117a-coach133-prefix495-window.json),
[816 pełnych próbek i czyste wyjście okna408](experiments/g2-formation-20261117a-coach132-ht-prefix408-input-registry-full-player-comparison.json).
