# Dwadzieścia pełnych obiegów i przejście do stanu7 — 2026-10-30

**20 pełnych /21 podjętych /55 żądanych** wywołań roota bez resetu,
jeden proces oryginału i jeden stan portu. Cała arena1 MiB i **15834
uporządkowane RNG bez różnic** do006FA482. Poprzedni utrwalony wynik:
17 pełnych /13659 RNG. **Punkty3–4 oraz G2/G3 pozostają otwarte.**
Dwadzieścia wywołań roota nie jest dowodem20 akcji tej samej klasy wymaganych
przez G3 ani odbiorem55 jednostek.

## PrzejęcieNULL w fazie4

Osiągnięte006F979B dotyczy slotu5/2000504C, NULL przeciwnika, zapisanej fazy4
oraz frame40=0. Po set_carrier, zapisie komendy, kosztów i korekcie player+19C
oryginał przechodzi z006F9A81 wprost do006F9CC9. **Pomija dwa RNG porównania
oceny z200 i zawsze wywołuje off-ball.** Nie jest to ścieżka216E z flagą1.
Istniejący adapter przejęcia zachowuje dotychczasowe zachowanie innych faz.
Cała arena i13659 RNG są zgodne przed rzeczywistym call007103E0.

Włączenie istniejącego off-ball i suffixu pozwala zakończyć osiemnasty obieg.
Następny dispatcher dochodzi do0071373A przy fazie255 i statusie innym niż16.
Punkt pomiaru znajduje się po MOV BL,2, przed wspólnym odczytem statusu.
Nie wolno zastępować5 bajtów od00713738: wewnętrzny skok do0071373A trafiłby
w środek takiej łatki. Harness weryfikuje i zastępuje pełne7 bajtów od3A.

PrzyNULL wyboru native nie zapisuje trzech wyjść command/x/y. Ich fizyczne
bajty mogą pochodzić z poprzedniego dispatchera; na tym punkcie nie są
porównywane jako zainicjalizowane wyjścia. Wciąż porównywane są rzeczywista
arena, RNG, wynikNULL i używane pola ramki. Nie podstawiono tych starych
bajtów do modelu.

## Faza255 i komenda62 bramkarza

Gałąź00713738 ustawia decyzję2. Dla osiągniętego statusu i trybu kieruje ona
do już połączonego0070EC80. Krótki powrót selektora przy fazie−1/cache jest
obsługiwany z wyjściamiNULL, właściwym ryzykiem i powrotem callera. Warianty
wymuszające decyzję3 zachowują granicę00713769. Dziewiętnasty obieg kończy się.

Następne006FA490 z callera007137AC: slot20/20006A6E, strona1, pozycja(3,10),
kąt180, status16, argumenty(255,0). To rodzina z BL=1 i flagami12/13/14=0.
Adapter przyjmuje tylko side1, y>9, x2..6, kąt140..220, caller7137AC,
phase255 i variant0. Trzy RNG(5,3,3) wyliczają cel(2,3). Komenda62 pochodzi
z rzeczywistego testu arena+8EA9=255. Skok006FAA15 pomija midpoint.
Siedem argumentów na006FAB59 i14925 RNG są zgodne z oryginałem.

Komenda62 używa domyślnej tablicy rankingu akceptacji, komentarza2134 i
odrębnej rodziny lotu piłki, współdzielonej z komendą9: pierwszy RNG(35),
warunkowy RNG(2), dodatkowa faza+2, a w skanowaniu ten sam wybór trybu4/5.
Przy fazie−1/cache selektor akceptacji zwracaNULL bez kandydatów; połączono
ten rzeczywisty powrót z dalszym ryzykiem. Dwudziesty obieg kończy się.

## Pełny lookup i komentarz1F78

W kolejnym wywołaniu zwykły caller006FA250 osiąga006CFD70 po akceptacji
komendy31. Poprzedni adapter przyjmował tylko krótki pusty lookup. Nowy
odcinek używa istniejącego pełnego player_lookup: rzeczywiste argumenty
side/sourceY/targetY/exclude0, zewnętrzny rekordF5B6+29 i wspólne RNG.
Kontrolny punkt przed call ma15828 RNG. Wybrany gracz i wszystkie skutki
lookup są obliczone z surowej areny.

Osiągnięty wynik niezerowy uruchamia RNG od dwukrotności kwadratu odległości
wybranego gracza od bramki. Rzeczywisty draw jest niezerowy, więc oryginał
wybiera komentarz1F78. Argument player pochodzi z wyniku lookup, a side ze
źródła akcji. Arena, argumenty i15832 RNG są zgodne przed006FA3FB.
Alternatywny draw0 z wywołaniem006BB9A0 pozostaje granicą006FA329.

Podłączono istniejącą kolejkę komentarza i moduł boundary_state7_apply.
Po nim zgodne są: licznikF5CA+side*36, statystyka znalezionego gracza+13,
dekrement źródła+1, pozycja piłki, stan7 i zmiana strony. **Pomiar kończy się
na006FA482 przed ostatnim zapisem zerującymF582.** Opcja defer_carrier_clear
pozwala zatrzymać helper dokładnie przed tą instrukcją; jego dotychczasowi
callerzy domyślnie nadal zerująF582. Pięć wcześniejszych testów helpera
przechodzi bez różnic. Osiągnięty prefiks sprawdzono ponadto natywnie na całej
arenie, wraz z15834 RNG.

## Kolejna praca i dowody

Nie ma potwierdzenia zgodności po006FA482. Wcześniejsza próba wykonania dalej,
z zerowaniemF582 i powrotem, doszła w prywatnym oryginale do błędu odczytu
na006CF257, adres00A15F88. Disassembly pokazuje w tym miejscu indexed FLD z tablicy odległości
00A15E44; zakres instrukcji tego helpera nie jest objęty dotychczasową
relokacją. Następny krok to rozszerzenie relokacji i ponowny pomiar. Nie przeniesiono wyniku tej próby do akceptacji portu.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| free-phase4-prefix |17/18|13659|006F9CC9|
| free-phase4-complete |18/19|14394|0071373A|
| phase255-route |19/20|14922|006FA490|
| phase255-target |19/20|14925|006FAB59|
| phase255-complete |20/21|15828|006CFD70|
| parent-lookup |20/21|15832|006FA3FB|
| parent-state7 |20/21|15834|006FA482|

Każdy punkt powtórzono na końcowych źródłach wraz z kontrolą neutralności
obserwatora. **241/241 regresji pętli PASS**. Kontrolowane przekłamania:
**54/103/51/59/56/61/56 wykrytych**; nieaktywne deskryptory są wydzielone w raportach.
Archiwum pętli: **1329 surowych plików /168 etykiet**, rejestr384 kontroli.
Czyste odtworzenie siedmiu archiwów: **1838 plików surowych /911 pochodnych**,
zgodne SHA256; różniące się lokalne pliki pozostają chronione. Dokładne wyniki regresji, przekłamań i czystego odtworzenia:
[raport integracji](experiments/phase255-continuation-integration-20261030.json),
[regresja](experiments/regression-phase255-loop-batch-2026-10-30.json),
[czyste odtworzenie](experiments/loop-phase255-clean-restore-20261030.json).

To ten sam jawny wariant złożony: wcześniejsze zatrzymane wejście roota plus
osobno zachowane odczyty kalendarza/klubów/story. Nie wykonano nowych pomiarów
live. Oryginalny EXE, runtime EXE, test.sav, tablica RNG i wejście zachowują
poprzednie SHA256.
