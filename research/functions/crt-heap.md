# CRT mode0 i pierwsza nieudana alokacja kolejki3013

## Zakres

Oryginalny EXE: SHA256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Oracle mapuje prywatną kopię obrazu; nie uruchamia entrypointu gry ani nie
zmienia pliku EXE. Nowy zakres obejmuje dwa kontrakty, a nie1000 kamieni TODO.

- `00944E46` malloc i `00944CF1` new → `00944E58/00944E84`.
- `00945667` realloc z NULL i istniejącym buforem; zwolnienie przez
  `009452CA` przy niezerowym wskaźniku i rozmiarze0.
- `0094895B`: rzeczywisty dispatcher użytkowego new-handlera.
- `00785D40 →00945667`, bezpośrednio i przez `00786780/007863F0`, przy
  błędzie pierwszej alokacji nowej partycji.

Wszystkie te funkcje wykonują oryginalne instrukcje. Dwanaście absolutnych
operandów CRT jest relokowanych z kontrolą wcześniejszej wartości; Windows
HeapAlloc/HeapReAlloc/HeapFree i użytkowy new-handler są jawnymi zależnościami.
CRT heap mode `DE4404=0`; prywatna sterta Windows trafia do `DE4400`.
Tryby małych bloków2/3 pozostają otwarte.

## Macierz1000 domen testowych

`4 wejścia ×10 rozmiarów ×5 budżetów błędów ×5 profili handlera =1000`.
Każda domena ma8 fixture: łącznie8000 przypadków.

Wejścia: malloc, new, realloc(NULL), realloc(existing). Rozmiary:
0,1,15,16,17,223,22300,44600,FFFFFFE0,FFFFFFE1. Budżety błędów OS:
0,1,2,3 albo zawsze. Profile handlera:

1. newmode0, bez handlera.
2. newmode1, bez handlera.
3. newmode1, callback zwraca0.
4. newmode1, callback dwukrotnie1, potem0.
5. newmode0, callback czterokrotnie-7, potem0; new wymusza próbę handlera.

Istniejący bufor ma1,15,16,17,223,22300,44600 albo65535 bajtów.
Dla pozostałych wejść ten wymiar jest powtórzeniem, nie osobną gałęzią.
Rozmiary przekraczające1000000 zawsze otrzymują NULL na granicy Windows API;
nie próbujemy rzeczywistej alokacji wielogigabajtowej. Błędy są wstrzyknięte,
a nie wynikiem doprowadzenia systemu do braku pamięci.

Porównanie obejmuje wynik NULL/non-NULL, zachowanie własności starej alokacji,
liczbę zachowanych bajtów oraz uporządkowany dziennik wywołań OS/handlera z
rzeczywistymi rozmiarami i wynikami. Oracle sprawdza zawartość zachowanego
prefiksu bajt po bajcie, HeapSize/HeapValidate oraz zajęte wpisy HeapWalk;
adresy alokacji nie są traktowane jako deterministyczne wyniki.

W mode0 rozmiar żądania OS jest zaokrąglany w górę do16; malloc(0) żąda16.
new próbuje handlera niezależnie od globalnego newmode. Dodatni i ujemny
niezerowy wynik handlera oznaczają ponowienie. Przy realloc(existing,0)
następuje free i wynikNULL; stary bufor nie pozostaje własnością callera.
Po innym błędzie realloc stary bufor i jego zawartość nadal należą do callera.
Żądanie ponadFFFFFFE0 jest odrzucane przed OS; istniejący realloc może mimo
to uruchomić handlera z niezaokrąglonym rozmiarem. malloc/new mają wczesny guard.

## Nieudana alokacja kolejki

1920 fixture:3 wejścia ×16 pierwszych odbiorców ×5 starych pojemności ×8
profili counter/ID/unread/global. Stare pojemności:0,100,200,800,1600 slotów.
Wszystkie partycje są nieprzypisane, a stare sloty są osieroconą pojemnością.
Dla dystrybutorów odbiorcy od wybranego indeksu są aktywni i pasujący;
błąd pierwszego zatrzymuje przejście przed pozostałymi.

Rzeczywiste785D40 przed wywołaniem realloc:

1. Czyści message[4] i marker218..221.
2. Zapisuje stary total do start/next partycji i zwiększa total o100.
3. Żąda nowego total*223 przez oryginalny945667.
4. Po NULL zapisuje NULL do wskaźnika kolejki, wykonuje4 wywołania
   diagnostyczne, zeruje globalB67A34 i zwraca0.

Nie cofa total/start/next; counter, ID wiadomości i unread nie zmieniają się.
Stary bufor pozostaje przy życiu na stercie, ale kolejka utraciła jego adres.
Oracle zachowuje osobny wskaźnik właściciela i weryfikuje nienaruszone bajty.
Wysłanie celowane ustawia message[222]=2, broadcast=4, wejście bezpośrednie
zachowuje bajt. Porównujemy wszystkie223 bajty i wszystkie16×3 metadane.

Port `parent_event_growing_queue` ma opcjonalny fail_allocation_at oraz
jawny `buffer_lost`. Powtórne wejście do modelu odrzuca taki stan; to jawna
bramka API modelu, **nie dodatkowy guard przypisywany oryginalnej grze**.
Efekt clears_delivery_global jawnie sygnalizuje zerowanie B67A34.
Slice ring przechowuje pamięć właściciela do weryfikacji, a buffer_lost
odzwierciedla utracony wskaźnik kolejki. Nie wolno kontynuować parenta na tej
pamięci tak, jakby native realloc zwrócił sukces.

## Odbiór i dalsze granice

Uruchomienie: `python3 tools/penalty_oracle/run_crt_heap.py`.
[Raport](../experiments/crt-heap-result.json) zapisuje powtórzenia, mutacje,
23 świeże regresje, hashe źródeł i bloków CRT. Oba oracle sprawdzają ABI,
CW/TOP i SEH. Wynik:8000+1920=9920 przypadków /0 różnic,1052+281=1333 wykryte
mutacje;23 świeże regresje bez różnic. CRT wykonał1928 udanych wywołań OS,
7928 wstrzykniętych błędów i4928 callbacków handlera;200 razy zwolnił bufor.
W kolejce1536 niepustych starych alokacji zachowało własność po utracie
wskaźnika;7680 wywołań diagnostycznych pozostało adapterami.

Otwarte: późniejsza nieudana alokacja po wcześniejszych zapisach, propagacja
błędu przez419AD0/419840, udany zintegrowany rodzic z realCRT zamiast adaptera,
CRT2/3, rzeczywiste formatowanie/diagnostyka, reakcja81/expiry oraz live i pełny
mecz. Wcześniejsze serieV/W nadal używają udanych adapterów alokacji; nowe
próby nie zmieniają wstecznie ich granicy walidacji.
