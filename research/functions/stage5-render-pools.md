# Kolejna seria1–5: zakres rzeczywiście wykonany

Stan2026-10-24. OryginalnyEXE SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Ghidra12.1.4/MCP7 działa na8089; pełna ścieżka programu
`/older/cm0102.exe` rozstrzyga duplikaty nazw. Plik w butelcecm01-02 jest
identyczny zgame/cm0102.exe. Eksporty dekompilacji wstage5-render-*-decompile.json.

##1.419C60

Oryginalne instrukcje419C60 i dostęp do pól785830 wykonują się w prywatnym
procesie. Port `render3013_plan` odwzorowuje wybór szablonu, wariant nazwy,
przekazanie tekstu i kolejność celów odsyłaczy.16384fixture obejmują nagłówek/
treść, czteryID gracza, osiem rodzajów, progi dni6/7, brak narodu, brak managera,
brak klubu managera, zgodny/inny klub, opcjonalny drugi klub i trafienie lookupu.
Nieobsługiwany rodzaj pozostawia wcześniejszy scratch tekst (brak formatowania).

Granice obserwatorów:name53E140, lokalizacja66F4E0, konstrukcja tekstu4AE660,
lookup53E990 i odsyłacz4AE8A0. Są jawne; nie są dowodem zgodności ich wnętrza.
112mutacji wykrytych. Szablony3013 opisują m.in. nieobecność/AWOL i powrót
po urlopie; nie utożsamiać ich z wiadomością2001 o końcu kontuzji.

### Angielski tekst bez odmiany

`localization_plain.c` wykonuje rzeczywiste66F4E0→9470CE→947C67,
przy language9EB2DC=-1 lub0 i bez plików tłumaczeń.96prób:sześć szablonów
×osiem nazwASCII ×dwa ustawienia języka. Nazwy obejmują pustą, apostrof,
procent, wielokrotne spacje i63znaki. Port `localization_plain_3013` porównuje
całe1024bajty wraz z ogonemA5;48mutacji wykrytych.

`render3013_text.c` łączy oryginalny419C60 z tym formatterem:3360fixture
wybranych z wcześniejszej domeny. Observer zachowuje wszystkie argumenty
wywołania i przekazuje sterowanie do oryginalnej funkcji; nie tworzy tekstu.
Model porównuje plan, gotowy tekst i cele odsyłaczy;66mutacji wykrytych.
Granice pozostają wlookupie nazwyPlayer i konstrukcji GUI. Pozostałe szablony
z{} lub{s}, odmiana i zewnętrzne tłumaczenia nie są częścią tego wyniku.

##2.CRT

24przebiegi:mode2/3 ×rozmiary16/223/480/1016 ×256/4096/16384bloków.
Współistnienie, sprawdzenie wszystkich bajtów, zwolnienie co drugiego, realloc
pozostałych do połowy lub +1024, ponowne zapełnienie dziur, ponowna kontrola
całej zawartości i zwolnienie.165888początkowych bloków,26977536bajtów
zachowanego prefiksu. Oryginalny memmove94F0F0 potrzebuje47relokacji tablic
skoków; brakujące relokacje wykryła awaria wyłącznie prywatnego oracle.

8profilów świeżej inicjalizacji:mode2/3 ×brak błędu/HeapAlloc/reserve/commit.
Trzy rzeczywiste nieudane inicjalizacje; pozostałe profile nie trafiają w daną
funkcję OS. Mode2 przy błędzie commit zwalnia rezerwację; brak żywych alokacji
po nieudanej inicjalizacji sprawdzony przezHeapWalk/VirtualQuery.
Port `crt_pool_init_contract` opisuje wyłącznie inicjalizację. Obciążenie
weryfikuje publiczną klasyfikację i zawartość, nie implementuje własnej puli.
72mutacje wykryte.

Dodatkowy `crt_region_failure.c`:8 przebiegów mode2/3 ×223/480bajtów
×odmowa reserve/commit po128 udanych blokach. Po32768 jednoczesnych
bloków w każdym przebiegu; wszystkie przydziały kończą się sukcesem dzięki
fallbackowi doHeapAlloc. Sprawdzono każdy bajt przed zwolnieniem, odmowy
OS rzeczywiście występują i sterta pozostaje poprawna. To native invariant
validation z identycznym powtórzeniem, nie porównanie pełnego alokatora Odin.

##3.Kolejka

128fixture ×8kolejnych oryginalnych7863F0→785D40→CRT. Osiem odrębnych par
odbiorców;16masek błędów na parzystych krokach, dwie pozycje błędu, granice
licznika i początkowe0/100slotów.256kroków z utratą bufora. Kolejne nowe
partycje odzyskują bufor przezmalloc; świeże bajtyA5 są wejściem eksperymentu.

Porównanie istniejącego modelu Odin:cała wiadomość, metadane każdej partycji,
hashe100-slotowych bloków i dziennik alokacji. Stare utracone bufory pozostają
żywe; native kontroluje ich hashe i własnośćHeapWalk przez całą sekwencję.
96mutacji wykrytych. To nie jest pełny419840 ani dowolne aliasy odbiorców.

##4.Live

Pierwsze okno miało0trafień:wiadomość była już wcześniej. Drugie okno:
39wejść62E700,69wejść58E340,1wejście630EE0 i1wejście786090.
Dla gracza1234 cztery kolejne wejścia mają caller-return62E7C2/62E7FA/63152A,
ten sam wątek i zgodny wskaźnik źródła. Reakcja jest typu6.

214pierwszych bajtów przygotowanej wiadomości2001 zgadza się z żywym slotem29
(ID30). Późniejszy snapshot ma counter31 i7wiadomości2001. Indeks kontuzji
w wierszu gracza jestFFFFFFFF. Historia wskazuje rekord44bajty przy147216;
rodzaj6 i końcoweFFFFFFFF są zgodne z obserwowaną ścieżką.

Payload archiwum nie był rejestrowany w momencie wejścia58E340; późniejszy
rekord jest potwierdzeniem pomocniczym, nie pełnym porównaniem argumentu.
Pamięć slotu kontuzji została już wykorzystana ponownie po przewijaniu dni;
nie przypisujemy jej obecnych bajtów bezpośredniemu wyjściu62E700.
Nie ma śladu wyjść/RNG ani replayu całego zdarzenia. Typ81 pomija historię
w62E700, więc wymaga osobnego scenariusza. Cleanup4/4,detachtrue,error0.
Self-test obserwatora:40trafień i cleanup4/4.

`audit_recovery_trace.py` porównuje dowody; raportrecovery-observed-live-result.json.
Duże artefakty wbuild/:trace-recovery-live.jsonl,recovery-event-aftermath.bin,
recovery-observed-history-record.bin,recovery-observed-queue.bin.

##5.Pełny mecz

PrzeglądM1–M10 potwierdza brak pełnej integracji inicjalizacji, dispatchera,
wykonania akcji i końca meczu. Dotychczasowe odcinki trace/replay nie stanowią
konsolowego silnika całego meczu. Nie można wykonać jego porównania przez samo
uruchomienie kolejnego testu. Ten punkt pozostaje zależnością implementacyjną.

##Odtworzenie

`python3 tools/penalty_oracle/run_stage5_render_pools.py`:trzy korpusy,
identyczne powtórzenia,20000/0,394mutacje,7świeżych regresji i records check;
osobno8native workloadów błędów regionów z identycznym powtórzeniem.
`python3 tools/runtime_probe/audit_recovery_trace.py`:audyt zachowanych danych
live (wymaga lokalnego pliku historii z tej kariery).

Nie zamykamy pięciu pełnych punktów ani całego etapu5 tymi wynikami.
