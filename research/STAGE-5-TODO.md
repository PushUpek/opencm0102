# TODO zamknięcia etapu 5 — pojedynczy mecz

Stan: 2026-10-21. Zakres i bramka wynikają z [punktu 5 planu](PLAN.md).
Ta lista dotyczy całego etapu; krótsze serie wykonawcze są w
[PROGRESS.md](PROGRESS.md). Zamknięcie serii nie zamyka etapu.

## Najbliższa seria wykonawcza — 2026-10-21

Punkt wyjścia: samodzielny port i ciągły oracle `007110BB..007118EA`
są gotowe w opisanej domenie. Live do tej granicy jest zgodne, ale nie
uruchomiło nowych korekt dystansu. Następny blok `007118EA..00711A87`
ma już osobny oracle/port oraz ciągłą integrację od `007110BB` z obiema
krawędziami wyjścia. Nowa granica ma 32 zgodne wejścia live; wcześniejsze wyjście i korekta +4000 pozostają niezaobserwowane.

Kolejność wykonania poniżej; punkty 1 i 2 można przeplatać, jeśli szukanie
rzadkiej gałęzi live nie daje trafień. Brak trafień pozostawia lukę otwartą.

- [ ] **1. Domknąć aktywne live korekt dystansu (otwarty punkt 20).**
  Najpierw potwierdzić bieżący proces, izolowaną kopię EXE i fazę meczu;
  stan z poprzedniego raportu nie określa obecnej minuty ani spotkania.
  Dobrać scenariusz na podstawie strażników: tryb 2 i dodatni dystans dla
  power oraz zerowy dystans tabeli i exact count 1 dla drugiej korekty.
  Jeśli potrzebny filtr, wybierać rzeczywiste wejścia bez nadpisywania stanu.
  Odbiór: rzeczywiste trafienia `007117BF`, `00711896`, `007118AF`, aktywny
  zapis double `frame+9C` i obliczenie `frame+14`; dwa identyczne replaye,
  zero różnic i potwierdzone przywrócenie instrukcji. Osobno raportować
  trafienia każdej gałęzi, również jeśli korekta netto wyniosła zero.
  [Strażniki](functions/decision-distance-adjust.md),
  [dotychczasowe live](functions/decision-distance-live-20261021.md).
- [x] **2. Domknąć `00600A50 → 006D42A0`.**
  Z Ghidry i bajtów EXE ustalić konwencję, pełny osiągalny graf, odczyty,
  zapisy i ewentualny RNG. Wydzielić jawny kontrakt wejść, potem oryginalny
  oracle i port Odin, bez podawania gotowego wyniku helpera jako wejścia.
  Odbiór: porównanie rzeczywistych wyników i skutków, obu stron, typów
  fixture 1/9/innych, bitu 0x4000 oraz byte 3/4/innych; powtórzenie
  i wykrywane mutacje. Dodatkowe przypadki wynikają z analizy `00600A50`.
  [Znany kontrakt](functions/decision-late-gate.md).
  Wynik: 32 768 przypadków / 65 536 porównań, 0 różnic; bazowy i obserwowany
  oryginał identyczne, powtórzenie zgodne, 14 klas mutacji wykrytych.
  [Pełny kontrakt i ograniczenia](functions/decision-eligibility.md).
- [x] **3. Oracle i port `007118EA..00711A87` z dwoma wyjściami.**
  Objąć signed zegar i próg `trunc(clock/11) > draw+70`, strażniki,
  trzy uporządkowane miejsca RNG, rzeczywisty `006CE310(mode=1)` i aliasy
  pięciu wyjść ramki. Zbadać żywotność rejestrów na obu krawędziach.
  Odbiór: pełna ramka, PRNG, zapisy zależności, zawijanie `+14`, byte `+5F`,
  wybrany adres wyjścia i ESP+0 albo ESP−4 zgodne; testy granic,
  powtórzenie i mutacje. Wcześniejszą ścieżkę kończyć przed `007139CB`
  z jawnym PUSH 1; wykonanie `0070EC80` jest osobnym punktem 6.
  Wynik: 24 576 przypadków / 25 017 RNG, 0 różnic; 51 wcześniejszych
  wyjść, 18 korekt, identyczne powtórzenie, 17 klas mutacji wykrytych.
  [Kontrakt i raport](functions/decision-late-gate.md#port-i-oracle--2026-10-21).
- [x] **4. Złożyć ciągły dispatcher od `007110BB` z nowym blokiem.**
  Najpierw uzgodnić żywotność rejestrów: poprzednia granica eksportuje BL,
  osobny nowy blok pełny EBX; nie zakładać zgodności wyższych bitów.
  Zachować jeden stan PRNG, pełny stan po wcześniejszych krokach oraz
  rozróżnienie zwykłego i wcześniejszego wyjścia. Rozszerzyć format i
  porównywarkę o wymagane dane; brak zależności ma przerwać replay.
  Odbiór: bazowy i obserwowany oryginał zgodne, samodzielny Odin zgodny,
  oba wyjścia pokryte, powtórzenie identyczne, mutacje wykryte;
  regresja poprzedniej granicy i helperów zmienionych przy integracji.
  Wynik: 576 przypadków / 18 118 RNG, 0 różnic; 51 wcześniejszych wyjść,
  18 korekt, 35 klas mutacji wykrytych i trzy odrzucenia brakujących danych.
  W 576 wejściach potwierdzono zmianę scratch bez zmiany kontraktu oraz
  rzeczywistą deltę ESP. BL zawsze porównywane, wyższe bity EBX jawnie
  maskowane na pominiętych ścieżkach. Regresje dwóch granic po 432 przypadki
  zgodne. [Kontrakt i raport](functions/decision-late-step.md).
- [x] **5. Rozszerzyć tracer i zebrać aktywne live nowego bloku.**
  Najpierw kontrolowany self-test obu wyjść, następnie pełne rzeczywiste
  wejścia i replay. Szukać końcówki meczu według progu zegara, nie samego
  widoku minuty. Raportować osobno przejście strażników, każde nowe RNG,
  helper, zapisy i wcześniejszą krawędź.
  Odbiór: zgodne aktywne przebiegi, dwa replaye i cleanup wszystkich
  uzbrojonych miejsc; niezaobserwowane ścieżki pozostają jawną luką.
  Wynik: self-test 6 wejść / 400 RNG, oba wyjścia i dwie korekty;
  live 32 wejścia / 977 RNG, w tym nowe miejsca 25/9/9, po 4 wywołania
  obu helperów, zero różnic i identyczne powtórzenie. Cleanup 87 miejsc
  potwierdzony. Live: 0 wcześniejszych wyjść i 0 korekt +4000 — luka
  pozostaje otwarta, podobnie jak punkt 1.
  [Raport i ograniczenia](functions/decision-late-live-20261021.md).
- [x] **6. Przejść od decyzji do pierwszego wykonania akcji — wybór granicy.**
  Rozpoznać `007139CB → 0070EC80`, zapis `source+198=0x10`, epilog
  oraz zwykłą kontynuację od `00711A87`. Ustalić graf zależności i wybrać
  najmniejszą pełną granicę wykonania z rzeczywistymi skutkami.
  Odbiór planowania tej granicy: kontrakt wejść/wyjść, wszystkie osiągalne
  zależności, zapisy, RNG i warunki zakończenia. Potem oracle → port →
  integracja → live. Nie nadawać akcji znaczenia wyłącznie z kodu 0x10.
  Wynik planowania: obie krawędzie, thiscall/RET4 i epilog rozpoznane;
  graf 0070EC80 ma 1788 instrukcji, 5 tablic skoków, 72 wywołania do
  21 celów i 27 miejsc RNG. Uzupełniono 117 instrukcji brakujących w ciele
  funkcji Ghidry. Wybrano prefiks 0070EC80..0070ED1F z wyjściem odrzucenia
  źródła; kompletna zależność tego prefiksu obejmuje ftol, PRNG i mały
  łańcuch z punktu 7. Pełny graf przechodni reszty akcji pozostaje otwarty
  w punkcie 10. [Kontrakt i audyt](functions/decision-execution.md).
- [x] **7. Oracle i port 006BB950 → 00716450 dla mnożnika akcji 2,25.**
  12 288 przypadków / 491 520 porównań pól / 158 256 wywołań helpera,
  zero różnic. Obie strony, PC24/53/64, signed record+5D, limity i ujemne
  zero; bazowy/obserwowany oryginał oraz powtórzenie zgodne, 6 klas mutacji
  wykrytych. Tylko +1A2 może zmieniać się w arenie. Brak live i pełnej akcji.
  [Raport](experiments/action-side-adjust-result.json).
- [x] **8. Oracle, port i integracja prefiksu 0070EC80..0070ED1F.**
  Sprawdzić pierwsze RNG przed strażnikiem tożsamości, oba wyjścia,
  argument 0/1/inny, zmianę przeciwnej strony i własnego licznika +8D46,
  zawijanie bajtu, pełny fizyczny kontrakt ramki/rejestrów oraz wejścia
  z poprzedniego dispatchera. Nie zastępować helperów gotowymi wynikami.
  Wynik: 12 288 samodzielnych wejść / 12 288 RNG, 0 różnic; 4098 odrzuceń,
  2646 zerowych granic i 258 zawinięć licznika, 17 mutacji wykrytych.
  Integracja od 007110BB: 52 wejścia / 4741 RNG, 24 rzeczywiste wywołania
  prefiksu i zawinięcia licznika, 0 różnic. Powtórzenie, 52 próby scratch,
  24 odrzucenia brakujących danych i 17 mutacji zgodne.
  [Raporty i zakres](functions/decision-execution.md#implemented-prefix-and-both-edge-composition--2026-10-21).
- [x] **9. Oracle i port zwykłej kontynuacji 00711A87..00711B1A.**
  Objąć float +18, double 3,0, signed korektę +44, role 006C38C0,
  +10A/+9D i korekty +14/+10. Zweryfikować x87, żywotność scratch,
  brak RNG i połączenie z obiema dotychczasowymi maskami EBX.
  Wynik: 24 576 przypadków / 1296 obliczeń x87, pełna ramka i wynik f80
  zgodne; 8 mutacji wykrytych, NaN i nieskończoności porównania pokryte.
  Cały krok obu krawędzi: 52 wejścia / 4741 RNG / 0 różnic, 28 zwykłych
  przejść (20 obliczeń) i 24 prefiksy akcji; maski EBX FF ×2 i FFFFFFFF ×26
  na normalnej krawędzi, 13 mutacji wykrytych. Brak nowego live.
  [Raport](experiments/decision-branch-step-result.json).
- [ ] **10. Domknąć pozostały graf wykonania 0070EC80 i epilog.**
  - [x] Samodzielny port rzeczywistego zwalniania listy 0068D040:
    4096 przypadków / 117860 rzeczywistych zwolnień / 0 różnic;
    kolejność payload→node, null payload, count/tail/extra zachowane,
    stos/rejestry/CW/TOP i prywatna sterta sprawdzone. Oracle CRT mode=0;
    tryby 2/3 i integracja z własnością listy dispatchera pozostają otwarte.
  - [x] Zależność 007165B0: niezależny port x87, 73728 przypadków,
    signed byte -128..127, PC24/53/64, null/equal/different pointers,
    0 różnic; pełny oryginalny helper z ftol/RET4, 8 mutacji wykrytych.
    [Kontrakty i granice](functions/action-lifecycle-and-factor.md).
  - [x] Ograniczona ścieżka 0062ED70→0062C680 i 0062ECE0: rzeczywiste
    odświeżanie rekordu bez klubu/aktywnego urazu, daty i ich cache,
    signed narrowing/x87 oraz wybór wiersza po odświeżeniu. 49152 przypadki /
    24566 odświeżeń / 0 różnic, PC24/53/64, powtórzenia zgodne,
    21 mutacji wykrytych; zero RNG w tej warunkowo zamkniętej ścieżce.
    Zachowano oddzielny globalny limit id i manager+8 oraz ścisłe index>limit.
    [Kontrakt i raport](functions/recovery-refresh.md).
  - [x] 006D0980→007160E0 dla osiągniętego ujemnego code byte:
    pełne zapisy/RNG i RET16, 24576 przypadków / 46399 RNG / 0 różnic,
    14787 dopuszczeń; alias other=source, zawijanie word+31, dziedziczona
    flaga, obie wartości settera, 0..4 RNG i PC24/53/64. Powtórzenie zgodne,
    31 mutacji wykrytych. [Kontrakt](functions/action-event.md).
  - [x] Dodatnie kody 006D0980: port 0062BE00 z rzeczywistą alokacją listy,
    pierwszym dopasowaniem, kursorem i signed scalenie code/severity.
    16384 przypadki / 13312 alokacji / 157696 zwolnień / 0 różnic.
    Pełne 006D0980→0062BE00: 12288 przypadków / 9216 rejestracji /
    22680 RNG / 0 różnic; 46 mutacji wykrytych, regresja ujemnych kodów
    bez zmian. Oryginalny CRT mode=0, udane alokacje; tryby 2/3 i błędy
    alokacji poza kontraktem. [Kontrakt](functions/event-registration.md).
  - [x] Prefiks severity 006CFE10..006CFEAC i pełna ścieżka bez obu graczy
    przez oryginalny RET20: 24576 przypadków / 115917 uporządkowanych RNG /
    0 różnic, PC24/53/64; 12288 pełnych pustych powrotów. Wszystkie 10
    miejsc, 4..10 losowań (bez niemożliwego 9), 510 zerowych granic,
    11256 zawinięć indeksu; powtórzenia zgodne i 27 mutacji wykrytych.
    Zależność 0062EC00: signed indeks ×13, 1024 przypadki obejmujące
    wszystkie bajty i ignorowane starsze bity argumentu / 0 różnic.
    [Kontrakt i ograniczenia](functions/action-severity.md).
  - [x] Ciągły prefiks → lookup/refresh → ryzyko pierwszego gracza,
    006CFE10..006CFFBE: 24576 przypadków / 125133 RNG / 0 różnic,
    PC24/53/64, 9216 rzeczywistych odświeżeń i 9216 aktywnych wierszy.
    Oryginalne lookup/date/class/hint/ftol bez podstawiania odpowiedzi;
    zapisy f32 przed mnożnikiem hint, signed severity wrap, rzeczywiste
    zmiany wiersza/scratch. 2617 tripletów zależnych od PC, zgodne
    powtórzenie i 38 mutacji wykrytych. [Kontrakt](functions/action-first-risk.md).
  - [x] Ryzyko drugiego gracza i ciągłe 006CFE10..006D00DB:
    24576 przypadków / 131979 RNG / 0 różnic, PC24/53/64. Gałąź według
    info+2D pierwszego, operand drugiego; 1024 rozróżniające przykłady.
    Brak drugiego, osobni gracze, ten sam gracz i wspólne metadata:
    po 6144 przypadki; kolejność lookup/RNG/date scratch i 4608 trafień
    cache po wspólnym odświeżeniu. Powtórzenia zgodne, 42 mutacje wykryte;
    regresja pierwszego gracza zachowuje identyczny korpus.
    [Kontrakt i granice](functions/action-pair-risk.md).
  - [x] Wczesne zdarzenie niskiego +4D: ciągłe ryzyko obu graczy →
    oryginalne 006D0980(-1,0,source,null) → rzeczywisty RET20 006D0104.
    24576 przypadków / 163518 RNG / 0 różnic, PC24/53/64; 15360 pełnych
    powrotów (6873 dopuszczenia, 8487 odrzuceń), 9216 zatrzymań przed
    normalnym wyborem. Ścisły próg 4000, pełne zapisy/aliasy, 13746
    zerowych granic, 6144 ignorowane NaN D5; 42 mutacje wykryte,
    powtórzenia zgodne. [Kontrakt i granice](functions/action-low-event.md).
  - [x] Izolowany selektor pierwszego gracza przy niezerowej fladze:
    006D011B → próg f32*10 / signed-low32 __ftol → kod 1..5.
    49152 przypadki / 65608 RNG / 0 różnic, PC24/53/64; wszystkie bajty
    klasy i severity, obie oryginalne tablice skoków i pełne ślady RNG.
    2048 tripletów zależnych od PC, powtórzenia zgodne, 36 mutacji wykrytych.
    Granica przed helperem, bez rejestracji i ciągłego prefix/risk.
    [Kontrakt i granice](functions/action-single-selection.md).
  - [x] Ciągłe 006CFE10 → oba ryzyka → selektor przy niezerowej fladze
    i obecnym pierwszym graczu → rzeczywista dodatnia rejestracja/efekty
    → wszystkie sześć oryginalnych RET20 tej gałęzi. 24576 przypadków /
    156996 RNG / 0 różnic, PC24/53/64; 120 rejestracji wszystkich pięciu
    kodów, 24 dopisania, 96 scaleń, 51 prawdziwych alokacji. 27 przykładów
    odróżnia poprawne efekty po scaleniu severity; aliasy i pełne zwalnianie
    list sprawdzone; powtórzenia identyczne, 69 mutacji wykrytych.
    [Kontrakt i granice](functions/action-single-event.md).
  - [x] Izolowane korekty jednej obecnej iteracji pętli 006D0221..006D038F:
    match+F582, komenda/field+D9 partnera, severity 34/44/47, własna
    komenda 5 i field+79. 49152 przypadki / 0 różnic, PC24/53/64;
    wszystkie pozycje tablicy, aliasy, signed zero/NaN, 664 triplety
    zależne od PC, powtórzenia identyczne, 9 mutacji wykrytych.
    Przed RNG, bez połączenia z ryzykiem/rejestracją.
    [Kontrakt i granice](functions/action-loop-correction.md).
  - [x] Izolowany selektor pętli od 006D038F: próg, komenda 5,
    match+8EA9=4, partner/null, klasy i losowania 5/9/11. 49152 przypadki /
    77052 RNG / 0 różnic, PC24/53/64; wszystkie 11 kodów i 19 CALL,
    519 wczesnych powrotów, 489 podwójnych wywołań losowego 2→5.
    Granice zamiast helperów; 40 mutacji wykrytych, powtórzenia zgodne.
    [Kontrakt i granice](functions/action-loop-selection.md).
  - [x] Pełna pętla po ryzyku od 006D01FC: oba indeksy, korekty,
    selektor, prawdziwe zdarzenia/rejestracja, przejście do następnego gracza
    i oryginalne powroty. 12288 przypadków / 48120 RNG / 0 różnic,
    PC24/53/64; 5316 rejestracji, wszystkie 11 kodów/19 CALL i 282 sekwencje
    2→5. Stan listy po każdym zdarzeniu, 2340 alokacji/112932 zwolnienia,
    aliasy i first-null sprawdzone; 82 mutacje wykryte, powtórzenia zgodne.
    Factor/kind/severity nadal wejściem po ryzyku.
    [Kontrakt i granice](functions/action-loop-events.md).
  - [x] Ciągłe 006CFE10 → prefiks/oba ryzyka → zerowa flaga → gotowa
    pętla/prawdziwe zdarzenia → oryginalny powrót, pierwszy obecny,
    +4D>=4000. 24576 przypadków / 180642 RNG / 0 różnic, PC24/53/64;
    2436 rejestracji i 18 rzeczywistych sekwencji 2→5, cztery postacie
    par po 6144. Risk locals wyliczane niezależnie, bez resetu RNG;
    powtórzenia zgodne, pełne snapshoty/listy/ABI i 48 alokacji sprawdzone;
    99 celowych mutacji wykrytych, wcześniejsze regresje przechodzą.
    [Kontrakt i granice](functions/action-risk-loop.md).
  - [x] First-null rozstrzygnięte jako niepoprawne wejście oryginału:
    first=null/second!=null powoduje AV na 006D0039, odczyt [ESI+6D]=0x6D.
    12288 przypadków, PC24/53/64: 6144 przechwycone AV i 6144 prawdziwe
    powroty dla obu null, 60642 RNG; częściowe stany zgodne, powtórzenia
    identyczne, 39 mutacji wykrytych. Gotowe pełne wejścia portu odrzucają
    tę kombinację; prywatny unwind wyjątku nie jest RET20 oryginału.
    [Kontrakt i dowód](functions/action-first-null.md).
  - [x] Inwariant siedmiu bezpośrednich wywołań 006CFE10: pierwszy
    wskaźnik niezerowy przy zwykłym dojściu do CALL. Jeden jawny TEST/JZ,
    sześć wcześniejszych odczytów [ESI+19E]; 47 adresów bez wejść bocznych.
    Audyt bajtów EXE i pełnego spisu CALL/JMP; dowód statyczny, bez live.
    [Dowód i ograniczenia](functions/action-entry-callers.md).
  - [x] Rozdzielić zimne ścieżki 0062C680: aktywny uraz, wygaśnięcie,
    oba wskaźniki klubowe i dwa miejsca RNG. Pięć pełnych eksportów helperów,
    538 instrukcji zgodnych z niezależnym dekoderem EXE; graf przechodni otwarty.
    [Mapa zależności](functions/recovery-cold.md).
  - [x] 0076E040: niezależny port adresu daty klubowej i oracle całego
    oryginalnego helpera; 65536 przypadków, wszystkie 256 indeksów bajtowych,
    znak i zawijanie 32-bit; powtórzenie oraz 7 mutacji sprawdzone.
    [Wynik](experiments/club-date-address-result.json).
  - [x] 005409B0 → 0076D780: polityka indeksu daty dla obecnego rekordu,
    zawijane odejmowanie i porównanie ze znakiem. Rzeczywiste złożenie
    selektora z 0076E040: 65536 przypadków / 0 różnic, identyczne powtórzenie,
    8 mutacji wykrytych; wcześniejszy helper adresu nadal 65536 / 0 różnic.
    [Kontrakt i dowód](functions/club-date-selector.md).
  - [x] Aktywny uraz: podział czterech liczników 0062C83A..0062C8B5,
    pięć gałęzi i granice wygaśnięcia. 65536 przypadków / 0 różnic,
    identyczne powtórzenie, 25 mutacji wykrytych; 25664 obserwowane żądania
    0062E700, bez wykonania jego skutków. [Kontrakt](functions/recovery-partition.md).
  - [x] Pełne 0062E700 w domenie cichego unieważnienia: typ 0x51,
    flag=0 lub club+39=null; wcześniejsze wyjścia zachowane. 12288 przypadków,
    8192 rzeczywiste unieważnienia / 0 różnic, oryginalny RET8, bez atrap
    callees; identyczne powtórzenie i 24 mutacje wykryte.
    [Kontrakt i ograniczenia](functions/recovery-expiry.md).
  - [x] 0058E340: udane operacje historii plikowej, cztery ścieżki
    dodania/nadpisania węzła. 1024 przypadki / 0 różnic, rzeczywisty plik
    tymczasowy, identyczne powtórzenie i 20 mutacji wykrytych. Oryginalna
    logika listy do RET12; sześć funkcji CRT przez adaptery harnessu.
    [Kontrakt i granica CRT](functions/injury-history.md).
  - [x] 0062E700 → 0058E340: ciągła archiwizacja przed unieważnieniem,
    pełne rows/offsety/plik; 4096 przypadków / 0 różnic, 2040 archiwizacji,
    2048 unieważnień, identyczne powtórzenie i 96 mutacji wykrytych.
    Rzeczywisty CALL/RET8 i plik przez adaptery CRT; błędy I/O poza domeną.
    [Kontrakt i kolejność](functions/recovery-expiry-history.md).
  - [x] 00600A50: bezpośrednie decyzje dla argumentów wygaśnięcia
    (club,0,1,null,0), z prawdziwymi 005FE040/0053B900/005409B0.
    4096 przypadków / 0 różnic, 1536 zgód / 2560 odmów, identyczne
    powtórzenie i 8 mutacji wykrytych. [Kontrakt](functions/club-notify.md).
  - [x] 00600A50 → 0053B3D0: mapowanie rodzica i łańcuchy do czterech
    klubów z przodkami bez menedżera. 4096 przypadków / 0 różnic,
    16384 osobne oryginalne zwroty wskaźników, identyczne powtórzenie,
    24 mutacje wykryte. [Zakres](functions/club-notify-parent.md).
  - [x] Przodkowie z menedżerem po wyzerowaniu flagi: rzeczywiste
    005FD480/005FD6B0, bajty +9A05/+9A06 i signed próg relacji <400.
    Zachowany wybrany wskaźnik menedżera między klubami. 8192 przypadki,
    0 różnic, 1530 zgód / 6662 odmowy, identyczne powtórzenie, 32 mutacje
    wykryte; poprzednia regresja 4096 / 0 różnic. Bounded graf i faktyczne
    argumenty wygaśnięcia, bez null/diagnostyki i standalone output helpera.
    [Kontrakt](functions/club-notify-manager.md).
  - [x] 00630EE0: przygotowanie 222 zainicjalizowanych bajtów wiadomości,
    oryginalny konstruktor/settery i argumenty na granicy 00786090.
    4096 przypadków / 0 różnic, identyczne powtórzenie i 41 mutacji wykrytych.
    Wymuszona trasa omija gate, dispatcher jest obserwatorem — bez kolejki.
    [Kontrakt](functions/notify-message.md).
  - [x] 007875E0: bramka dla bezpośredniego menedżera bieżącego klubu,
    rzeczywiste (club,1,1,null,0), resolver i odczyt 005FD210. Odczyt nie
    zmienia menedżera, a jego wynik jest ignorowany. 4096 / 0 różnic,
    po 2048 zgód/odmów, identyczne powtórzenie i 16 mutacji wykrytych.
    [Kontrakt](functions/notify-gate.md).
  - [x] 00540A50: 82 uporządkowane pary, oba kierunki i zapis club+244;
    niezależny port oraz bezpieczne złożenie z 0053CA90. 1312 / 0 różnic,
    984 ciągłe przypadki resolvera, identyczne powtórzenie, 88 mutacji wykrytych.
    [Kontrakt i asymetria](functions/club-alternate.md).
  - [x] 0053CA90: ciągły nadrzędny fallback z mutującym 00540A50 i
    0053B3D0; 1312 / 0 różnic, wszystkie flagi czterech klubów i menedżer,
    oryginalne helpery/powrót, identyczne powtórzenie, 96 mutacji wykrytych.
    Nowy audyt skorygował katalog 81→82 par i wcześniejszy oracle ponowiono.
    [Kontrakt i korekta](functions/club-manager-resolver.md).
  - [x] Ciągłe gate → przygotowanie wiadomości dla trasy 0:
    4096 / 0 różnic, 2048 wiadomości / 2048 odrzuceń, w tym 512
    odrzuconych typów reakcyjnych bez RNG. Oryginalne gate/helpery/powrót,
    identyczne powtórzenie, 32 mutacje wykryte. Dispatcher nadal obserwatorem,
    bez zapisu do kolejki. [Zakres](functions/notify-gated-message.md).
  - [x] Złożenie gate/wiadomości z przodkami bez menedżera: 4096 / 0
    różnic, długości 1..4 i oba kierunki slotów; 2048 wiadomości / 2048
    odrzuceń, 46 mutacji wykrytych. Oryginalna polityka/parent lookup,
    dispatcher obserwatorem. [Zakres](functions/notify-parent-message.md).
  - [x] Gate przez przodków z menedżerami → resolver → odczyt flagi
    → wiadomość: 8192 / 0 różnic, 5104 wiadomości / 3088 odrzuceń,
    oba helpery polityki i dwa tokeny odbiorców, 224 mutacje wykryte.
    Oryginalne helpery i obserwowany argument odczytu; bez kolejki.
    [Zakres](functions/notify-manager-message.md).
  - [x] Gate/wiadomość z udanym alternate lookup i mutacjami flag:
    1312 / 0 różnic, 82 pary × 16 profili, 1230 wiadomości / 82 odrzucenia,
    246 zmian flagi źródła i 82 rodzica; 320 mutacji wykrytych. Oryginalne
    helpery/odczyt, dispatcher obserwatorem.
    [Zakres](functions/notify-alternate-message.md).
  - [ ] 00786090 → 007861E0 → 00785D40: rzeczywisty zapis wiadomości
    dla trasy wygaśnięcia 0; złożenie z 00630EE0 i wygaśnięciem/historią.
  - [ ] Kategoria zdarzenia 12 w 00630EE0: RNG/reakcje dla typów 77..81.
    Sama decyzja polityki lub gotowy payload nie jest dodanym powiadomieniem.
  - [ ] Złożenie dat/liczników/wygaśnięcia/ogólnego ogona;
    potem query/cache klubowe i uporządkowane RNG w ciągłym odświeżaniu.
  - [ ] Pełne 006C87E0/006CFE10/006CEB90 oraz przechodnie zależności,
    w tym pozostałe zimne ścieżki 0062C680 z klubem/aktywnym urazem i RNG.
  - [ ] Aliasy, uporządkowane RNG/zdarzenia, pełny powrót z akcji,
    source+198=0x10 i rzeczywisty epilog w ciągłym oracle/porcie.
  - [ ] Integracja zakończenia akcji z następnym krokiem i live.
  Dwupoziomowy spis wywołań nie jest pełną zależnością przechodnią.
  Opracować duże helpery 006C87E0/006CFE10/006CEB90 i pozostałe cele,
  aliasy źródła/innych graczy, zdarzenia oraz zwalnianie lokalnej listy.
  Potem pełny oracle → port → integracja → live. Walidatory nowych dużych
  struktur używają -o:none; wydajność zoptymalizowanej kompilacji wymaga
  osobnego sprawdzenia po zaobserwowanym koszcie LLVM EarlyCSE.
  Osobno szukać brakujących
  live z punktu 1 oraz wcześniejszego wyjścia/korekty +4000 z punktu 5.

Rezultat tej serii: szerszy, sprawdzony odcinek dispatchera i przygotowane
przejście do wykonania akcji. Nie zamyka M4 ani etapu 5. Następny cel
integracyjny to sekwencja decyzja → wykonanie → stan wejściowy następnego
kroku, zanim rozszerzymy zakres na pełny mecz.

## Ile pozostało

Nie mamy jeszcze samodzielnego silnika rozgrywającego pełny mecz ani pełnego
meczu porównanego zdarzenie po zdarzeniu z oryginałem. Większość pracy nad
właściwą symulacją akcji pozostaje przed nami. Liczba porównań małych funkcji
nie mierzy procentu gotowości całego meczu.

Mamy mocno sprawdzone fragmenty przygotowania: PRNG, pełny caller odświeżania
atrybutów, rzeczywiste migawki i jeden pełny replay wywołania na jego wejściach,
operacje taktyczne, lookup geometrii i predykat `006C3010`. Mamy również pomiary
zegara i dwóch granic okresów. Są to zależności przyszłego silnika; nie stanowią
jeszcze zintegrowanej inicjalizacji, schedulera ani przebiegu meczu.

Doszły port i 40 rzeczywistych wywołań `006C3950` oraz ograniczony podkrok
przygotowania dwóch zapytań przestrzennych dispatchera: 909 792 przypadki,
zero różnic obu wyjść i 234 zgodne rekordy formatu śladu v1. To częściowy
postęp M1/M4, bez wykonania pełnej akcji czy zamknięcia któregoś kamienia.
Szczegóły: [podkrok przestrzenny](functions/spatial-preparation.md).

Rozszerzenie `00711046..007110BA` obejmuje teraz `006CE110`: wybór cache
i trwałe zmiany wskaźników oraz pól slot/alternate-slot. Domknięto zależności
tej granicy i zaimplementowano port Odin. Oryginalny korpus: 12 288 przypadków
w PC24/53/64, identyczne powtórzenie; port: 1 044 480 porównań, 0 różnic,
246 obserwacji zmiany pól zawodników. Ślad v2: 240 zgodnych rekordów,
mutacje i brakujące dane wykrywane, v1 nadal obsługiwany. To dalszy częściowy
postęp M1/M4. Pomiar rozszerzenia w zwykłej fazie meczu Arsenal–Bolton (22.08.2001)
jest zakończony: 100 pełnych par, 8 500 porównań i ślad v2 bez różnic,
identyczne powtórzenie Odin, niezależnie potwierdzone przywrócenie breakpointów.
Zegar 62..200, pierwsza połowa; oba cache były ważne i nie zmieniały się,
bez zmian slotów. Odbudowę/unieważnienie i skutki w slotach potwierdza korpus
syntetyczny, nie ta próbka live. [Raport live](experiments/role-cache-live-01-result.json). [Analiza i raporty](functions/role-cache-step.md),
[kontrakt v2](structures/spatial-step-trace-v2.md).

Ślad zapisuje stan przed/po i zmiany netto w kolejności offsetów; nie jest
dziennikiem pojedynczych instrukcji zapisu. Wybrana granica nie czyta zegara
i nie losuje. Nie potwierdza więc wykonania gałęzi RNG, pełnej akcji, zmiany
wyniku ani zgodności całego meczu. Zewnętrzne warunki i dalszy dispatcher,
w tym zależność `006F9F90` z `006CB780`, pozostają poza portem.

Pozostałe prace ujęto w **10 kamieni milowych** poniżej. Nie są równej wielkości;
część ma już gotowe zależności. Nie jest to szacunek dziesięciu sesji, liczby
funkcji ani czasu. Rozmiar głównego dispatchera i graf jego zależności nadal
wymagają rozpoznania, więc wiarygodny termin lub procent nie są obecnie znane.

Następna seria jest rozpoczęta: `006CE310` ma oryginalny oracle i port Odin
(262 144 przypadki, 1 572 864 porównań, 0 różnic, powtórzenie i sześć mutacji).
To dodatkowa zależność M4. Analiza
`006BCBD0` ma już oracle/port w domenie udanej alokacji na prywatnej
stercie Win32 (jawny tryb CRT 0): 1 536 przypadków helpera, zgodne skalary
i pełne kopie rekordów. Arytmetyka x87: 3 146 112 kombinacji, 0 różnic.
Cały krok `007110BB` do wyjść przed `007111F9` / `00711339` ma już oracle
i port: 3 072 zgodne przypadki, identyczne powtórzenie, 1 245 rzeczywistych
wywołań RNG (474 rekurencyjne), 13 wykrywanych mutacji. Ślad v3 obejmuje
pełną ramkę, listy i stan losowań: 144 zgodne rekordy, zachowana obsługa
v1/v2 i regresja wcześniejszych fragmentów. Tryb 4 wychodzi wcześniej bez
zapisu +29; pozostałe ścieżki obejmują zapis obliczonego słowa.
To częściowy postęp M1/M4, nadal bez pełnej akcji czy zamknięcia kamienia.
**Przechwyt i replay nowej granicy w meczu pozostają otwarte.**
Gotowy tracer przeszedł kontrolowany test na oryginalnym kodzie: 64 pary,
34 losowania (14 rekurencyjnych), 66 dopisanych kopii, 0 różnic względem
oracle i replay Odin. To przygotowanie narzędzia M1, bez nowego pokrycia live.
Poprzedni proces meczu zakończył się; ponownie uruchomiona izolowana kopia
wymaga przygotowania fazy meczu (obecnie narzędzie UI nie wiąże okna Wine).
[Przechwyt i ograniczenia](structures/decision-step-acquisition.md).
[Bieżąca analiza](functions/decision-continuation.md),
[format v3](structures/decision-step-trace-v3.md),
[raport kroku](experiments/decision-step-result.json).

Dalsza zależność M4 `006CC070` (korytarz komórek, rzeczywisty tryb 2
`006CD3D0`) ma pełny oracle i port: 839 808 przypadków, 0 różnic,
identyczne powtórzenie, pięć wykrywanych mutacji. To kolejny mały helper;
`006C6A30` z 24 bezpośrednimi zależnościami i dziewięcioma miejscami RNG
pozostaje do domknięcia. Nie zamyka to M4 ani otwartego pomiaru live.
[Analiza](functions/corridor-choice.md), [raport](experiments/corridor-result.json).

Dodatkowo domknięto pięć predykatów pozycji (459 008 porównań, 0 różnic)
i lookup 64-bitowych flag `007163C0 -> 005B5270` (16 384 przypadki,
32 768 porównań dword, 0 różnic). Odtwarzane są obie części EDX:EAX,
nie tylko wynik pokazany przez dekompilator. Porty relacji zostają użyte
ponownie; pełny graf i oracle `006C6A30` nadal otwarte.
[Stan zależności](functions/choice-dependencies.md).

Domknięto również `006CBC00 -> 006CD330 mode 2` (839 808 zgodnych
przypadków) oraz pełną `006F9F90` w jawnej domenie wejść: 98 304 przypadki,
0 różnic, 22 710 rzeczywistych losowań i 283 wejścia zależne od PC.
Port zachowuje próg x87, signed licznik i warunkowo niezmieniany wynik bajtowy.
Wybrane słowo tabeli kąta jest przechwytywanym wejściem; nie odtworzono jej
inicjalizacji ani całego wyboru kandydata. [Analiza](functions/angle-gate.md).
To kolejne zależności M4, bez zamknięcia M4 ani pomiaru live.

Łańcuch `006CB780 -> 006FA1E0 / 006F4650` ma już oryginalny oracle i port:
98 304 konfiguracje, 294 912 wyników i 196 608 porównań rzeczywistego progu/tagu,
0 różnic; powtórzenie identyczne, siedem mutacji wykrytych. Zachowano AL=0/1/2,
ścisłe/nieścisłe nierówności i pełne słowo taktyczne. Regresja całej bramki kąta
przeszła po wydzieleniu współdzielonego porównania.
[Analiza](functions/goal-predicate.md). Pełny wybór i live nadal otwarte.

Kolejne gotowe zależności M4: `006CBAD0`/`006BD5B0` (55 296 konfiguracji,
110 592 porównania, 0 różnic) i `006E1CD0` (20 480 przypadków, 0 różnic).
Zachowano dokładną kolumnę/kierunek, zero zamiast dodatniości licznika,
pełne słowo taktyczne oraz tożsamość null w lookupie. Powtórzenia identyczne,
mutacje wykrywane. [Predykaty](functions/forward-guards.md),
[lookup](functions/record-lookup.md). Duże zależności, pełny caller i live
pozostają otwarte.

Domknięto również `00713E90` i jego lookup kąta: 196 608 przypadków,
0 różnic dla zwrotu, zapisu short i obserwowanego progu/delty;
17 552 wejścia rozróżniają precyzje x87. [Kontrakt](functions/action-direction.md).
To nadal zależność M4, bez zamknięcia pełnego wyboru lub live.

Większy helper `006BCE80` ma już pełny oracle i port dla literalnych flag 0
używanych przez `006C6A30`: 12 288 przypadków, 0 różnic, 8 256 rzeczywistych
losowań i 80 538 porównanych ocen f80. 81 wejść zmienia wybraną komórkę
w zależności od PC; port zachowuje te różnice, remisy i zapis best jako f32.
Powtórzenie identyczne, 14 mutacji wykrytych. [Analiza](functions/neighbor-choice.md).
To dalsza zależność M4; pełny caller i live pozostają otwarte.

Domknięto osiągalny fragment potęgowania `006C76A1..006C76BD`:
180 konfiguracji PC24/53/64, flagi CRT, głębokości stosu i sticky precision,
0 różnic dla końcowego wyniku 2700/800/100. Obejmuje oryginalne
`00945FF0`, mnożenie przez 100 i `__ftol`; nie jest ogólnym portem pow.
[Kontrakt](functions/choice-power.md), [raport](experiments/choice-power-result.json).
Rodzina `00897DC0` została domknięta w domenie opisanej poniżej; pełny wybór i live pozostają otwarte.

Rodzina `00897DC0` ma teraz oracle i port w jawnej domenie poprawnych
rekordów: 12 288 konfiguracji / 36 864 porównania, 0 różnic. Obejmuje
wyznaczenie indeksu, rzeczywiste przejścia do rekordów nadrzędnych i oba
helpery dostępności. [Kontrakt i ograniczenia](functions/external-lookup.md).
Pełny graf/stany callera `006C6A30`, jego oracle/port oraz live pozostają otwarte.

Statyczny audyt całego `006C6A30` potwierdza bajty 2 093 instrukcji,
spójny stos przez pełny CFG, 89 CALL do 24 funkcji oraz dokładne wyjścia.
Pozostały 24 callerowe konwersje `__ftol`, akwizycja całego stanu i zmiennej
długości śladu RNG, pełny oracle/port oraz live.
[Kontrakt i kolejna seria](functions/choice-caller-audit.md).

Działa pierwsza akwizycja **kompletnego** wywołania `006C6A30`: 162 przypadki,
0 różnic bazowy/obserwowany i identyczne powtórzenie, 21 wyborów kandydata.
Odin odtwarza 1 722 zdarzenia RNG i sprawdza 2 529 konwersji; nie odtwarza
jeszcze pełnej punktacji ani wyboru. W nowszej serii poniżej domknięto pokrycie miejsc RNG/`ftol`; dodatkowe
ścieżki, pełny port oraz live pozostają otwarte.
[Format, wynik i luki](structures/choice-caller-acquisition.md).

Rozszerzona akwizycja ma 492 przypadki i obejmuje wszystkie bezpośrednie
miejsca RNG oraz wszystkie 24 `__ftol`: 31 800 losowań, 42 609 konwersji,
0 różnic bazowy/obserwowany. Port końcowej redukcji zgadza się dla 3 969
propozycji, w tym 522 remisów i do sześciu zmian zwycięzcy w wywołaniu.
Punkty nadal pochodzą z oryginału; pełny port punktacji/callera i live są otwarte.
[Format CCH2 i zakres dowodu](structures/choice-caller-acquisition.md).

Pełny caller obejmuje już wygenerowane rekordy: 588 przypadków,
0 różnic bazowy/obserwowany; 12 672 rzeczywiste zapytania odtworzone przez
port Odin, w tym 3 654 w nowej serii. Potwierdzono przejścia do rodziców,
oba helpery dostępności i atrybut właściciela 399/400; 16 mutacji wykrytych.
[Format CCH3 i domena](structures/choice-caller-acquisition.md). Nadal otwarte:
pełna domena stanu, samodzielna punktacja w Odin, integracja i live.

Pierwszy blok punktacji `006C6A30` jest już obliczany samodzielnie w Odin:
najbliższy przeciwnik, taktyka, pozycja i dwie sekwencje x87. Wszystkie
6 270 punktów kontrolnych w 588 wywołaniach są zgodne. Szerszy oracle:
62 784 przypadki / 251 136 porównań, 0 różnic; 3 702 zestawy wejść
dają wynik całkowity zależny od precyzji. [Kontrakt](functions/choice-initial.md).
- [x] Korekty gola/taktyki `006C6EF0..006C6FC6`: Odin samodzielnie wywołuje
  predykat kandydata i używa bitu 32 flag zawodnika źródłowego. 6 300 punktów
  kontrolnych w 660 wywołaniach, 0 różnic; wszystkie sześć kombinacji gola/flagi
  oraz pominięcie korekty. Bazowy i obserwowany oryginał zgodne, powtórzenie
  identyczne, 24 mutacje wykryte. [Kontrakt](functions/choice-goal-adjust.md),
  [raport](experiments/choice-caller-acquisition-result.json). Format CCH5.
- [x] Obliczyć korekty kontekstu managera przed sąsiadem i akcjami; ukończone w kolejnej serii poniżej.

Dalsza punktacja i samodzielne generowanie propozycji, pełny stan, integracja
oraz live nadal pozostają otwarte.


## Seria: kontekst managera i dalsza punktacja `006C6A30`

- [x] 1. Ustalić granice `006C6FC6..006C711A`, kolejność zapytań i tożsamości rekordów; sprawdzić bajty i stałe w EXE.
- [x] 2. Przenieść sekwencję x87 pola `+F1` (`006C70F7..006C711A`) i porównać surowe f80 oraz wynik `ftol` z oryginałem dla PC24/53/64.
  Wynik punktów 1–2: 110 instrukcji / 340 bajtów zgodnych z EXE; 12 288
  przypadków / 24 576 porównań numerycznych, 0 różnic, cztery mutacje wykryte.
  [Kontrakt](functions/choice-manager-context.md),
  [raport](experiments/choice-manager-numeric-result.json).
- [x] 3. Złożyć korekty managera z rzeczywistym portem lookupu i wyszukiwaniem rekordów składu; obliczać punkty od wejścia, bez wyników helperów z korpusu.
  Złożony port i punkt kontrolny `006C711A`: 6 300 zgodnych wyników w 660
  wywołaniach; ścieżki z 1/2/3 zapytaniami: 27/6 096/177. Powtórzenie identyczne,
  30 mutacji wykrytych, także wejściowego słowa kontekstu i aktywności
  pierwszego dopasowania. [Kontrakt](functions/choice-manager-context.md).
- [x] 4. Rozszerzyć istniejący punkt kontrolny w pełnym callerze o celowane gałęzie null/duplikatów, nieaktywne pierwsze dopasowanie i różne strony źródła/kandydata. 96 nowych wywołań obejmuje 16 kombinacji wariantu i relacji stron, każda po sześć wyników; porównany dokładny indeks pierwszego dopasowania z oryginału. Pełny korpus: 756 wywołań / 6 396 punktów kontrolnych, 0 różnic; 34 mutacje wykryte. Format CCH7. [Macierz i ograniczenia](functions/choice-manager-context.md#targeted-full-caller-identity-coverage-cch7).
- [x] 5. Przenieść blok korekt pozycji/atrybutów i priorytetów taktyki `006C711A..006C723B`: predykat pola karnego, dwie sekwencje x87, pozycja źródła i maski. 6 540 punktów kontrolnych w 900 wywołaniach, 0 różnic; 24 kombinacje maski/pozycji źródła, 41 mutacji wykrytych. Dwa z 12 nowych zestawów atrybutów mają wynik całkowity zależny od PC. [Kontrakt i zakres](functions/choice-position-adjust.md). Format CCH8.
- [x] 5b. Przenieść bramkę `006C723B..006C72C4`: signed-byte iloczyn ×38, próg x87 z oryginalnym double 0.1, niezależny bound i rzeczywisty RNG oraz warunek wejścia do sąsiada. 6 684 punktów kontrolnych w 1 044 wywołaniach, 0 różnic; 24 kombinacje atrybutów/taktyki, 48 mutacji wykrytych. Losowanie nadpisuje slot iloczynu przed FCOMP; porównywany jest draw <= threshold. [Kontrakt i niepokryte warunki](functions/choice-attribute-gate.md). Format CCH9.
- [x] 5c. Złożyć istniejący port sąsiada `006BCE80` z callerem do `006C740D`: wspólny PRNG, samodzielny wynik/współrzędne, clamp, dystans i korekta jakości. 6 780 punktów kontrolnych w 1 140 wywołaniach, 0 różnic, 56 mutacji wykrytych; 16 celowanych wzorców × obie strony × PC24/53/64. Przechwycone wyniki helpera nie są wejściem portu. [Kontrakt i zakres](functions/choice-neighbor-step.md). Format CCHA.
- [x] 5d. Przenieść `006C740D..006C75DD`: zawijany wskaźnik bajtowy, dwa warunkowe RNG, selector 54, korekta jakości i geometria celu. 6 972 punktów kontrolnych w 1 332 wywołaniach, 0 różnic; 32 wzorce × obie strony × PC, wszystkie cztery kolejności losowań, 64 mutacje wykryte. Format CCHB. [Kontrakt i zakres](functions/choice-lane-adjust.md).
- [x] 5e. Przenieść ważony licznik przeciwników i korektę `006C75DD..006C76C6`: exact word 1, dystans 0/+3 i <=1.5/+1, liniowa korekta oraz złożony bonus 2700/800/100. 7 116 punktów kontrolnych w 1 476 wywołaniach, 0 różnic, 70 mutacji wykrytych; 24 celowane wzorce obejmują licznik 60 i obie blokady bonusu. Format CCHC. [Kontrakt i zakres](functions/choice-density-adjust.md).
- [x] 5f. Złożyć kierunek akcji źródła `00713E90` i karę RNG `006C76C6..006C771E`: samodzielne argumenty/kierunek/short, rzeczywiste rekordy źródła i wspólny RNG. 7 212 punktów kontrolnych w 1 572 wywołaniach, 0 różnic; 16 wzorców obejmuje stany 128/255, zerowe short i podpisane granice RNG. 81 mutacji wykrytych, CCHD. [Kontrakt i zakres](functions/choice-action-adjust.md).
- [x] 5g. Przenieść oceny selectorów 52/55 `006C771E..006C77FF`: oryginalna pozycja kandydata przy dystansie do bramki, próg źródło–cel <3, licznik i kolejność x87. 7 356 punktów kontrolnych w 1 716 wywołaniach, 0 różnic; 24 wzorce, 10 fixture’ów z całkowitym wynikiem zależnym od PC, 88 mutacji wykrytych. Format CCHE. [Kontrakt i zakres](functions/choice-selector-adjust.md).
- [x] 5h. Przenieść korekty presji/kontekstu `006C77FF..006C78E9`: priorytet dystansu przeciwnika i pola karnego, trzy współczynniki, dwie konwersje x87 oraz ruch celu. 7 644 punkty kontrolne w 2 004 wywołaniach, 0 różnic; 48 wzorców × obie strony × PC24/53/64, 97 mutacji wykrytych. Format CCHF. [Kontrakt i zakres](functions/choice-pressure-adjust.md).
- [x] 5i. Przenieść gałąź taktyki exact word 1 `006C78E9..006C79D5`: rzeczywiste predykaty źródła, RNG `006C7909`, odrzucenie, x87 i trzy korekty kontekstu. 7 932 punkty kontrolne w 2 292 wywołaniach, 0 różnic; 48 wzorców × obie strony × PC, 12 przejść po rzeczywistym draw=0, 111 mutacji wykrytych. Format CCHG. [Kontrakt i zakres](functions/choice-tactic-one.md).
- [x] 5j. Przenieść `006C79D5..006C7AAA`: taktyka źródła i pola karne źródła/celu, dwie konwersje x87 oraz wcześniejsze odrzucenie. 2 676 wywołań / 8 316 punktów kontrolnych, 0 różnic; 64 nowe wzorce, 121 mutacji wykrytych. CCHH. [Kontrakt](functions/choice-source-box.md).
- [x] 5k. Przenieść `006C7AAA..006C7C54`: rzeczywisty predykat, dwie oceny, bit 34 i flagi kierunków. 2 964 wywołania / 8 604 punkty kontrolne, 0 różnic; 48 nowych wzorców, 16 celowanych mutacji wykrytych (filtrowany zestaw). CCHI. [Kontrakt](functions/choice-cross-adjust.md).
- [x] 5l. Przenieść `006C7C54..006C7FA1`: pozycje, zapisy f32, cofnięcie, licznik, linia i cztery konwersje. 2 964 wywołania / 8 136 końcowych punktów, 0 różnic, 11 celowanych mutacji. CCHJ. [Kontrakt](functions/choice-route-adjust.md).
- [x] 5m. Przenieść `006C7FA1..006C8257`: korekty bliskości, oba rzeczywiste helpery wolnej drogi, podpisana aktywność i cztery konwersje. 2 964 wywołania / 8 136 punktów, 0 różnic, 10 celowanych mutacji. CCHK. [Kontrakt](functions/choice-near-adjust.md).
- [x] 5n. Domknąć `006C8257..006C86E9`: końcowe RNG, relacje rekordów, wybór akcji i propozycje. [Pełny port](functions/choice-caller-port.md).
- [x] 6. Złożyć samodzielne oceny i propozycje: 3 492 wywołania / 9 132 punkty kandydatów, 0 różnic, 162 rodzaje mutacji / 270 prób wykrytych. Jawne ograniczenia w kontrakcie pełnego portu.
- [x] 7. Zintegrować dispatcher `007110BB..00711370`: 432 przypadki, 4 044 zdarzenia RNG, 90 dopisanych rekordów, 0 różnic, 13 mutacji wykrytych. [Kontrakt](functions/decision-choice-followup.md).
- [x] 8. Domknąć live pełnego `006C6A30`: sześć wywołań z meczu Arsenal–Barnsley, czterech zwycięzców, dziesięć propozycji, 107 RNG, 0 różnic; 13 rodzajów mutacji wykrytych, 20 instrukcji przywróconych. Osobny wcześniejszy krok dispatchera: 32 wywołania / 0 różnic. [Dowód i granice](functions/choice-live-20261020.md).
- [x] 9. Rozpoznać gałąź od `00711370`: audyt 71 instrukcji / 210 bajtów, samodzielny port do `00711442`, 27 648 przypadków, 0 różnic, 10 mutacji wykrytych. Dalsza granica `007116A7` i zależność `00700BD0` opisane w [kontrakcie](functions/decision-tactic-gate.md).
- [x] 10. Połączyć bramkę taktyki z ciągłym oracle `007110BB..00711442`: 432 przypadki, 3981 RNG (288 bramki), 21 korekt, 0 różnic, 14 mutacji wykrytych. [Kontrakt](functions/decision-choice-tactic.md).
- [x] 11. Przenieść ocenę `00711442..007116A7` i pełny helper strzału `00700BD0`: helper 10 608 przypadków / 72 309 RNG, integracja 432 przypadki / 3699 RNG i 93 strzały; 0 różnic, 20 mutacji integracji wykrytych. [Kontrakt](functions/decision-action-score.md).
- [x] 12. Rzeczywisty trace/replay `007110BB..007116A7`: 38 przebiegów, 865 RNG, dwa strzały i dwie zmiany `+39`, zero różnic. Cache porównane, w próbce bez zmian; 77 instrukcji przywróconych. [Pomiar i ograniczenia](functions/decision-full-live-20261020.md).
- [x] 13. Rozpoznać gałąź od `007116A7`: następny zamknięty blok `007116A7..00711761`, 55 instrukcji / 186 bajtów, rola źródła, jedno RNG i potencjalny zapis `source+100`; bajty i granice skoków zgodne z EXE. [Kontrakt](functions/decision-score-margin.md).
- [x] 14. Port `007116A7..00711761`: 27 648 przypadków / 10 368 RNG, signed granice i zawijanie `+100` zgodne; 11 mutacji. Ciągły oracle do `00711761`: 432 przypadki / 4155 RNG / 93 strzały, zero różnic, identyczne powtórzenie, 25 mutacji. [Kontrakt i dowody](functions/decision-score-margin.md).
- [x] 15. Rozpoznać `00711761..007118EA`: 98 instrukcji / 393 bajty, wszystkie bajty, pięć skoków i osiem stałych zgodne z EXE; power→double, sześć __ftol i trzy RNG opisane w [kontrakcie](functions/decision-distance-adjust.md).
- [x] 16. Live do `00711761`: 32 przebiegi / 673 RNG / dwa strzały, zero różnic; jedna korekta nowego bloku, `+100` zachowane, 78 instrukcji przywróconych. Nowy RNG nie wystąpił live; kontrolowany tracer ma trzy takie losowania i dwie zmiany `+100`. [Dowód i granice](functions/decision-margin-live-20261021.md).
- [x] 17. Numeryka i port `00711761..007118EA`: 198 przypadków power→double oraz 12 288 przypadków całego bloku / 6120 RNG, zero różnic. Ciągły oracle do `007118EA`: 432 przypadki / 4656 RNG / 78 strzałów, 33 mutacje wykryte. EAX z __ftol zachowuje dolne 32 bity wyniku i64. [Kontrakt i dowody](functions/decision-distance-adjust.md).
- [x] 18. Rzeczywista gałąź `match+1AB+side == 5`: ÍBV–Newcastle sześć wywołań / 150 RNG i Lazio–Vardar 32 / 1144 RNG, razem 38 rzeczywistych losowań `00711714`. W Lazio dwie dekrementacje `source+100`: 3→2 i 2→1 po wyniku RNG=0. Zero różnic, identyczny replay, cleanup 81/81 obu serii. [Dowód i ograniczenia](functions/decision-margin-active-20261021.md).
- [x] 19. Kontrakt `007118EA..00711A87`: 121 instrukcji / 413 bajtów, pięć wywołań, zwykłe wyjście ESP+0 i wcześniejsze `007139CB` z ESP−4. Helper `006D42A0` (52 instrukcje / 129 bajtów) rozpoznany, `00600A50` pozostaje zależnością do domknięcia. Arytmetyka zegara zgodna dla 65 536 signed words. [Kontrakt](functions/decision-late-gate.md).
- [ ] 20. Rozszerzyć rzeczywisty trace/replay do `007118EA`, z nowymi trzema RNG, zapisanym double i zmianami oceny. Rejestrator i replay gotowe: kontrolowane 6 wywołań / 102 RNG, 13 losowań nowych miejsc, 3 power, 5 korekt nakładania, zero różnic. Live ÍBV–Newcastle: 32 wywołania / 853 RNG / cztery strzały, zero różnic; cleanup 81/81. **Pozostaje live aktywnych nowych korekt**: w próbce brak nowych RNG, power i nakładania. [Pomiar i luka pokrycia](functions/decision-distance-live-20261021.md).

Każdy punkt zamykamy kodem lub kontraktem, raportem i zakresem dowodu.
Integracja do `007116A7` jest sprawdzona na syntetycznych wejściach i w 38 rzeczywistych przebiegach live. Rozszerzenie do `00711761` ma też 32 zgodne wywołania live, z jawną luką pokrycia gałęzi nowego RNG. Cały dispatcher i etap 5 pozostają otwarte.

## Zlecona kolejność 1 → 2 → 3 → 4

1. [x] Dokończyć korekty za `006C79D5`, końcowe relacje i akcje.
2. [x] Złożyć pełny caller z surowych wejść, bez przechwyconych ocen.
3. [x] Porównać wybór, wyjścia, zapisy i RNG; pełny zestaw mutacji zakończony.
4. [x] Zintegrować wybór z dispatcherem do `00711370` i porównać z rzeczywistym kodem oryginału.

Następne: aktywne korekty dystansu live (punkt 20), zależność `00600A50` i port od `007118EA`, zgodnie z najbliższą serią powyżej. Punkt 18 i analiza statyczna punktu 19 są ukończone. Cały dispatcher i etap 5 pozostają otwarte.

## Kamienie milowe i warunki odbioru

### M1. Powtarzalny scenariusz i porównywarka śladu

- [ ] Utrwalić scenariusze referencyjne: hash EXE i danych, stan początkowy,
  taktyki, składy, pełny stan PRNG oraz polecenia użytkownika z kolejnością
  zastosowania. Zweryfikować powtarzalność kontrolowanego zakresu oryginału.
- [ ] Zdefiniować format śladu i porównywarkę pierwszej rozbieżności: numer
  kroku, czas symulacji, zdarzenie, zmienione pola, wywołania PRNG i stan po kroku.
  Każdy odczyt/zapis potrzebny do replayu ma mieć źródło; brak danych jest błędem,
  a nie domyślnym zerem. Rozszerzać ślad wraz z mapowaniem kolejnych ścieżek.

Odbiór: dwa powtórzenia kontrolowanej sekwencji dają ten sam ślad; celowa zmiana
zdarzenia, pola lub stanu PRNG zostaje wskazana w pierwszym różniącym się kroku.
Dotychczasowe tracery obejmują wybrane funkcje, nie pełny przebieg spotkania.
Częściowy wynik: wersjonowane v1/v2 i porównywarka pierwszej różnicy działają
dla dwóch ograniczonych granic. Powtarzalność oracle i replayu Odin jest
sprawdzona; nie zastępuje to powtórzenia pełnej sekwencji meczu.

### M2. Kompletny stan wejściowy i inicjalizacja bez GUI

- [ ] Złożyć model meczu i adapter rzeczywistych wejść: zawodnicy obu stron,
  role i pozycje, atrybuty, taktyki, kontekst rozgrywek oraz wszystkie pozostałe
  zależności ujawnione przez używane ścieżki inicjalizacji.
- [ ] Połączyć gotowe odświeżanie z inicjalizacją; porównać stan przed pierwszą
  akcją i zużycie PRNG z oryginałem. Nie utożsamiać migawki meczu z portem jego
  tworzenia; jawnie wskazać, które dane są wejściem scenariusza.

Odbiór: program konsolowy z tych samych wejść tworzy zgodny stan startowy;
nie wymaga interakcji z oknem gry, żeby uruchomić własną symulację.

### M3. Zegar, kolejka zdarzeń i przejścia okresów

- [ ] Odtworzyć sterowanie pętlą `006B98C0`, kolejność aktualizacji, kolejki,
  doliczony czas i zależności od pauzy/poleceń. Oddzielić czas symulacji od czasu
  rzeczywistego. Domknąć istotne zapisy przez aliasy, nie tylko bezpośrednie.
- [ ] Zaimplementować i porównać przejścia okresów `006BD930`: wznowienie,
  przerwa, regulaminowy koniec oraz warunkowe przejścia do dogrywki/karnych.
  Zaobserwowane dotąd dwa przejścia nie pokrywają wszystkich tych gałęzi.

Odbiór: zgodna kolejność kroków i zmian stanu na zapisanych scenariuszach;
11 jednostek/min i zgodność samych progów nie wystarczają.

### M4. Wybór akcji, pozycje i posiadanie

- [ ] Uzupełnić graf `006B98C0 → 007103E0 → 007109F0`, stany dispatchera,
  selektory zawodników/celów, ruch i przejęcia posiadania. Zależności mapować
  według instrukcji i wywołań; znaczeń akcji nie wyprowadzać tylko z nazw.
- [ ] Portować małymi fragmentami z pełnymi wejściami, zmianami stanu i PRNG.
  `006F09B0`, `006C3010` i `006C3950` mają już porty i osobną walidację.
  Gotowe jest też przygotowanie przestrzenne oraz rozszerzenie przez `006CE110`
  ze skutkami cache/slot; ich raporty nie zamykają całego M4.
  Bieżąca ciągła granica portu: `007110BB..00711A87` oraz wcześniejsze
  wyjście przed `007139CB` (ESP−4, argument 1), bez wykonania dalszej akcji.
  Najbliżej pozostają rozszerzenie tracera i aktywne live nowego bloku,
  osobno otwarte live korekt dystansu. Szczegóły w najbliższej serii.

Odbiór: spójna sekwencja wyboru i wykonania akcji, porównana z oryginałem;
nie tylko izolowane wyniki predykatów.

### M5. Otwarta gra i wynik akcji

- [ ] Odtworzyć podania, przyjęcia/prowadzenie, pojedynki i odbiory oraz ich
  wpływ na pozycje, posiadanie i kolejkę następnych zdarzeń.
- [ ] Odtworzyć strzały, interwencje bramkarza, bramki i wznowienia po nich.
  Porównać decyzje, wszystkie istotne skutki i kolejność losowań.

Odbiór: zapisane ciągi akcji dają te same zdarzenia i stan, w tym zmianę wyniku;
identyczny końcowy wynik przy innym przebiegu nie zamyka tego punktu.

### M6. Stałe fragmenty, przepisy i zdarzenia szczególne

- [ ] Odtworzyć auty, rożne, wolne, karne w meczu oraz pozostałe ujawnione
  rozstrzygnięcia przepisów, np. spalone; ustalić ich rzeczywistą kolejność.
- [ ] Odtworzyć faule, kartki, wykluczenia i kontuzje. Osobno pokryć logikę
  dogrywki i serii karnych, gdy scenariusz ją uruchamia.

Odbiór: przypadki oryginału dla każdej zaimplementowanej ścieżki, w tym skutki
dla składu i wznowienia. Widok kartki lub karnych w GUI nie jest walidacją portu.

### M7. Stan zawodników podczas meczu

- [ ] Połączyć zmiany zawodników i pozycji z właściwym momentem zastosowania,
  odświeżaniem atrybutów i ograniczeniami zmian/wykluczeń.
- [ ] Odtworzyć zmęczenie, kondycję, oceny oraz istotne modyfikatory w trakcie
  gry i ich wpływ na kolejne akcje; rzeczywiste zależności ustalić w analizie.

Odbiór: zgodne stany przed/po poleceniu i późniejszy przebieg, nie wyłącznie
zgodny caller odświeżania na osobnym zestawie danych.

### M8. Zakończenie meczu i stan przekazywany dalej

- [ ] Odtworzyć końcowe statystyki, wynik, oceny i aktualizacje zawodników oraz
  rekordów meczu, które wykonuje zakończenie spotkania.
- [ ] Wyznaczyć granicę między zakończeniem meczu a aktualizacją dnia z etapu 6;
  opisać kolejność i interfejs przekazania danych.

Odbiór: zgodny końcowy stan meczu i jego bezpośrednie skutki na scenariuszach;
pełny trening, transfery, finanse czy symulacja ligi nie są dopisywane do etapu 5.

### M9. Zintegrowany silnik bez GUI i rozdzielenie prezentacji

- [ ] Złożyć inicjalizację, kroki, polecenia i zakończenie w jeden program Odin
  uruchamiający pełny mecz konsolowo; usunąć zależność wyniku od GUI/raylib.
- [ ] Ustalić wpływ komentarza/dźwięku/prezentacji na PRNG oryginału. Zachować
  losowania wpływające na zgodność nawet przy braku prezentacji, zamiast
  zakładać, że można je pominąć lub przenieść do innego strumienia.

Odbiór: powtarzalny własny pełny mecz z tych samych wejść i PRNG, z wyjściem
w postaci śladu i stanu. Brak GUI nie może zmieniać wymaganej kolejności RNG.

### M10. Końcowa bramka zgodności etapu 5

- [ ] Porównać co najmniej dwa jawnie wybrane pełne mecze z oryginałem,
  na poziomie kolejności zdarzeń, istotnych zmian stanu i PRNG. W zestawie
  mają wystąpić bramki i zwykły koniec spotkania; dodatkowe zdarzenia szczególne
  pokryć scenariuszami celowanymi. To minimalny zestaw odbiorczy, nie dowód
  zgodności wszystkich możliwych meczów.
- [ ] Wyjaśnić i usunąć każdą pierwszą rozbieżność przed rozszerzeniem zakresu.
  Zapisać manifest scenariuszy, wyniki regresji oraz jawną listę niepokrytych
  warunków. Przegląd tej listy ma poprzedzać oznaczenie etapu jako zamkniętego.

Odbiór: silnik bez GUI oraz zgodne wybrane pełne ślady, zgodnie z bramką planu.
Testy statystyczne są dodatkiem; miliony zgodnych wyników pojedynczych funkcji
ani zgodny końcowy wynik meczu nie zastępują tej bramki.

## Najbliższy krok i zasady postępu

Wykonywać najbliższą serię z początku dokumentu: aktywne live korekt
dystansu → zależność `00600A50` → kolejny blok → ciągła integracja → live
→ granica wykonania akcji. Starsze opisy powyżej dokumentują kolejne etapy
prac; bieżący zakres i kolejność określa ta seria oraz aktualny PROGRESS.
Prace nad M1–M9 będą się częściowo przeplatać; numeracja określa rezultaty,
a nie obowiązek ukończenia wszystkich funkcji jednego obszaru przed kolejnym.
Każdy zamknięty punkt musi wskazywać kod, raport i niepokryty zakres.
