# Punkty1–5: kolejki, pełny rodzic, akcje/diagnostyka, CRT2/3 i dostarczenie

Zakres zlecony: pięć kolejnych punktów po `queue-heap-late`.
Nie są to1000 niezależnych kamieni TODO. Każdy wynik poniżej ma jawną domenę;
pełny stage5 i bramka porównania całych meczów pozostają otwarte.

## 1. Druga wysyłka po utracie bufora

`queue_after_loss.c` wykonuje dwie oryginalne7863F0→785D40→CRT w prywatnym
procesie. Pierwsza obejmuje odbiorców0..7, a błąd alokacji występuje na
pozycji1..8. Druga obejmuje odbiorców8..15. Pięć pojemności i osiem profili
counter/ID daje640 fixture.

- 320 fixture: druga trasa ma nowe partycje. realloc(NULL) wykonuje oryginalny
malloc i przydziela nowy bufor. Metadane starych partycji nadal istnieją,
ale ich wcześniejsza treść nie jest kopiowana do świeżego bufora. Import
Windows seeduje nowe bajtyA5 jako jawne wejście fixture.
- 320 fixture: pierwszy odbiorca drugiej trasy ma istniejącą partycję
start0/next1. Oryginał zmienia ID/counter, potem odczytujeNULL+214 pod785F43.
Oracle przechwytuje konkretny access violationC0000005 i kończy prywatne
wywołanie przez kontrolowany powrót. Nie wywołuje błędu w uruchomionej grze.

Stara alokacja jest nadal żywa: osobny wskaźnik właściciela i jej hash są
sprawdzane po drugiej wysyłce. HeapWalk potwierdza jedną lub dwie zajęte
alokacje. Port ma jawne recovered_buffer/access_fault/fault_offset i opcję
allow_recovery; domyślnie nadal odrzuca ponowne użycie utraconego bufora.
Model nie jest fizycznym alokatorem: ring reprezentuje aktualną pamięć kolejki,
a stan starego właściciela sprawdzamy przed zastąpieniem bufora.

Domena obejmuje jedną nieudaną alokację i późniejszy sukces albo opisany
odczytNULL. Nie zamyka dowolnej sekwencji wielu błędów i odzyskań ani wszystkich
aliasów odbiorców w pełnym rodzicu.

## 2. Pełny419840 z oryginalnym CRT

`parent_event_native_heap.c` wykonuje419840→419AD0→dystrybutory→785D40.
944CF1 dla listy oraz945667/944E46 dla kolejki są oryginalnymi funkcjami.
WindowsHeapAlloc/HeapReAlloc działają na prywatnej stercie; listę seedujemy69,
nowy obszar kolejkiA5. Oracles nie zastępują wyniku CRT udanym adapterem.

9600 przypadków bazowych i9600 krawędziowych dają identyczne korpusy jak
poprzednieV/W: te same dokładne efekty rodzica, f80, lista, losowania, dwie
wysyłki, wiadomości, destination i hashe bloków. Zachowano obserwowane i
nieobserwowane wykonania prefiksu/RNG, guards wejść i ABI/CW/TOP/SEH.
Udana kompozycja obu wysyłek nie korzysta już z adaptera945667.

`parent_event_native_failure.c` dodaje9600 przypadków pełnego rodzica z
błędem alokacji kolejki1..16 oraz kontrolą sukcesu17. Próg aux wymusza jedną
wysyłkę broadcast; badanie propagacji po utracie bufora do drugiej wysyłki
jest osobnym punktem1 oraz wcześniejszym kontraktem419AD0 bez odbiorcy.
7071 fixture faktycznie wywołało błąd kolejki i rzeczywistą diagnostykę;
90027 wcześniejszych/udanych zapisów porównano. Sprawdzamy wszystkie wcześniejsze efekty, zachowane alokacje, metadata/counter,
wiadomość i rzeczywisty tekst diagnostyki. Błąd alokacji węzła listy także
przechodzi przez real944CF1 zNULL na granicy WindowsHeapAlloc.

## 3. Korekta roli784100 i rzeczywista diagnostyka

Wcześniejsze TODO nazywało784100 formatterem. Dekompilacja i oryginalne bajty
wskazują, że to handler akcji wiadomości, a782B70 wybiera dostępną akcję.
Dla3013 klasyfikacja785670 zwraca4, selektor nie ma pasującej akcji i zwraca0.
784100 wraca przed wykonaniem akcji. Nagłówek/treść3013 obsługuje419C60;
nie przypisujemy mu walidacji innej funkcji.

`notify_queue_post_3013.c`:4096 prób pełnego route0→kolejka→784100/782B70,
flagi human/global, drugi klub, dedup, counter/position wrap. Rzeczywisty handler
wykonuje się przy włączonej polityce (4500 rzeczywistych wywołań). Czyści wyłącznie pierwszy bajt scratch
text, nie produkuje tekstu ani callbacka; wszystkie pozostałe bajty scratch
pozostająA5. Port `notify_queue_post_3013` ma taki sam kontrakt.

`diagnostic_text.c`:256 prób rzeczywistych944CFF(splitpath),90D130(version)
i944C9F/947C67(sprintf).16 ścieżek ASCII i granice signed32 numeru linii.
Porównujemy pełne bufory drive/dir/name/extension/text z nietkniętymi ogonami.
Oryginalny szablon `v%s %s.%s %d` dodaje własną kropkę, mimo że extension
już zaczyna się kropką. Faktyczny wynik dla błędu kolejki to:
`v3.9.68 news..cpp 8045`. Port zachowuje obie kropki.

Ten sam prawdziwy graf diagnostyki wykonuje pełny419840 z punktu2. Granicą
jest wyłącznie5E8290 pokazujące okno; oracle przechwytuje tytuł i gotowy tekst,
porównuje go i zapisuje64-bajtowy bufor do korpusu. Nie ma adapterów treści
944CFF/90D130/944C9F w tym nowym ciągłym oracle.

Pełne renderowanie nagłówka/treści419C60, lokalizacja i GUI pozostają osobnym
zakresem. Zamknięty jest wskazany handler784100 dla3013 oraz diagnostyka.

## 4. Tryby małych bloków CRT2/3

`crt_small.c` uruchamia prawdziwe inicjalizatory94968F(mode2) i948B48(mode3),
prywatneHeapCreate/VirtualAlloc oraz oryginalne malloc/realloc/free/memcpy.
Tablice skoków memcpy są relokowane wraz z operandami instrukcji. Nie ma
adaptera alokacji ani kopiowania dla badanych ścieżek.

450 fixture:2 tryby ×15 starych ×15 nowych rozmiarów. Rozmiary obejmują0,
1,15,16,17,223,479,480,481,496,1008,1016,1017,1024,22300. Porównujemy klasę
alokacji (pula wirtualna/heap), zachowany prefiks, zwolnienie, próg i rezerwacje.
Native sprawdza wszystkie zachowane bajty, ABI/CW/TOP/SEH i stertę.

Istotna asymetria mode2: malloc dopuszcza wyrównany rozmiar<=480, a realloc
małego bloku wymaga wyrównanego rozmiaru<480. Przekroczenie przenosi doheap;
późniejsze zmniejszenie bloku heap nie przenosi go z powrotem do puli.
Mode3 używa progu1016. `crt_small_contract` portuje te obserwowalne reguły.

To domena świeżo zainicjalizowanych pul z jednym malloc/realloc/free i udanymi
wywołaniami OS. Presja pamięci, fragmentacja, wiele współistniejących bloków
i błędy inicjalizacji/powstawania regionów nadal są otwarte.

## 5. Reakcja81, wygasanie i aktualne dane live

`notify_reaction_delivered.c` usuwa dawną granicę capture końcowej wysyłki.
12800 przypadków wykonuje630EE0 aktywnej81, prawdziwe aktualizacje gracza,
zagnieżdżoneBC0 oraz rzeczywisty786090(route4)→broadcast→kolejka2001.
Dla count32 jest jeden aktywny górny manager, dla16 nie ma odbiorców;
12288 końcowych wiadomości faktycznie zapisano.
Zagnieżdżone i końcowe zdarzenia współdzielą ring, next/unread/counter;
native guards dopuszczają tylko faktycznie przesuniętą liczbę slotów (do2).
Port `notify_reaction_81_delivered` porównuje także końcową wiadomość w kolejce,
bez resetowania counter po zagnieżdżonym zdarzeniu.

`recovery_expiry_native_heap.c`:2624 ciągłe62E700→historia→przygotowanie→
kolejka z realCRT. Zachowuje prawdziwy plik historii w build/ oraz sprawdzenie
archive-before-notify-before-invalidation. Korpus identyczny z wcześniejszą
wersją przy udanym adapterze; teraz alokator kolejki jest oryginalny
(77 rzeczywistych alokacji,1236 zapisów historii). To
odrębna ciągła ścieżka, nie twierdzenie o jednym workflow expiry→aktywna81.

Aktualny tylko odczytowy snapshot zweryfikowanej izolowanej gry zawiera6
wiadomości2001.12 prywatnych replayów (zachowany ID/nowy ID) jest zgodnych;
powtórzenie identyczne. Dowód dotyczy danych z żywej kolejki, nie obserwacji
wykonania expiry/history lub aktywnej81 w procesie gry. Pełny taki ślad live
pozostaje otwarty; gra nie została zmodyfikowana przez te próby.

## Narzędzia i odbiór

GhidraMCP7 nasłuchuje na8089 i ma otwarty właściwycm0102.exe. Skonfigurowany
connector8080 nie odpowiada; endpointy dekompilacji pluginu7 zwracają
SleighLanguageDescription. Standardowy headlessGhidra12.2 poprawnie zdekompilował
funkcje na osobnej kopii projektu w/tmp, w trybie readOnly. Nie zmieniono
konfiguracji pluginu ani oryginalnego otwartego projektu. Źródło pomocniczego
skryptu: `tools/ghidra/CMReadDecompile.java`; log: `build/ghidra-decompile-copy.log`.

Runner `tools/penalty_oracle/run_stage5_next_five.py` buduje i powtarza dziewięć
korpusów, porównuje porty, wykonuje celowe mutacje oraz świeże regresje.
[Raport](../experiments/stage5-next-five-result.json) jest źródłem końcowych
liczb, hashy i zakresów. Powtórzenia wszystkich dziewięciu korpusów identyczne;
1115 celowych mutacji wykrytych,28 świeżych regresji i records check poprawne.
Łącznie49666 nowych fixture, niezależnie od12
live-derived replayów. Każda wymieniona luka pozostaje jawnie otwarta.
