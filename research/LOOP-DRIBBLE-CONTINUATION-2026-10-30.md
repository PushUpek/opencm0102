# Siedemnaście pełnych obiegów po włączeniu0070EC80 — 2026-10-30

**17 pełnych /18 podjętych /55 żądanych** wywołań roota bez resetu, jeden
proces oryginału i jeden stan portu. Cała arena1 MiB i **13659 uporządkowanych
RNG bez różnic**. Poprzedni utrwalony wynik:14 pełnych /11488 RNG.
**Punkty3–4 oraz G2/G3 pozostają otwarte.**

## Decyzja2 i0070EC80

Tablica00713769 kieruje decyzję2 na007139C9: call0070EC80 z argumentem0,
a po powrocie zapis player+198=16. Rzeczywiste źródło to slot7/200053C8.
Włączono istniejące moduły prefiksu zmęczenia i dalszych losowań. Argument0
pomija korektę strony. Źródło porównywane jest z rzeczywistym F582;
odrzucenie tożsamości zachowuje prawdziwy powrót z zapisem16 przez callera.
Po prefiksie BP=53, DI=313 i11491 RNG są zgodne z oryginałem.

Połączono selektor kind16 z rzeczywistą siatką komórek, flagami taktyki,
rolami, metadanymi oraz relacjami uczestników. Wykonuje istniejące moduły
współczynnika, bramki, cover/ahead, flag, score, klasyfikacji, końcowej oceny,
redukcji i efektu energii wybranego gracza. Nie podstawia zarejestrowanego
wyniku. Pierwszy wynik toNULL po11503 RNG. Sześć wyjść selektora jest jawnie
zerowanych przy nowym wywołaniu.

ObsługaNULL wykonuje rzeczywiste ryzyko, korektę liczników/oceny i komentarz
1F40. Zapytanie006C3A00 liczy ważonych graczy własnej drużyny; nie jest
zapytaniem006BD5B0 o wolną drogę. Ta różnica została ujawniona i poprawiona
przez porównanie oryginału. Komentarz1F40 oraz cała arena i11509 RNG są zgodne
przed0071024E. Podłączono kolejkę, wyzerowanie fazy i powrót do dispatchera.
Piętnasty obieg kończy się w tym samym stanie.

## Wybrany przeciwnik i ponowne użycie wspólnego wyniku starcia

Następne wywołanie wybiera20007324 (slot25), score30, command33,
wyjścia flag/out1/out2=0/2/2; BP źródła109, DI313. Stan po efekcie wyboru
oraz12156 RNG są zgodne. Wydzielono wspólny adapter ryzyka dla dwóch graczy
z istniejącej obsługi odbioru; obaj callerzy podają swoje rzeczywiste komendy.
Dla dryblingu są to16/33. Powrót0070EDA6 ma12162 RNG i zgodną arenę.

Podłączono istniejący action_post_direction: rzeczywisty RNG(5) jest niezerowy,
więc osiągnięta gałąź pomija006CFC60. Wykonuje status/statystykę przeciwnika,
koszt zależny od roli, utrzymanie posiadania przez źródło, aktualizację ocen
oraz busy przeciwnika. Komentarz216D i powrót pozwalają zakończyć szesnasty
i siedemnasty obieg. Alternatywna gałąź006CFC60 pozostaje jawną granicą:
nowy adapter nie zna początkowej wartości outputu frame28 i jej nie zgaduje.
Opcja stop_before_direction ma domyślną wartośćfalse dla wcześniejszych
użytkowników modułu.

## Dalszy bonus rankingu i pierwsza nowa granica

Po siedemnastym pełnym obiegu osiemnaste wywołanie osiąga00712EAF. Dodano rzeczywistą arytmetykę x87: field95^3, trzy razy signed
player+29 i10000−frame30, potem RNG i dodanie do frame14. Domena potęgi
pozostaje ograniczona do precision53 i dokładnych całkowitych f32 w0..32,
jak we wcześniejszym adapterze tego samego rodzaju potęgi.

Po call RNG argument nadal leży na stosie: odczyt[esp+18] oznacza frame14,
a nie frame18. Pierwsze porównanie wykryło ten błąd przesunięcia. Po poprawce
frame14=4364 oraz13562 RNG są zgodne na00712EFE. Rejestr rankingu jest
przeładowany z frame30 tak jak EBX oryginału.

Dalsza pętla osiąga **006F979B: źródło slot5/2000504C, wybranyNULL,
zapisana faza4 i flaga frame40=0**. To inna rodzina niż wcześniejsza ścieżka
czystego toru z flagą1 i komentarzem216E. Native harness zatrzymuje się
przed set_carrier tylko dlaNULL/fazy4/frame40=0; wcześniejszy punkt kontrolny
czystego toru nie może przechwycić tego wariantu. **Osiemnasty obieg jest
częściowy.**

## Punkty kontrolne

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| dribble-entry |14/15|11488|0070EC80|
| dribble-random |14/15|11491|0070ED5F|
| dribble-target |14/15|11503|0070ED8C|
| dribble-post |14/15|11509|0071024E|
| dribble-complete |15/16|12156|0070ED8C|
| dribble-risk |15/16|12162|0070EDA6|
| dribble-resume |17/18|13561|00712EAF|
| dribble-strong |17/18|13562|00712EFE|
| dribble-strong-complete |17/18|13659|006F979B|

Każdy punkt powtórzono na końcowych źródłach. Dwa wykonania i kontrola
neutralności obserwatora są identyczne. Nowe próby przekłamań obejmują domenę
adaptera, surowy skill źródła, energię drugiego gracza i domenę nowego bonusu.
Zmiana aux+2D drugiego gracza, która nie wpływa na osiągnięty wynik bez
zdarzenia, jest wykazana jako nieaktywna; nie jest liczona jako wykryta.

Niezależna regresja istniejącego modułu action_post_direction:
**24576 przypadków,36673 RNG,469 przekłamań odrzuconych,0 różnic**.
Obejmuje też jego wcześniejsze ścieżki kierunku; nie oznacza osiągnięcia ich
w nowej ciągłej pętli.

Regresja pętli: **234/234 PASS**. Kontrolowane przekłamania dziewięciu punktów:
**49/52/58/55/58/59/96/97/53 wykrytych**, po jednym nieaktywnym zakresie;
od punktu ryzyka dodatkowo nieaktywny wpływ aux2D opisany wyżej.
Archiwum pętli: **1273 surowe pliki /161 etykiet**, rejestr377 kontroli.
Czyste odtworzenie siedmiu archiwów: **1782 pliki surowe /883 pochodne**,
zgodne SHA256; odtworzenie chroni różniący się lokalny plik.

Dokładne wyniki regresji pętli, przekłamań i czystego odtworzenia:
[raport integracji](experiments/dribble-continuation-integration-20261030.json),
[regresja pętli](experiments/regression-dribble-loop-batch-2026-10-30.json),
[czyste odtworzenie](experiments/loop-dribble-clean-restore-20261030.json),
[moduł wyniku starcia](experiments/action-post-direction-result.json).

Źródło pozostaje tym samym jawnym wariantem złożonym: zatrzymane wcześniej
wejście roota oraz osobno zachowane późniejsze odczyty kalendarza/klubów/story.
Nie jest to nowy równoczesny pomiar live. SHA256 oryginalnego EXE, runtime EXE,
test.sav, tablicy RNG i pliku wejściowego pozostają bez zmian.
