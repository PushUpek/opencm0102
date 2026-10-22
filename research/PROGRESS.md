# Postęp analizy CM 01/02

Aktualizacja: 2026-10-22. Lista jest aktualizowana podczas pracy w tym czacie.

## Punkt 10 — alternate odbiorcy i mutacje flag w ciągłej wiadomości — 2026-10-22

- [x] Gotowy port `records.notify_manager_message` przeszedł bez zmian
  nowy ciągły oracle: gate/polityka → resolver/alternate/parent → prawdziwy
  odczyt flagi → konstruktor/settery → granica dispatchera.
- [x] 1312 / 0 różnic, wszystkie 82 pary × 16 profili: 1230 wiadomości,
  82 odrzucenia, tokeny 1/2 w 1065/165 przypadkach. Flaga źródła zmieniona
  246 razy, rodzica 82 razy; pierwszeństwo wcześniejszej pary i parent fallback
  sprawdzone. Powtórzenie identyczne, 320 mutacji wykrytych.
- [x] Wszystkie cztery flagi, odczyty/argument odbiorcy i 222 bajty wiadomości
  zgodne; pozostałe dane źródłowe oraz ABI/x87/SEH zachowane.
- [ ] Następne: rzeczywista kolejka 00786090 → 007861E0 → 00785D40;
  przyjęta kategoria 12 i pełne wygaśnięcie/refresh/live pozostają otwarte.

Walidacja zestawu przed commitem: pięć świeżych oracle, łącznie 21 792
przypadki / 0 różnic i 663 wykryte mutacje; trzy pakiety Odin przechodzą
`check -no-entry-point`. Zweryfikowano hashe 44 źródeł i pięciu korpusów.

[Kontrakt i odtwarzanie](functions/notify-alternate-message.md),
[wynik](experiments/notify-alternate-message-result.json).

## Punkt 10 — gate z menedżerami przodków i resolverem — 2026-10-22

- [x] `records.notify_manager_message`: ciągłe 00630EE0 → gate/polityka
  z 005FD480/005FD6B0 → resolver przez przodków → prawdziwy odczyt flagi
  → przygotowanie wiadomości. Obserwowany argument menedżera, bez stubu
  wyniku polityki/resolvera/odczytu; dispatcher pozostaje przechwyceniem.
- [x] 8192 / 0 różnic: 5104 wiadomości, 3088 odrzuceń; tokeny odbiorcy
  1/2 w 2550/2554 przypadkach. Powtórzenie identyczne, 224 mutacje wykryte,
  cztery flagi klubowe i 222 bajty wiadomości zgodne; ABI/x87/SEH oraz dane
  źródłowe zachowane. Status words bypassowane przez rzeczywiste flag=1;
  zachowana tożsamość wybranego menedżera przy kolejnych przodkach.
- [ ] Udany alternate lookup z mutacją flag, rzeczywista kolejka,
  przyjęta kategoria 12 oraz pełne wygaśnięcie/refresh/live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/notify-manager-message.md),
[wynik](experiments/notify-manager-message-result.json).

## Punkt 10 — gate/wiadomość przez przodków bez menedżera — 2026-10-22

- [x] `records.notify_parent_message`: oryginalne gate i polityka z parent
  lookup, łańcuchy długości 1..4 w obu kierunkach slotów. Uprawniony menedżer
  źródła daje zgodę przed przejściem; pozostałe profile odrzuca koniec łańcucha.
- [x] 4096 / 0 różnic: 2048 wiadomości, 2048 odrzuceń, w tym 512 typów 77
  bez RNG. Powtórzenie identyczne, 46 mutacji wykrytych, 222 bajty wiadomości
  i argumenty zgodne; ABI/x87/SEH oraz dane źródłowe zachowane.
- [ ] Przodkowie z menedżerami i ciągły resolver po zgodzie pozostają otwarte.
  Dispatcher nadal tylko przechwytuje wiadomość; bez rzeczywistej kolejki.

[Kontrakt i odtwarzanie](functions/notify-parent-message.md),
[wynik](experiments/notify-parent-message-result.json).

## Punkt 10 — ciągłe gate i wiadomość dla trasy 0 — 2026-10-22

- [x] `records.notify_gated_message`: realne 00630EE0 → 007875E0
  → polityka/resolver/read → konstruktor/data/settery. Payload współdzielony
  z poprzednim portem, zachowana kolejność odrzucania i ignorowanych pól.
- [x] 4096 / 0 różnic, 2048 wiadomości / 2048 odrzuceń, w tym 512
  odrzuceń kategorii 12 bez RNG. Trasa low-byte=0, bezpośredni gate;
  argumenty przekazania i 222 zainicjalizowane bajty zgodne.
- [x] Powtórzenie identyczne, 32 mutacje wykryte; ABI/x87/SEH oraz
  source/club/nation/names/manager table zachowane. Regresja poprzedniej
  wymuszonej trasy po refaktorze: 4096 / 0 różnic i 41 mutacji wykrytych.
- [ ] Dispatcher jest granicą przechwycenia: niczego nie dopisano do
  kolejki. Gate przez rodziców, realna kolejka, przyjęta kategoria 12 oraz
  całe wygaśnięcie/zimne odświeżanie/live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/notify-gated-message.md),
[wynik](experiments/notify-gated-message-result.json).

## Punkt 10 — pełny bounded resolver i korekta katalogu — 2026-10-22

- [x] `records.club_manager_resolve`: ciągłe 0053CA90 → 00540A50 /
  0053B3D0, do czterech klubów, wszystkie flagi +244 i token menedżera.
  Alternatywny klub bez menedżera prowadzi do rodzica oryginalnego źródła.
- [x] Nowe wejście ujawniło brak ostatniej pary: katalog ma 82, nie 81.
  Ostatni blok wpada w test bez JMP. Uzupełnione fixture/katalog/checkery,
  ponowiony wcześniejszy oracle: 1312 / 0 różnic, 984 złożenia, 88 mutacji.
  Wcześniejsze twierdzenie o kompletnych 81 parach wycofane.
- [x] Nowy cały resolver: 1312 / 0 różnic, 164 null / 903 token1 /
  245 token2; każdy z czterech flagów zmieniony w 82 przypadkach.
  Powtórzenie identyczne, 96 mutacji wykrytych. Cały resolver ma pomiar
  ABI/x87/SEH i pełnych zapisów; rzeczywiste helpery, bez atrap wyników.
- [x] Domknięcie trzech ciał: 1225 instrukcji; katalog obu kierunków
  sprawdzany statycznie, żeby końcowa para nie mogła znów wypaść.
- [ ] Gate/wiadomość/kolejka i reakcje RNG, pełne zimne odświeżanie/live
  pozostają otwarte. To resolver w bounded grafie, bez utworzenia wiadomości.

[Kontrakt i korekta poprzedniego wyniku](functions/club-manager-resolver.md),
[wynik](experiments/club-manager-resolver-result.json).

## Punkt 10 — alternatywne kluby i resolver menedżera — 2026-10-22

- [x] `records.club_alternate`: wcześniejszy podzbiór 81 par (korekta powyżej)
  00540A50, warunki narodu/flag, kierunek i rzeczywisty zapis club+244.
  Forward odrzuca tylko -1; reverse odrzuca każdy signed ujemny cel.
  Surowe wyniki adresowe pozostają oddzielone od bezpiecznego dereference.
- [x] 1296 przypadków / 0 różnic: 81 par × 16 profili, 729 trafień,
  243 wyzerowania flagi. Pierwszeństwo wcześniejszej lewej pary sprawdzone.
  `club_alternate_resolve`: 972 rzeczywiste złożenia 0053CA90 → 00540A50,
  405 niezerowych menedżerów; niebezpieczne adresy nie są odczytywane.
- [x] 1076 instrukcji i 502 relokacje helpera zgodne z EXE; identyczne
  powtórzenie i 88 mutacji wykrytych. ABI/x87/SEH sprawdzone wokół
  samodzielnego helpera; złożenie nie ma osobnego pomiaru ABI. Jeden korpus.
- [ ] Nadrzędny fallback resolvera, ciągłe gate/wiadomość/kolejka,
  reakcje losowe oraz pełne zimne odświeżanie/live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/club-alternate.md),
[wynik](experiments/club-alternate-result.json).

## Punkt 10 — bezpośrednia bramka odbiorcy 007875E0 — 2026-10-22

- [x] `records.notify_gate_direct` i `notify_manager_flag`: cały oryginalny
  gate, bezpośredni resolver 0053CA90 i rzeczywisty odczyt 005FD210.
  Ustalona różnica argumentów (club,1,1,null,0) względem polityki wygaśnięcia.
  Nie ma zmiany wybranego menedżera; wynik odczytu +9A01 jest odrzucany.
- [x] 4096 przypadków / 0 różnic: 2048 zgód / 2048 odmów, w tym
  1640 zgód mimo zerowego odczytu i 1024 zgody dla ID poza tabelą.
  To syntetyczne sprawdzenie semantyki helpera, bez twierdzenia o live.
- [x] Oryginalny gate/polityka/resolver/read, brak atrap osiągniętych helperów;
  561 instrukcji i 76 relokacji zgodnych. Powtórzenie identyczne, 16 mutacji
  wykrytych, ABI/x87/SEH i club/table zachowane. Pozostał jeden korpus.
- [ ] Alternatywny/nadrzędny resolver 00540A50, złożenie gate/wiadomości,
  rzeczywista kolejka i kategoria 12 oraz pełne odświeżanie/live otwarte.

[Kontrakt i odtwarzanie](functions/notify-gate.md),
[wynik](experiments/notify-gate-result.json).

## Punkt 10 — przygotowanie wiadomości 00630EE0 — 2026-10-22

- [x] `records.notify_message_prepare`: 222 zainicjalizowane bajty,
  jedenaście parametrów, surowa data i flagi. Zachowane signed byte/word
  oraz unsigned word; dwa niezainicjalizowane końcowe bajty poza porównaniem.
- [x] 4096 przypadków / 0 różnic, 16 typów bez reakcji losowej × 256
  kodowań pierwszego bajtu. Oryginalny konstruktor, data i settery, oryginalny
  RET20; argumenty dispatchera sprawdzone na granicy z obserwatorem RET24.
  Nie wykonano dopisania powiadomienia do kolejki.
- [x] 622 instrukcje, 17 relokacji i 128 bajtów kategorii zgodnych
  z EXE; powtórzenie identyczne, 41 mutacji wykrytych, ABI/x87/SEH i wejścia
  zachowane. Wymuszony niski bajt trasy=1, bez gate i kategorii 12.
- [ ] Gate 007875E0, realny dispatcher/kolejka dla trasy 0 i reakcje/RNG
  typów 77..81 pozostają otwarte; potem ciągłe złożenie z wygaśnięciem.

[Kontrakt i odtwarzanie](functions/notify-message.md),
[wynik](experiments/notify-message-result.json).

## Punkt 10 — przodkowie z menedżerem, flaga wyzerowana — 2026-10-22

- [x] `records.club_notify_manager_chain`: rzeczywiste ścieżki
  00600A50 → 005FD480/005FD6B0, flagi bajtowe i warunek signed <400.
  Port zachowuje wybrany wskaźnik menedżera pomiędzy klubami.
- [x] 8192 przypadki / 0 różnic: bajty 0..255, dwie klasy helpera,
  brak relacji/399/400/-1 i cztery kształty polityki. 1530 zgód,
  6662 odmowy; 1024 przypadki ignorowania innego późniejszego menedżera.
- [x] Oryginalny caller i wszystkie osiągnięte helpery, bez atrap wyników;
  591 instrukcji i 78 relokacji sprawdzonych. Powtórzenie identyczne,
  32 mutacje wykryte; ABI/x87/SEH i pełne club/source/table zachowane.
  Wcześniejszy checker rodziców po ponownym buildzie: 4096 / 0 różnic.
- [ ] Pozostają skutki 00630EE0 i złożenie z wygaśnięciem/historią;
  inne argumenty/układy, null-diagnostyka i standalone output 005FD6B0
  poza bieżącym kontraktem. Pełne zimne odświeżanie i live otwarte.

[Kontrakt i odtwarzanie](functions/club-notify-manager.md),
[wynik](experiments/club-notify-manager-result.json).

## Punkt 10 — przejście do klubu nadrzędnego — 2026-10-22

- [x] `records.club_notify_parent` i `club_parent_address`: oryginalne
  00600A50 → 0053B3D0, surowy rekord powiązania i krok 581 bajtów.
  Bounded domena: najwyżej cztery kluby, przodkowie bez menedżera.
- [x] 4096 przypadków / 0 różnic: po 1024 dla długości 1..4,
  dwie kolejności fizycznych slotów, 1536 zgód i 2560 odmów.
  16384 dodatkowe rzeczywiste wyniki mapowania wskaźników porównane
  z adresem portu. Liczba 3840 przejść polityki jest wyliczona z fixtures,
  nie stanowi licznika zdarzeń zaobserwowanych w runtime.
- [x] Identyczne powtórzenie, 24 mutacje wykryte; ABI/x87/SEH i pełne
  club/table zachowane. Cykl i nieprzydzielony indeks odrzucane przez port;
  takie niepoprawne grafy nie były uruchamiane w oryginale.
- [ ] Przodkowie z menedżerem przy wyzerowanej fladze (005FD480/005FD6B0),
  skutki 00630EE0, złożenie z wygaśnięciem i pełne odświeżanie/live otwarte.

[Kontrakt i odtwarzanie](functions/club-notify-parent.md),
[wynik](experiments/club-notify-parent-result.json).

## Punkt 10 — bezpośrednia polityka powiadomień klubowych — 2026-10-22

- [x] `records.club_notify_immediate`: 00600A50 dla faktycznych argumentów
  wygaśnięcia (club,0,1,null,0), w domenie bez przejścia do klubu nadrzędnego.
  Rzeczywiste helpery 005FE040/0053B900/005409B0, bez podstawiania wyników.
- [x] 4096 przypadków / 0 różnic: 1536 zgód, 2560 odmów, obecność/ID
  menedżera, oba dwordy flag i granice signed ID klubu. Identyczne powtórzenie,
  8 mutacji wykrytych; ABI/x87/SEH oraz pełne club/table zachowane.
  407 instrukcji i 58 relokacji sprawdzonych. Pozostawiony jeden korpus.
- [ ] Przejście do klubu nadrzędnego i dalsze ścieżki po wyzerowaniu flagi,
  rzeczywiste skutki 00630EE0 oraz ciągłe złożenie z wygaśnięciem/historią
  pozostają otwarte. Wynik true jest decyzją, nie utworzonym powiadomieniem.

[Kontrakt i odtwarzanie](functions/club-notify.md),
[wynik](experiments/club-notify-result.json).

## Punkt 10 — ciągłe wygaśnięcie i historia plikowa — 2026-10-22

- [x] `records.recovery_expiry_history`: 0062E700 → 0058E340,
  archiwizacja oryginalnego urazu, publikacja offsetów i unieważnienie.
  Pełne wyjścia dla ID poza count/nieaktywnego indeksu oraz pominięcie typu 0x51.
- [x] 4096 przypadków / 0 różnic: cztery tryby pliku × wszystkie 256
  typów × cztery warianty wejścia. 2040 archiwizacji, 2048 unieważnień,
  8 cichych typów 0x51; po 1024 wyjścia ID i nieaktywnego indeksu.
- [x] Rzeczywisty zagnieżdżony CALL i oryginalny RET8, bez podmiany
  helperów; sześć adapterów CRT operuje na prawdziwym pliku tymczasowym.
  Podczas zapisu potwierdzony pełny pierwotny payload i aktywny indeks.
  Powtórzenie identyczne, 96 mutacji wykrytych, ABI/x87/SEH i strażniki zgodne.
- [ ] Powiadomienia klubowe 00600A50 → 00630EE0, błędy I/O i ciągłe
  złożenie dat/liczników/ogólnego ogona, pełne zimne odświeżanie/live otwarte.

[Kontrakt i odtwarzanie](functions/recovery-expiry-history.md),
[wynik](experiments/recovery-expiry-history-result.json).

## Punkt 10 — zapis historii urazu 0058E340 — 2026-10-22

- [x] `records.injury_history_add`: niezależny obraz pliku z węzłami
  48+4 bajty, head/tail jako offsety; cztery udane ścieżki dodania/nadpisania.
  Bounded domena: wyrównane węzły, maksymalnie 208 bajtów, bez błędów I/O.
- [x] 1024 przypadki / 0 różnic, wszystkie kodowania bajtów payloadu.
  Oryginalny helper od wejścia do RET12 steruje prawdziwym plikiem tymczasowym;
  sześć funkcji CRT podłączonych do CRT harnessu, bez podstawiania wyników I/O.
  To nie jest walidacja wnętrza oryginalnego CRT gry.
- [x] 485 instrukcji i 61 relokacji sprawdzonych, identyczne powtórzenie,
  20 mutacji wykrytych. Porównane head/tail/długość i bajty pliku,
  ABI/x87/SEH i payload zachowane. Plik tymczasowy i duplikaty usunięte.
- [ ] Złożenie z 0062E700 musi potwierdzić zapis przed unieważnieniem;
  powiadomienia klubowe, błędy I/O, pełne odświeżanie i live pozostają otwarte.

[Kontrakt i odtwarzanie](functions/injury-history.md),
[wynik](experiments/injury-history-result.json).

## Punkt 10 — ciche unieważnienie urazu 0062E700 — 2026-10-22

- [x] `records.recovery_expiry_silent`: cały helper od wejścia do RET8
  dla obecnego rekordu i osiągniętego typu 0x51, gdy flag=0 lub club+39=null.
  Rzeczywiste zapisy injury[0]=FF i row+0E=-1; zachowana kolejność wyjść.
- [x] 12288 przypadków / 0 różnic: 8192 unieważnienia, 2048 wyjść poza
  globalny count i 2048 wyjść nieaktywnego indeksu. Oryginalny helper bez
  atrap callees, 97 instrukcji zgodnych z dekoderem, 44 w warunkowym grafie.
  Identyczne powtórzenie, 24 mutacje wykryte; ABI/x87/SEH, rekord źródłowy
  i strażniki tabel zachowane. Pozostawiony jeden korpus.
- [ ] Typy inne niż 0x51 prowadzą do historii plikowej 0058E340;
  powiadomienie wymaga 00600A50 → 00630EE0. Te skutki oraz ciągłe złożenie
  dat/liczników/wygaśnięcia/ogona i pełne zimne odświeżanie/live są otwarte.

[Kontrakt i zakres](functions/recovery-expiry.md),
[wynik](experiments/recovery-expiry-result.json).

## Punkt 10 — liczniki aktywnego urazu — 2026-10-22

- [x] `records.recovery_active_partition`: pięć gałęzi podziału dni w
  0062C83A..0062C8B5. Zachowane signed progi, równości i ujemne wyniki;
  czwarty licznik pozostaje zerowy. Dni wejściowe ograniczone do 0..4096.
- [x] 65536 oryginalnych przebiegów fragmentu / 0 różnic; wszystkie pięć
  gałęzi, 11242 ujemne wyniki, 25664 żądania wygaśnięcia. Powtórzenie
  identyczne, 25 mutacji wykrytych, 41 instrukcji zgodnych z dekoderem EXE.
- [x] Argumenty manager/record/flag=1 na granicy 0062E700 potwierdzone;
  jego ciało zastąpione obserwatorem granicy, więc skutki wygaśnięcia nie
  są tu wykonywane ani uznane za przeniesione. Zachowany jeden korpus.
- [ ] Następne: pełne skutki 0062E700, złożenie dat/liczników/ogólnego
  ogona numerycznego, klubowe query/cache/RNG i pełne odświeżanie/live.

[Kontrakt i zakres](functions/recovery-partition.md),
[wynik](experiments/recovery-partition-result.json).

## Punkt 10 — polityka indeksu i złożenie z adresem daty — 2026-10-22

- [x] `records.club_record_upper_partition` i `club_date_selector`:
  005409B0 → 0076D780 dla obecnego rekordu. Odtworzone zawijanie SUB,
  porównanie ze znakiem i pełna flaga 32-bit, nie tylko jej dolny bajt.
- [x] 65536 przypadków oryginalnego predykatu/selektora/adresu, 0 różnic;
  prawdziwy zagnieżdżony predykat i przekazanie wyniku selektora do 0076E040.
  Wszystkie trzy indeksy; 23440 rozbieżności względem błędnego unsigned CMP,
  24576 niezerowych flag z zerowym dolnym bajtem. Powtórzenie identyczne,
  8 mutacji wykrytych, ABI/x87/SEH i pamięć wejściowa zachowane.
- [x] Regresja poprzedniego helpera adresu: ponowny build, 65536 / 0 różnic.
  Zapisany audyt 75 instrukcji i dwóch relokacji; zachowany jeden nowy korpus.
- [ ] Aktywny uraz/liczniki ogona, 0062E700, klubowe query/cache i RNG,
  pełne odświeżanie oraz live pozostają otwarte. Null-diagnostyka poza kontraktem.

[Kontrakt i odtwarzanie](functions/club-date-selector.md),
[wynik](experiments/club-date-selector-result.json).

## Punkt 10 — zimne odświeżanie: mapa i adres daty klubowej — 2026-10-22

- [x] Rozdzielone gałęzie aktywnego urazu/wygaśnięcia oraz obu wskaźników
  klubowych. Pięć kompletnych eksportów zależności, 538 instrukcji zgodnych
  z niezależnym disassembly oryginalnego EXE. Ujawnione dalsze wywołania,
  cache dat oraz zmiany tabeli urazów i historii; graf pozostaje otwarty.
- [x] `records.club_date_address`, pełne 0076E040: 65536 oryginalnych
  wywołań, 0 różnic, 256 kodowań indeksu, ujemne indeksy i zawijanie
  adresu 32-bit. Identyczne powtórzenie, 7 mutacji wykrytych, ABI/x87/SEH
  i wejściowa pamięć zachowane. Pozostawiony jeden korpus.
- [ ] Kolejne granice: polityka 005409B0 → 0076D780, liczniki aktywnego
  urazu, skutki 0062E700, query/cache klubowe i RNG. Dziedziny dotychczasowych
  pełnych portów pozostają ograniczone do uprzednio zweryfikowanych ścieżek.

[Mapa, kontrakt i odtwarzanie](functions/recovery-cold.md),
[wynik oracle](experiments/club-date-address-result.json).

## Punkt 10 — inwariant pierwszego gracza u callerów — 2026-10-22

- [x] Wszystkie siedem bezpośrednich CALL 006CFE10 wymaga niezerowego
  pierwszego wskaźnika: jeden jawny TEST/JZ, sześć poprzedzających odczytów
  [ESI+19E]. Rejestr gracza pozostaje niezmieniony do przekazania argumentu.
- [x] Spis Ghidry potwierdzony niezależnym skanem disassembly całego EXE;
  brak bezpośredniego JMP do helpera. Sprawdzone bajty bloków i 47 adresów
  bez rozpoznanych wejść omijających warunek. Zapisany odtwarzalny audyt.
- [ ] Dowód dotyczy zwykłego sterowania przy niezmapowanej stronie null;
  nie zastępuje live ani pełnej analizy pośrednich wywołań. Następne:
  zimne ścieżki odświeżania i pozostały graf helperów z punktu 10.

[Dowód, tabela wywołań i audyt](functions/action-entry-callers.md).

## Punkt 10 — first-null: potwierdzona granica poprawnego wejścia — 2026-10-22

- [x] Założenie, że first=null/second!=null można połączyć z pętlą jako
  normalną gałąź, wycofane. Oryginał skacze nad pierwszym ryzykiem, lecz
  podczas drugiego bezwarunkowo wykonuje 006D0039 MOV ECX,[ESI+6D]
  z ESI=0. Rzeczywisty odczyt adresu 0x6D kończy się ACCESS_VIOLATION.
- [x] 12288 przypadków, PC24/53/64: 6144 przechwycone oryginalne AV
  i 6144 rzeczywiste powroty dla obu null; 60642 RNG, 2304 odświeżenia
  i 2304 klasyfikacje przed wyjątkiem. Flagi 0/1/255/DEAD0000 niczego
  nie omijają. Baseline/observer i powtórzenia zgodne, pełne częściowe
  rows/date/RNG/locals porównane z niezależnymi portami; 39 mutacji wykrytych.
- [x] Przejęcie wyjątku/unwind jest wyłącznie odzyskaniem sterowania przez
  prywatny harness, nie poprawnym RET20 oryginału. Gotowe porty pełnego
  wejścia odrzucają first-null: sprawdzone względem akceptowanych wejść
  kontrolnych, przy zmianie tylko pierwszego tokena. Zachowany jeden korpus.
- [x] Inwariant dla siedmiu bezpośrednich wywołań potwierdzony statycznie;
  [osobny dowód](functions/action-entry-callers.md). Brak dowodu live.
  Zimne rekordy, pozostały graf helperów, caller/source+198/epilog,
  integracja i live nadal otwarte. Nie powstał sztuczny port normalnego wyniku.

[Kontrakt](functions/action-first-null.md), [format](structures/action-first-null-oracle-v1.md),
[wynik i audyt](experiments/action-first-null-result.json).

## Punkt 10 — ciągłe wejście/ryzyko/pętla dla obecnego pierwszego — 2026-10-22

- [x] `geometry.action_risk_loop`: od rzeczywistego 006CFE10 przez
  prefiks, oba ryzyka, zerową flagę, pełną pętlę i prawdziwe helpery
  do oryginalnego powrotu. Pierwszy obecny i field+4D>=4000; brak resetu
  RNG i podstawiania obserwowanych risk locals przy połączeniu.
- [x] 24576 przypadków / 180642 uporządkowanych RNG / 0 różnic,
  PC24/53/64: 130827 prefiks/ryzyko + 49815 pętla/zdarzenia. Po 6144
  przypadki każdej postaci pary, 18234 przebiegi przez oba indeksy.
  3267 rzeczywistych wywołań, 2436 rejestracji, wszystkie 11 kodów.
- [x] 18 sekwencji 2→5 z prawdziwego prefiksu/ryzyka: pierwsza zmienia
  RNG w 15 i rejestr w 9. Pełne rows/date scratch, aliasy, argumenty,
  stany po każdym zdarzeniu i końcowe zgodne; 48 nowych alokacji,
  221232 zwolnienia, 687 setterów. Baseline/observer i powtórzenia zgodne,
  ESP/rejestry/CW/TOP/SEH zachowane; 99 celowych mutacji wykrytych,
  wcześniejsza pętla i gałąź flagowana nadal bez różnic. Zachowany jeden korpus.
- [ ] First-null w poprzedzającym ryzyku pozostaje osobnym krokiem;
  dotychczasowa pełna pętla obejmuje first-null dopiero od 006D01FC.
  Ograniczenia zimnych ścieżek rekordów oraz caller/source+198/epilog,
  integracja i live nadal otwarte. Punkt 10 nie jest zamknięty.

[Kontrakt](functions/action-risk-loop.md), [format](structures/action-risk-loop-oracle-v1.md),
[audyt](experiments/action-risk-loop-audit.json), [wynik](experiments/action-risk-loop-result.json).

## Punkt 10 — pełna pętla po ryzyku z rzeczywistymi zdarzeniami — 2026-10-22

- [x] `geometry.action_loop_events`: oryginalne 006D01FC przez oba indeksy,
  korekty, wybór, rzeczywiste helpery zdarzeń/rejestrację i oryginalne powroty.
  Brak pierwszego/drugiego, oba null, osobni gracze i alias; jeden strumień
  RNG, aktualne pola/licznik/flaga/lista przekazywane między zdarzeniami.
- [x] 12288 przypadków / 48120 uporządkowanych RNG / 0 różnic,
  PC24/53/64. 12546 rzeczywistych wywołań, 5316 rejestracji, 1587 setterów;
  wszystkie 11 kodów i 19 miejsc CALL. 7065 przebiegów przez oba indeksy,
  282 rzeczywiste sekwencje 2→5: pierwsze zmienia RNG w 198 i listę w 129.
- [x] Stan listy po każdym zdarzeniu i stan końcowy zgodne; 2340 prawdziwych
  alokacji, 112932 zwolnienia, 99 zawinięć count 65535→0. Baseline/observer,
  arena i powtórzenia identyczne, ESP/rejestry/CW/TOP/SEH zachowane;
  82 celowe mutacje wykryte. Zachowany jeden korpus.
- [ ] Wejście oracle jest po ryzyku: factor/kind/severity są danymi wejściowymi,
  nie odpowiedziami helperów. Następne: ciągły prefiks/ryzyko → pętla, także
  first-null; pozostałe zimne rekordy, duże helpery, source+198, caller/epilog,
  integracja i live. Pełna pętla nie oznacza całego 006CFE10 ani punktu 10.

[Kontrakt](functions/action-loop-events.md), [format](structures/action-loop-events-oracle-v1.md),
[audyt](experiments/action-loop-events-audit.json), [wynik](experiments/action-loop-events-result.json).

## Punkt 10 — próg i wybór zdarzeń pojedynczej iteracji — 2026-10-21

- [x] `geometry.action_loop_selection`: oryginalne 006D038F przez próg
  i dispatch do granic wywołań zdarzeń. Własna komenda 5, match+8EA9=4,
  partner null/same/distinct, bezpośrednie klasy i losowania 5/9/11.
  Rozróżnione oryginalne wczesne RET20 i stop przed inkrementacją indeksu.
- [x] 49152 przypadki / 77052 RNG / 0 różnic, PC24/53/64. Wszystkie
  11 kodów, 19 miejsc CALL i wyniki trzech losowań wyboru; 37356 zapisanych
  argumentów wywołań, 519 wczesnych powrotów, 1024 triplety progów zależne od PC.
- [x] Zachowane oryginalne przejście: bez partnera losowy kod 2 powoduje
  dwa kolejne wywołania 2→5 (489 przypadków), a bezpośrednia klasa 2 tylko
  jedno. Baseline/obserwator i powtórzenia identyczne; arena oraz
  ESP/rejestry/CW/TOP/SEH zgodne. 40 mutacji wykrytych, w tym zamiana
  kolejności zdarzeń/RNG. Zachowany jeden korpus.
- [ ] To izolowany selektor: helpery zdarzeń są granicami rejestrującymi
  argumenty. Dalej połączyć korekty, prawdziwe efekty/rejestrację i kolejny
  indeks z ryzykiem; pełna pętla/caller/epilog/live pozostają otwarte.

[Kontrakt](functions/action-loop-selection.md), [format](structures/action-loop-selection-oracle-v1.md),
[audyt](experiments/action-loop-selection-audit.json), [wynik](experiments/action-loop-selection-result.json).

## Punkt 10 — korekty pojedynczej iteracji pętli — 2026-10-21

- [x] `geometry.action_loop_correction`: izolowane 006D0221..006D038F,
  oba indeksy bieżącego gracza, wskazanie match+F582, komenda/field+D9
  partnera, zmiany severity dla 34/44/47 i własna komenda 5/field+79.
  Obowiązkowy zapis f32 pomiędzy korektami i signed zero zachowane.
- [x] 49152 przypadki / 0 różnic, PC24/53/64; 18432 korekty partnera,
  17532 własnej komendy 5, 1674 zmiany severity. Wszystkie 47 pozycji
  tablicy i przypadki domyślne, osiem postaci wskazań/aliasów po 6144.
- [x] 664 triplety zależne od PC, 3552 ujemne zera, 4476 quiet-NaN
  wybierających próg 2 i 30720 ignorowanych NaN partnera. Powtórzenia
  identyczne, arena bez zapisów, ESP/rejestry/CW/TOP/SEH zgodne;
  9 celowych mutacji wykrytych. Zachowany jeden korpus.
- [ ] Dalszy próg/wybór/wywołania zdarzeń i przejście do drugiego indeksu
  pozostają otwarte. To osobna iteracja przed RNG, bez ciągłego połączenia
  z ryzykiem i rejestracją; pozostałe granice punktu 10 nadal obowiązują.

[Kontrakt](functions/action-loop-correction.md), [format](structures/action-loop-correction-oracle-v1.md),
[audyt](experiments/action-loop-correction-audit.json), [wynik](experiments/action-loop-correction-result.json).

## Punkt 10 — ciągły normalny wybór i dodatnia rejestracja — 2026-10-21

- [x] `geometry.action_single_event`: 006CFE10 → rzeczywiste ryzyko obu
  graczy → selektor pierwszego przy niezerowej fladze → oryginalny helper,
  rejestracja i efekty → oryginalny RET20. Pierwsze +4D>=4000; także pełny
  powrót bez zdarzenia. Jeden strumień RNG, bez podstawiania odpowiedzi.
- [x] 24576 przypadków / 156996 uporządkowanych RNG / 0 różnic,
  PC24/53/64. 24414 powrotów bez zdarzenia, 162 wybrane wywołania,
  120 dopuszczeń/rejestracji i 42 odrzucenia przez helper. Wszystkie kody
  1..5; 6144 przypadki każdej postaci aliasów, 36 dopuszczonych Same_Player.
- [x] 24 dopisania, 96 scaleń, 21 pierwszych trafień spośród duplikatów;
  27 przykładów odróżnia efekty/RNG po scaleniu od użycia wejściowego severity.
  51 rzeczywistych alokacji i 219459 zwolnień na prywatnej stercie,
  33 rzeczywiste settery; listy, arena, row/date scratch i ABI zgodne.
  Dwa korpusy identyczne; 69 celowych mutacji wykrytych, wcześniejsze
  selektor i gałąź niskiego pola nadal bez różnic. Zachowany jeden korpus.
- [ ] Otwarta pętla przy zerowej fladze/braku pierwszego gracza, pozostałe
  zimne ścieżki rekordów, duże helpery, source+198, epilog, integracja i live.
  To pełna wskazana gałąź, nie cała funkcja ani akcja. Punkt 10 otwarty.

[Kontrakt](functions/action-single-event.md), [format](structures/action-single-event-oracle-v1.md),
[audyt](experiments/action-single-event-audit.json), [wynik](experiments/action-single-event-result.json).

## Punkt 10 — selektor zdarzenia pierwszego gracza — 2026-10-21

- [x] `geometry.action_single_selection`: izolowane 006D011B z niezerową
  flagą, próg f32*10, signed-low32 wyniku signed64 __ftol, bezpośrednia
  klasa 1..5 albo rzeczywiste losowanie 11 i oryginalne tablice skoków.
- [x] 49152 przypadki / 65608 RNG / 0 różnic, PC24/53/64; 16798 wyborów,
  342 bezpośrednie klasy, wszystkie 256 bajtów klasy/severity. Baseline
  bez obserwatorów porównany z pełnym śladem; ESP/rejestry/CW/TOP sprawdzone.
- [x] Powtórzenia identyczne, 36 mutacji wykrytych, 2048 tripletów z progiem
  zależnym od PC. Regresja wcześniejszej gałęzi niskiego pola: 24576 przypadków
  / 163518 RNG / 0 różnic. Zachowany jeden korpus, duplikaty usunięte.
- [ ] Granica przed wywołaniem helpera zdarzeń. Kolejne zadanie: połączyć
  ciągłe ryzyko, selektor i rzeczywistą dodatnią rejestrację. Nadal otwarte
  flag-zero/two-player, zimne rekordy, duże helpery, epilog i live.

[Kontrakt](functions/action-single-selection.md), [format](structures/action-single-selection-oracle-v1.md),
[wynik](experiments/action-single-selection-result.json).

## Punkt 10 — wczesne zdarzenie i pełny powrót gałęzi — 2026-10-21

- [x] `geometry.action_low_event`: ciągłe 006CFE10 przez oba ryzyka
  i rzeczywiste 006D0980(-1,0,source,null), a następnie oryginalny RET20
  006D0104. Pierwsza ścieżka powrotu z obecnym graczem objęta portem/oracle;
  pozostałe wejścia kończą się przed normalnym wyborem w 006D0107.
- [x] 24576 przypadków / 163518 uporządkowanych RNG / 0 różnic,
  PC24/53/64. 15360 pełnych powrotów, 6873 dopuszczenia zdarzenia,
  8487 odrzuceń przez helper i 9216 normalnych zatrzymań. Ścisły próg
  4000 i oba sąsiednie f32 sprawdzone po 768 przypadków.
- [x] Pełne bajty obu graczy i aliasy, counter/flag, row/scratch, przejście
  stanu RNG bez resetowania oraz oryginalne argumenty/RET16 helpera.
  1752 dopuszczone aliasy source=second, lecz other=null; 13746 losowań
  bound=0, 27 zerowych drugich bramek, 6144 zachowane ignorowane NaN D5.
  Baseline/observer i powtórzenia identyczne; ESP/rejestry/CW/TOP/SEH
  oraz 42 mutacje sprawdzone. Duplikaty korpusu usunięte.
- [ ] To pełny powrót tylko gałęzi niskiego pola, nie cała funkcja ani akcja.
  Pozostają normalny wybór/dodatnie rejestracje, zimne ścieżki record refresh,
  duże helpery, source+198, rzeczywisty epilog i live. Punkt 10 otwarty.

[Kontrakt](functions/action-low-event.md), [format](structures/action-low-event-oracle-v1.md),
[audyt](experiments/action-low-event-audit.json), [wynik](experiments/action-low-event-result.json).

## Punkt 10 — drugi gracz, aliasy i wspólne odświeżanie — 2026-10-21

- [x] `geometry.action_pair_risk`: ciągłe 006CFE10..006D00DB, oba
  rzeczywiste lookup/refresh/class/hint i wspólny strumień RNG. Drugi
  mianownik/operand bierze dane drugiego gracza, lecz wybór gałęzi
  używa info+2D pierwszego. 1024 przypadki odróżniają tę zależność
  od błędnego użycia własnej cechy; 1884 tripletów drugiego f32 zależy od PC.
- [x] 24576 przypadków / 131979 RNG / 0 różnic, PC24/53/64, po 6144
  przypadki: brak drugiego, osobne rekordy, ten sam gracz, wspólne metadata.
  9216/2349 odświeżeń, 9216/6846 aktywnych urazów; 4608 sprawdzonych
  trafień cache drugiego lookup po wspólnym odświeżeniu, 888 podwójnych
  odświeżeń osobnych rekordów ze wspólnym date scratch. 153 ujemne bajty
  severity drugiego po podwojeniu i 309 zerowych losowań urazu.
- [x] Baseline/observer, powtórzenia i cała arena/seam/RNG/scratch zgodne;
  ESP/rejestry/CW/TOP/SEH i 42 mutacje sprawdzone. Regresja pierwszego
  gracza: 24576 przypadków / 125133 RNG / 0 różnic, identyczny korpus.
- [ ] Zatrzymanie przed zdarzeniem niskiego +4D; brak pełnego powrotu,
  wyboru/rejestracji zdarzeń, pozostałych dużych helperów, epilogu i live.
  Cold club/active-injury i szersze nakładanie obiektów nadal poza domeną.
  Punkt 10 pozostaje otwarty.

[Kontrakt](functions/action-pair-risk.md), [format](structures/action-pair-risk-oracle-v1.md),
[audyt](experiments/action-pair-risk-audit.json), [wynik](experiments/action-pair-risk-result.json).

## Punkt 10 — ciągłe odświeżanie i ryzyko pierwszego gracza — 2026-10-21

- [x] `geometry.action_first_risk` od 006CFE10 do 006CFFBE: prefiks
  severity → rzeczywiste 0062ED70/0062C680 → 0062EC00 → dodatkowe RNG
  i signed severity wrap → ryzyko → rzeczywiste 0062ECE0 (1/2 wywołania).
  Brak podstawionych odpowiedzi helperów; token lookup z realnego wskaźnika.
- [x] Niezależna arytmetyka x87 z dzieleniem, binary32 0.1, progiem
  mianownika, oryginalną kolejnością mnożeń i dwoma zapisami f32. 24576
  przypadków / 125133 RNG / 0 różnic, PC24/53/64. 9216 odświeżeń,
  9216 aktywnych urazów, 6144 normalizacje indeksu; 2617 tripletów
  wyniku f32 zależnych od PC. 207 ujemnych bajtów po podwojeniu severity.
- [x] Identyczne powtórzenie i baseline/observer dla całej areny, lokalnych,
  RNG i scratch. ESP/rejestry/CW/TOP/SEH, dozwolone zapisy i 38 mutacji
  sprawdzone. Native wykonuje rzeczywiste date/lookup/class/hint/ftol.
- [ ] Zatrzymanie prefiksu przed drugim graczem nie stanowi pełnego
  powrotu 006CFE10. Pozostają drugi gracz, wczesne zdarzenie, wybór/
  rejestracja zdarzeń, zimne club/active-injury refresh, pozostałe duże
  helpery, epilog i live. Punkt 10 nadal otwarty.

[Kontrakt](functions/action-first-risk.md), [format](structures/action-first-risk-oracle-v1.md),
[audyt](experiments/action-first-risk-audit.json), [wynik](experiments/action-first-risk-result.json).

## Punkt 10 — severity 006CFE10 i klasyfikacja urazu — 2026-10-21

- [x] `geometry.action_severity_prefix`: 50 instrukcji do 006CFEAC,
  obie wartości severity i dokładna kolejność 4/5/6/7/8/10 RNG. Osobny
  ślad o pojemności 10 bez zmiany istniejących API. `action_event_empty`
  obejmuje całą oryginalną funkcję wyłącznie przy obu graczach null,
  przez rzeczywisty RET20; odrzuca niepustą parę.
- [x] 24576 przypadków, w tym 12288 pełnych pustych powrotów i 12288
  zatrzymań prefiksu; 115917 RNG, 510 zerowych granic, 11256 zawinięć
  indeksu, PC24/53/64 i zero różnic. Bazowy/obserwowany RNG i powtórzenia
  zgodne; ESP/rejestry/CW/TOP sprawdzone; 27 mutacji wykrytych.
- [x] `records.injury_class`: pełne 0062EC00, signed dolny bajt ×13,
  oryginalne surowe dane tabeli. 1024 przypadki / 0 różnic, wszystkie
  256 bajtów i cztery warianty starszych bitów argumentu. Ujemne indeksy
  czytają poprzedzające dane PE; nie oznacza to poprawnych semantycznie ID.
- [ ] Obecni gracze wymagają rzeczywistych lookup/refresh, arytmetyki ryzyka,
  wyboru zdarzeń i połączenia z gotowym helperem rejestracji. Zatrzymanie
  prefiksu nie jest pełnym powrotem funkcji dla obecnego gracza. Brak nowego
  live i integracji całej akcji; punkt 10 nadal otwarty.

[Kontrakt](functions/action-severity.md), [format](structures/action-severity-oracle-v1.md),
[audyt](experiments/action-severity-audit.json), [wynik](experiments/action-severity-result.json).

## Walidacja przed commitem — 2026-10-21

Ponowiono ciągły oracle obu gałęzi (52 przypadki), późną bramkę (576),
numeric managera (12288), ujemne zdarzenia (24576), rejestrację (16384)
i dodatnie zdarzenia (12288): zero rozbieżności, identyczne powtórzenia
i wykryte mutacje. Test własny sondy: 6 wejść, 400 RNG, zero rozbieżności;
bez podłączania do gry. Pierwszy odczyt zależności przekroczył dawny limit
120 sekund, więc limit oczekiwania na ACK zwiększono do 600 sekund.
Ponowiony test przeszedł wraz z kontrolą obu wyjść i korekty późnej bramki.
Punkt 10 i cały etap pozostają otwarte w granicach opisanych poniżej.

## Punkt 10 — rejestracja i dodatnie kody zdarzeń — 2026-10-21

- [x] `records.register_event` i właściciel `Event_Registry`: cały 0062BE00 z konstrukcją, iteracją, dopisaniem i rzeczywistą własnością header/node/payload. 16384 przypadki / 13312 nowych alokacji / 157696 zwolnień / 0 różnic. Pierwsze dopasowanie przy duplikatach, kursor za znalezionym węzłem, signed sumy z zawijaniem od dołu, limit od góry, remisy różnych kodów i count wrap sprawdzone. Cleanup ponownie używa zweryfikowanego destruktora listy.
- [x] `geometry.action_event_registered`: pełne oryginalne 006D0980→0062BE00 dla dodatnich kodów, a potem dalsze RNG/zapisy na severity wynikającym z rzeczywistego scalenia. 12288 przypadków / 9216 rejestracji / 9984 alokacje / 109056 zwolnień / 22680 RNG / 0 różnic, PC24/53/64. Regresja ujemnego code zachowuje identyczny korpus 24576 przypadków / 46399 RNG / 0 różnic.
- [x] Native wykonuje oryginalne CRT new/malloc/free w trybie 0 i rzeczywiste HeapAlloc/HeapFree na prywatnych stertach. Pełne stany list, argumenty, manager/arena, kolejność alokacji/zwolnień i RNG, ESP/rejestry/CW/TOP/SEH sprawdzone. Powtórzenia identyczne; 46 mutacji wykrytych. Pozostawiono wyłącznie oryginalne korpusy.
- [ ] Kontrakt wymaga udanych alokacji, spójnego grafu własności i osobnych argumentów code/severity; CRT 2/3, new-handler/błędy i wyjątki poza walidacją. Dodatni port ma jawny węższy zakres numeric/pointer przed mutacją. Pozostały pełne 006CFE10/006C87E0/006CEB90, zimne ścieżki record refresh, epilog/integracja i live; punkt 10 nadal otwarty.

[Kontrakt i ograniczenia](functions/event-registration.md),
[audyt](experiments/event-registration-audit.json), [raport](experiments/event-registration-result.json).

## Punkt 10 — helper zdarzeń, ujemny code — 2026-10-21

- [x] `geometry.action_event`: cały 006D0980→007160E0 dla osiągniętego ujemnego bajtu code, z oryginalnym RET16. 24576 przypadków / 14787 dopuszczeń / 46399 uporządkowanych RNG / 0 różnic, PC24/53/64 i wszystkie signed byte severity. Porównano wszystkie 446 bajtów gracza, drugi word, flagę/licznik meczu, końcowy PRNG, dopuszczenie, wywołania settera i każdy rekord RNG. Pełny oryginał wykonuje własne ftol/RNG/setter; obserwatory nie dostarczają odpowiedzi.
- [x] 4915 aliasów other=source, 4860 osobnych obiektów, 5012 null, 3072 zawinięcia word+31, 776 inkrementacji z odziedziczoną flagą, 7006 zawinięć indeksu PRNG, 633 zerowe granice, 3853 zerowe wyniki drugiej bramki i obie wartości settera. Pokryto 0..4 losowań oraz wczesne wyjścia przed sprawdzeniem argumentów/numeric. Identyczne powtórzenie i 31 mutacji wykrytych, w tym zamiana kolejności RNG.
- [x] Audyt wszystkich 141+3 instrukcji, niezależny dekoder, szerokości stałych, 11 relokacji i zamknięty warunkowy CFG/stos. Native sprawdza pełną arenę między bazowym/obserwowanym przebiegiem, dopuszczalne zapisy, ESP/rejestry oraz CW/TOP. Duplikat korpusu i kopia mutacji usunięte.
- [ ] Dodatnie kody uruchamiają 0062BE00 i pozostają odrzucane w osiągniętej ścieżce portu. Potrzebne oryginalne alokowanie/przeszukiwanie/scalanie listy, potem pełne 006CFE10. Brak nowego live i integracji całej akcji; punkt 10 nadal otwarty.

[Kontrakt i ograniczenia](functions/action-event.md),
[audyt](experiments/action-event-audit.json), [raport](experiments/action-event-result.json).

## Punkt 10 — leniwy lookup i odświeżanie rekordu — 2026-10-21

- [x] `records.recovery_refresh_clubless`, `recovery_lookup_clubless`, `recovery_hint` oraz niezależna arytmetyka `numeric.recovery_clubless_values`. Pełny oryginalny 0062C680 w ograniczonej ścieżce, pełny wywołujący 0062ED70 oraz 0062ECE0, rzeczywiste helpery dat/ftol. 49152 porównania / 24566 odświeżeń / 0 różnic, PC24/53/64, wszystkie signed byte info+34, signed word granice i sąsiedzi progów. Kontrola wszystkich bajtów rekordu i scratch dat, wyniku lookupu/hintu, ESP/rejestrów/CW/TOP/SEH i guardów. Identyczne powtórzenia; 21 mutacji wykrytych.
- [x] Utrzymano oryginalne reguły dat (rok późniejszej daty przy pożyczce, rok różnicy mnożony przez 365), pomijanie pomocniczego dworda przy cache hit, signed narrowing wyniku ftol i ścisłe index>manager_limit. Globalny limit id i limit indeksu managera są osobnymi wejściami. Zwracany wiersz wynika z rzeczywistego stanu po odświeżeniu, bez gotowej odpowiedzi helpera na wejściu.
- [x] Audyt wszystkich bajtów pięciu funkcji, zgodny niezależny objdump, 74 relokacje i dziewięć stałych. Warunkowo zamknięty graf nie zawiera RNG; niespodziewane wywołanie RNG przerywa native oracle. Duplikaty korpusów i kopie mutacji usunięte; oba oryginały zachowane.
- [ ] Nadal brak pełnych zimnych ścieżek z klubem/aktywnym urazem, jednorazowej inicjalizacji/atexit i integracji z 006CFE10. Nowa walidacja nie obejmuje live ani pełnej akcji; punkt 10 pozostaje otwarty.

[Kontrakt i ograniczenia](functions/recovery-refresh.md),
[audyt](experiments/recovery-refresh-audit.json),
[raport](experiments/recovery-refresh-result.json).

## Punkt 10 — lista i zależność numeryczna — 2026-10-21

- [x] `records.destroy_owned_list`, oryginalny 0068D040 wraz z 0068D010/00944C94/009452CA, warunkowa ścieżka CRT mode=0 do rzeczywistego HeapFree. 4096 przypadków / 117860 rzeczywistych zwolnień / 0 różnic, 125 pustych list i 13096 null payloadów. Oryginał zachowuje count/tail/extra; kolejność zwolnień payload→node, stos/rejestry/CW/TOP, nagłówek/guardy i prywatna sterta sprawdzone. Odin rzeczywiście zwalnia wszystkie alokacje. Identyczny powtórzony korpus i 6 mutacji wykrytych.
- [x] `numeric.action_player_factor`, pełny oryginalny 007165B0 z rzeczywistym ftol i RET4: 73728 przypadków / 0 różnic, wszystkie signed byte +FF, trzy relacje wskaźników, PC24/53/64 i 32 f32. 1911 różnych wyników; brak zapisów do gracza/RNG, CW/TOP zachowane, identyczne powtórzenie i 8 mutacji wykrytych.
- [ ] Punkt 10 pozostaje otwarty: duże helpery 006C87E0/006CFE10/006CEB90 i przechodnie zależności, aliasy, pełne zdarzenia/RNG, powrót z akcji, zapis source+198 i integracja destruktora z rzeczywistą własnością lokalnej listy. CRT mode=2/3 niezweryfikowane; tryb działającej gry niezmierzony. Nie wykonano nowego live.

[Kontrakty, zakres i następne zależności](functions/action-lifecycle-and-factor.md),
[lista](experiments/owned-list-result.json), [helper x87](experiments/action-player-factor-result.json).

## Prefiks akcji i zwykła kontynuacja — 2026-10-21

- [x] Punkt 8: `geometry.action_prefix`, oryginalne 0070EC80..0070ED1F i prawdziwy RET4 na odrzuceniu. 12 288 przypadków / 12 288 RNG / 0 różnic; 8190 przejść, 4098 odrzuceń, 5850 wywołań korekty strony, 2646 zerowych granic, 258 zawinięć licznika. Stos, zainicjalizowane bajty ramki, rejestry, gracze i PRNG zgodne; 17 klas mutacji wykrytych. Pełne 65 536 signed word potwierdza górną granicę RNG 36582.
- [x] `geometry.decision_execution_prefix`: 52 ciągłe wejścia od 007110BB, 4741 RNG, 24 rzeczywiste wywołania przez oryginalne 007139CB/007139CD, korekty strony i zawinięcia licznika; 0 różnic. 52 próby scratch i 24 odrzucenia braku record+5D; 17 klas mutacji. EBX i maska po prefiksie wynikają z niezależnego poprzedniego portu, bez gotowego checkpointu jako wejścia.
- [x] Punkt 9: `geometry.decision_normal_continuation`, 00711A87..00711B1A: 24 576 wejść / 1296 obliczeń x87 / 0 różnic, pełna ramka i surowy wynik f80; 8 klas mutacji. Pokryto signed dzielenie, dodawanie z zawijaniem, role, obie strony, 6048 porównań NaN i 4032 nieskończoności. Brak RNG i zapisów do areny.
- [x] `geometry.decision_branch_step` łączy oba wyjścia: 52 wejścia / 4741 uporządkowanych RNG / 0 różnic. 28 normalnych kontynuacji (20 obliczeń) oraz 24 prefiksy akcji; maska BL-only ×2 i pełna ×26 na normalnej ścieżce. Powtórzenie i bazowy/obserwowany oryginał zgodne, 52 próby scratch i 13 klas mutacji wykrytych.
- [ ] Dalej punkt 10: reszta 0070EC80, duże helpery, rzeczywiste zakończenie akcji i epilog/lista; dalsza normalna kontynuacja od 00711B1A. Nowy zakres nie ma jeszcze live; wcześniejsze luki live pozostają otwarte.

[Kontrakt i raporty](functions/decision-execution.md#implemented-prefix-and-both-edge-composition--2026-10-21),
[formaty](structures/decision-branch-oracle-v1.md).
Porównywarki ciągłych dużych struktur kompilują się z -o:none; profil wykazał bardzo kosztowny LLVM EarlyCSE przy optymalizacji, której wydajność pozostaje niesprawdzona. Korpusy powtórne i robocze kopie mutacji są usuwane po udanym sprawdzeniu; oryginały zachowane.
To walidacja granic 00711B1A/0070ED1F, bez reszty akcji, source+198=0x10, zwalniania listy, nowego live i pełnego meczu.

## Granica wykonania i pierwszy helper akcji — 2026-10-21

- [x] Punkt 6 (planowanie): ustalono `007139CB → 0070EC80`, unconditional word source+198=0x10 po powrocie, RET4 oraz epilog i zwalnianie lokalnej listy. Zwykła kontynuacja zaczyna od porównania z 3,0 i korekty frame+44. Wybrana następna granica wykonawcza: **0070EC80..0070ED1F z wyjściem odrzucenia źródła**; dalsza część akcji pozostaje oddzielnym zadaniem.
- [x] Audyt oryginalnego EXE: 1788 osiągalnych instrukcji akcji, wszystkie 5 tablic skoków, 72 wywołania / 21 celów, 27 miejsc RNG i 3 wyjścia RET4. Ghidra pomijała 117 instrukcji ramion switch; uzupełniono je niezależnym dekoderem i sprawdzono cały graf. Zapisano też pełne 3824 instrukcje dispatchera i dwupoziomowy spis zależności. Spis nie jest pełnym grafem przechodnim akcji.
- [x] Punkt 7: samodzielny port `geometry.action_side_adjust`, cały `006BB950 → 00716450` dla rzeczywistego mnożnika 2,25. 12 288 konfiguracji / 491 520 porównań bitowych / 158 256 wywołań helpera, 0 różnic. Obie strony i trzy PC, signed record+5D, limity, 150 wyników ujemnego zera; powtórzenie i bazowy/obserwowany oryginał zgodne, 6 klas mutacji wykrytych. Kontrola areny dopuszcza wyłącznie +1A2; CW/TOP zachowane.
- [x] Punkty 8 i 9 zakończone w zakresie opisanym powyżej; pozostał pełny graf akcji/epilog (10) i live.

[Kontrakt i następne granice](functions/decision-execution.md),
[audyt](experiments/decision-execution-audit.json),
[oracle helpera](experiments/action-side-adjust-result.json).
Nie uruchamiano pełnego `0070EC80` ani nowego live; to zamknięta mała zależność i plan dalszej integracji.

## Tracer v4 i aktywne live do 00711A87 — 2026-10-21

- [x] Self-test rzeczywistego tracera: 6 wejść / 400 RNG, oba wyjścia (2 wcześniejsze), 2 korekty +4000, 27 klas mutacji wykrytych; replay powtórzony po zmianach numerycznych.
- [x] Anorthosis Famagusta–Zimbru, końcówka meczu, izolowana kopia: 32 wejścia / 977 RNG / 0 różnic, identyczne dwa replaye. Nowe miejsca RNG: 00711921 ×25, 007119B5 ×9, 007119BE ×9; bramka fixture ×4 i kontekst ×4. Wszystkie 87 miejsc kodu przywrócone i odczytane po odłączeniu.
- [x] Rzeczywiste wejścia ujawniły niższe atrybuty: manager F1=0x3E00D1B6 wymagał rozszerzenia dokładnej siatki do 2^-80 i domeny do 2^-16..5000. Oryginalny oracle: 12 288 przypadków / 24 576 porównań / 0 różnic. Pozycja +99=0,9258 mieści się na dotychczasowej siatce 2^-48; rozszerzono dolną granicę do 0,5. Regresja zapisanego pełnego callera: 3492 wejścia / 58 347 RNG / 86 943 zdarzenia numeryczne, 0 różnic.
- [ ] Live wcześniejszego wyjścia i korekty +4000: w tej próbce oba liczniki 0. Aktywne korekty dystansu również pozostają otwarte. Punkt 6: kontrakt wykonania akcji.

[Raport live](functions/decision-late-live-20261021.md), [format tracera](structures/decision-late-live-trace-v4.md).
To walidacja zmierzonego odcinka, nie całego meczu.

## Ciągła integracja do 00711A87 — 2026-10-21

- [x] Samodzielny `geometry.decision_late_step` od `007110BB`, jeden PRNG, surowe zależności helperów i dwa wyjścia; brak przechwyconych wyników pośrednich jako wejść.
- [x] Oryginalny ciągły oracle: 576 przypadków / 18 118 RNG / 78 strzałów / 24 dopisane rekordy, zero różnic. 525 zwykłych wyjść i 51 wcześniejszych ESP−4; 132 wywołania bramki, 72 kontekstu, 18 korekt +4000. Obie strony oraz aktywne kontrole kalendarza.
- [x] Audyt żywotności i 576 prób zmiany scratch oraz rzeczywistej delty ESP; bazowy i obserwowany oryginał zgodne, powtórzenie korpusu identyczne. Maska EBX rozróżnia znane BL od pełnego wyniku po zegarze.
- [x] Format DCP2 i porównywarka: 35 klas mutacji wykrytych, brak kalendarza/rekordu źródłowego/końcówki śladu odrzucany. Regresje zapisanych 432 przypadków do `007118EA` i 432 do `00711761` bez różnic.
- [x] Punkt 5: tracer i aktywne live zakończone w zakresie opisanym powyżej. Wykonanie `0070EC80` i stare aktywne live korekt dystansu nadal otwarte.

[Kontrakt i raporty](functions/decision-late-step.md),
[format oracle](structures/decision-late-step-oracle-v2.md).
To dowód ciągłej granicy na skonstruowanych wejściach, bez nowego live lub pełnego meczu.

## Zależność kolejnego bloku — 2026-10-21

- [x] Domknąć wariant `00600A50(club,0,fixture_byte,0,0)` i bramkę `006D42A0`: 32 768 konfiguracji / 65 536 wyników, zero różnic; bazowy/obserwowany oryginał i powtórzenie zgodne, 14 klas mutacji wykrytych.
- [x] Zweryfikować bajty ośmiu funkcji: 643 instrukcje. Rzeczywiste liczniki potwierdzają oba helpery dostępności, przejścia rodziców i nowy `005FE040`.
- [x] Oracle/port `007118EA..00711A87`: 24 576 przypadków / 25 017 RNG, zero różnic. 51 wcześniejszych wyjść ESP−4, 18 korekt +4000, 2799 wywołań bramki i 912 kontekstu. Bazowy/obserwowany oryginał i powtórzenie zgodne, 17 klas mutacji wykrytych. [Kontrakt i raport](functions/decision-late-gate.md#port-i-oracle--2026-10-21).
- [x] Regresja zapisanych korpusów: external lookup 12 288 przypadków / 36 864 wyniki oraz korekty dystansu 12 288 przypadków / 6120 RNG; zero różnic.
- [x] Ciągła integracja od `007110BB`, audyt żywotności rejestrów i oba wyjścia — zakończone w serii powyżej. Nowy blok nie ma jeszcze live.

[Kontrakt, dane i ograniczenia](functions/decision-eligibility.md).
Bieżąca obserwacja UI: Lazio–Vardar zakończone 1:0 (Full Time, 92).
Nie zebrano nowego live; aktywne korekty dystansu wymagają kolejnego scenariusza.

## Zaplanowana najbliższa seria — 2026-10-21

Plan wykonawczy i warunki odbioru: [STAGE-5-TODO](STAGE-5-TODO.md#najbliższa-seria-wykonawcza--2026-10-21).

1. [ ] Aktywne live korekt dystansu: trzy nowe miejsca RNG, power/double i korekta nakładania (otwarty punkt 20).
2. [x] Analiza, oryginalny oracle i port `00600A50 → 006D42A0` na surowych wejściach.
3. [x] Oracle i port `007118EA..00711A87`, w tym wcześniejsze wyjście do `007139CB` ze stanem ESP−4, bez zaliczania wykonania akcji.
4. [x] Ciągła integracja od `007110BB`, oba wyjścia, wspólny RNG, pełny stan i regresja.
5. [x] Kontrolowany tracer, następnie aktywne live nowego bloku z replayem i potwierdzonym cleanup.
6. [x] Kontrakt krawędzi i wybór prefiksu akcji; szczegółowe dalsze punkty 7–10 w STAGE-5-TODO.

Bieżące wyniki i ich ograniczenia są opisane powyżej. Ghidra potwierdziła
właściwy `cm0102.exe` i hash zgodny z kontraktami. Bieżący stan meczu
należy odczytać przed pomiarem; wcześniejsze raporty opisują poprzednie próby.

## Zlecona kolejność: scenariusz RNG → analiza → live — 2026-10-21

- [x] Rzeczywista gałąź byte 5: 38 wywołań z dwóch meczów / 1294 RNG / 38 RNG `00711714`, dwie dekrementacje `+100` (3→2 i 2→1). Zero różnic, cleanup 81/81 każdej serii. [Dowód](functions/decision-margin-active-20261021.md).
- [x] Analiza `007118EA..00711A87`: 121 instrukcji / 413 bajtów, dwa wyjścia i ich stos, nowa zależność `006D42A0 → 00600A50`; kontrakt kolejnego portu zapisany. [Dowody](functions/decision-late-gate.md).
- [ ] Tracer/replay rozszerzony do `007118EA`: kontrolowane 6 wywołań / 102 RNG / 13 nowych RNG / 3 wywołania power / 5 korekt nakładania, zero różnic i identyczne powtórzenie. Live ÍBV–Newcastle: 32 wywołania / 853 RNG / cztery strzały / 12 dopisań, zero różnic, cleanup 81/81. Pozostaje aktywne pokrycie nowych trzech RNG/power/nakładania: w próbce nie wystąpiły. [Dowód i ograniczenia](functions/decision-distance-live-20261021.md).

## Port następnego bloku i celowane live — 2026-10-21

- [x] Numeryka power→double: wszystkie n=0..32 × PC24/53/64 × oba flagi CRT, 198 zgodnych przypadków.
- [x] Port `00711761..007118EA`: 12 288 przypadków / 6120 RNG, zero różnic; 4 mutacje power i 13 całego bloku wykryte. Zachowane signed i16 oraz dolne 32 bity wyniku i64 __ftol.
- [x] Ciągły oracle do `007118EA`: 432 przypadki / 4656 RNG / 78 strzałów / 24 dopisania listy, zero różnic; 33 mutacje wykryte. Regresja do `00711761`: 432 / 4155 RNG, nadal zgodna. [Kontrakt i raporty](functions/decision-distance-adjust.md).
- [x] Aktywna gałąź `00711714` live zamknięta w kolejnych próbach ÍBV–Newcastle i Lazio–Vardar opisanych wyżej. Wcześniejsze próby Anderlecht–FC Haka miały zero trafień i nie były pokryciem gałęzi.

## Kolejne punkty 15 → 16 — 2026-10-21

- [x] Kontrakt `00711761..007118EA`: 98 instrukcji / 393 bajty, cele skoków i stałe zgodne z oryginałem. [Zakres i numeryka](functions/decision-distance-adjust.md).
- [x] Rozszerzyć kontrolowany tracer do `00711761`: sześć przebiegów / 60 RNG / trzy losowania nowego miejsca / dwie zmiany `+100`, zero różnic.
- [x] Pomiar 32 rzeczywistych przebiegów: Anderlecht–FC Haka, 1.08.2001, 673 RNG / dwa strzały / 11 dopisań listy / jedna zmiana `+39`, zero różnic; 78 instrukcji przywróconych. Jedna nowa korekta non-5, bez nowego RNG i zmian `+100`. [Dokładne pokrycie](functions/decision-margin-live-20261021.md).
- [x] Regresja starszej granicy: sześć live / 119 RNG, nadal zero różnic. Gra wstrzymana w 16. minucie przy 0:0.
- [x] Numeryka i port do `007118EA` (TODO 17) wykonane w kolejnej serii powyżej; aktywny nowy RNG/dekrementacja w meczu pozostają osobną luką (TODO 18).

## Zlecona kolejność 1 → 2 → 3 — 2026-10-21

- [x] Portować blok `007116A7..00711761` jako samodzielną kontynuację oraz wariant złożony z poprzednim dispatcherem.
- [x] Sprawdzić signed oceny, role, granice RNG i zawijanie `+100`: 27 648 przypadków / 10 368 RNG, zero różnic, 1559 przejść 0→255; 11 mutacji wykrytych.
- [x] Rozszerzyć ciągły oracle do `00711761`: 432 przypadki / 4155 RNG / 93 strzały, zero różnic, powtórzenie identyczne; 25 mutacji wykrytych. [Kontrakt i raporty](functions/decision-score-margin.md).
- [x] Rozpoznać zakres od `00711761` i rozszerzyć live — wykonane powyżej, w opisanych granicach pokrycia.

## Wyciszenie i dalsza kolejność 1 → 2 — 2026-10-20

- [x] Wyciszyć mecz przez Medium, następnie ustawić globalne Sound: Off i zatwierdzić. Ponowne otwarcie ustawień potwierdza Off.
- [x] Kontrolowany tracer pełnego dispatchera: sześć wywołań, trzy strzały, 57 RNG, dwukrotny replay zgodny.
- [x] Pomiar rzeczywistego dispatchera `007110BB..007116A7`: 38 przebiegów / 865 RNG / dwa strzały / dwie zmiany `+39`, zero różnic i identyczny replay. Cache porównane, bez zmian w próbce; 77 instrukcji przywróconych. [Raport](functions/decision-full-live-20261020.md).
- [x] Poprawić inline lookup kąta dla tej samej komórki, strażnik lewej trasy oraz domenę F1 od 0.5. Regresja 3492 wywołań wyboru, trzech integracji po 432 przypadki i 12288 przypadków numeryki zgodna. Mecz Arsenal–Barnsley zakończył się 2:1; to nie dowód zgodności pełnego meczu.
- [x] Wyznaczyć dalszą granicę: `007116A7..00711761`, 55 instrukcji / 186 bajtów, audyt wszystkich bajtów i skoków. [Kontrakt następnego portu](functions/decision-score-margin.md).

## Bieżące zlecenie 1 → 2 → 3 — zakończone w sprawdzonych zakresach

1. [x] Pełne wywołania wyboru z meczu: 6 / 107 RNG / 10 propozycji / 4 zwycięzców, 0 różnic.
2. [x] Ciągły dispatcher z bramką taktyki do `00711442`: 432 przypadki, 0 różnic.
3. [x] Blok ocen do `007116A7` i pełny helper strzału: 10 608 przypadków helpera i 432 integracji, 0 różnic.

Pełny odcinek dispatchera do `007116A7` ma dowód syntetyczny oraz 38 zgodnych rzeczywistych przebiegów live.

## Poprzednia zlecona kolejność 1 → 2 → 3 → 4

- [x] 1. Dokończyć pozostałe korekty punktacji `006C79D5..006C86E9`, w tym relacje i końcowe akcje, w jawnej domenie fixture’ów.
- [x] 2. Złożyć samodzielny `geometry.choice_caller`: strażniki, oceny, rzeczywisty RNG, propozycje i wybór. 3 492 pełne wywołania, 0 różnic; bez wyników helperów lub przechwyconych ocen jako wejść.
- [x] 3. Porównać pełny wybór, wyniki, zapisy i RNG: 3 492 wywołania, 58 347 zdarzeń RNG, 8 583 propozycje, 0 różnic; 162 rodzaje mutacji / 270 prób wykrytych. [Kontrakt i ograniczenia](functions/choice-caller-port.md).
- [x] 4. Włączyć wybór do dispatchera `007110BB..00711370`: 432 przypadki, 0 różnic, 13 mutacji wykrytych, oba miejsca wywołania. [Zakres integracji](functions/decision-choice-followup.md).
- [x] Osobna bramka live pełnego wyboru: sześć rzeczywistych wywołań, 107 RNG, dziesięć propozycji, czterech zwycięzców, 0 różnic. [Dowód](functions/choice-live-20261020.md).

## Uruchomiony mecz i pierwsze porównanie live — 2026-10-20

- [x] Samodzielnie otworzyć i uruchomić sparing po potwierdzeniu płyty: Arsenal–Barnsley, Highbury, pauza 3. minuta / 0:0.
- [x] Zebrać i porównać 32 rzeczywiste kroki `007110BB..007111F9`: 0 różnic, 7 losowań, 18 kopii listy, powtarzalny Odin; tracer odłączony, siedem instrukcji przywróconych.
- [x] Poprawić zbyt szeroką interpretację nieużywanych slotów powiązań i zachować ich surowe bajty. Regresja presji, numeryki, 432 przypadków integracji i self-test tracera zgodne. [Szczegóły](functions/decision-live-20261020.md).
- [x] Rozszerzyć live na pełny wybór `006C6A30`; dwukrotny replay identyczny, 13 rodzajów mutacji wykrytych, 20 instrukcji przywróconych. Pauza w 5. minucie / 0:0. Nie jest to pełny live dispatchera.

## Następna gałąź dispatchera — 2026-10-20

- [x] Rozpoznać `00711370..00711442` i przenieść bramkę taktyki z oryginalnym RNG: 27 648 przypadków / 18 432 losowania, 0 różnic, identyczne powtórzenie, 10 mutacji wykrytych. [Kontrakt i ograniczenia](functions/decision-tactic-gate.md).
- [x] Wyznaczyć następny blok `00711442..007116A7`: 161 instrukcji / 613 bajtów zgodnych z EXE; zależność strzału `00700BD0` wymaga osobnego domknięcia.
- [x] Połączyć bramkę z ciągłym oracle do `00711442`: 432 przypadki / 3981 RNG, 0 różnic, 14 mutacji wykrytych. [Kontrakt](functions/decision-choice-tactic.md).
- [x] Przenieść ocenę do `007116A7` z pełnym helperem strzału: 10 608 przypadków helpera / 72 309 RNG oraz 432 przypadki integracji / 3699 RNG / 93 strzały, 0 różnic. 20 mutacji integracji wykrytych. [Kontrakt](functions/decision-action-score.md).
- [x] Sprawdzić wybór bramkarza i zapisy obu cache/slotów: 1024 przypadki, 0 różnic. [Pełny helper](functions/shot-score-port.md).
- [x] Port `007116A7..00711761` i ciągły oracle — zakończone 2026-10-21 (TODO 14).

## Dalsza analiza za `007111F9` — równolegle do otwartego live

- [x] Wyeksportować komplet `006CC070`, `006CD3D0` i `006C6A30`; ustalić argumenty wywołań dispatchera oraz granicę dalszej zależności.
- [x] Domknąć i portować `006CC070` wraz z rzeczywiście używanym trybem 2 `006CD3D0`: 839 808 przypadków, 0 różnic, identyczne powtórzenie, pięć mutacji wykrytych.
- [x] Rozdzielić gotowe i brakujące zależności bez duplikowania istniejących portów relacji.
- [x] Domknąć pięć predykatów pozycyjnych: 459 008 porównań z oryginałem, 0 różnic, identyczne powtórzenie, pięć mutacji wykrytych.
- [x] Domknąć `007163C0 -> 005B5270`, zachowując cały zwrot EDX:EAX: 16 384 przypadki / 32 768 porównań dword, 0 różnic, cztery mutacje wykryte.
- [x] Domknąć `006CBC00 -> 006CD330 mode 2`: osobne reguły końców odcinka, 839 808 przypadków, 0 różnic.
- [x] Domknąć pełną `006F9F90` w jawnej domenie pitch/float i wejściowej tabeli kąta, wraz z `006CB9B0`, progiem x87 i rzeczywistym RNG: 98 304 przypadki, 0 różnic, 283 wejścia zależne od precyzji.
- [x] Domknąć `006FA1E0`, `006F4650` i pełną `006CB780` w jawnej domenie boiska/taktyki: 98 304 konfiguracje, 294 912 wyników funkcji oraz 196 608 porównań progu/tagu, 0 różnic; zachowane wszystkie wyniki AL=0/1/2.
- [x] Domknąć `006CBAD0` i `006BD5B0`: 55 296 konfiguracji / 110 592 porównania, 0 różnic; dziesięć mutacji wykrytych.
- [x] Domknąć `006E1CD0`: 20 480 przypadków, 0 różnic; pierwsza zgodna tożsamość wskaźnika, także null, bez filtrowania aktywności.
- [x] Domknąć cały wariant flag 0 `006BCE80` używany przez wybór kandydata: 12 288 przypadków, 8 256 rzeczywistych losowań, 80 538 ocen x87, 0 różnic; zachowane remisy i f32 poprzedniego best.
- [x] Domknąć `00713E90 -> 006CB6C0 / __ftol`: 196 608 przypadków (wszystkie słowa akcji × PC24/53/64), 0 różnic; 17 552 wejścia z progiem zależnym od precyzji, siedem mutacji wykrytych. [Kontrakt](functions/action-direction.md), [raport](experiments/action-direction-result.json).
- [x] Domknąć osiągalny fragment `006C76A1..006C76BD` (`00945FF0`, ×100, `__ftol`): 180 konfiguracji, 0 różnic; wyniki 2700/800/100, zachowany stos i CW x87, sześć mutacji wykrytych. [Kontrakt](functions/choice-power.md), [raport](experiments/choice-power-result.json).
- [x] Domknąć `00897DC0` z rzeczywistym wyznaczeniem indeksu, przejściami do rekordów nadrzędnych i dostępnością w jawnej domenie poprawnych rekordów: 12 288 konfiguracji / 36 864 porównania, 0 różnic. [Kontrakt](functions/external-lookup.md), [raport](experiments/external-lookup-result.json).
- [x] Zrobić statyczny audyt całego `006C6A30`: bajty 2 093 instrukcji zgodne z EXE, spójny ESP na 2 413 krawędziach CFG i obu powrotach, 89 CALL / 24 cele, siedem zapisów poza stosem, 24 `__ftol`, 40 stałych x87. [Audyt i kolejna seria](functions/choice-caller-audit.md). To nie jest jeszcze pełny dynamiczny read-set ani port callera.
- [ ] Rozpoznać pełny graf zależności `006C6A30`, wejścia rejestrowe, dodatkowe wyniki, zapisy i arytmetykę x87.
- [x] Uruchomić pierwszy oracle kompletnego wywołania `006C6A30` z porównaniem bazowy/obserwowany: 162 przypadki, 0 różnic, identyczne powtórzenie; 21 wyborów, 1 722 zdarzenia RNG i 2 529 konwersji, pełny replay RNG oraz kontrola `ftol` w Odin. [Akwizycja i luki pokrycia](structures/choice-caller-acquisition.md). Pełna punktacja/wybór w Odin nadal otwarte.
- [x] Rozszerzyć akwizycję do 492 przypadków: wszystkie 9 miejsc RNG i 24 `__ftol`, 31 800 zdarzeń RNG / 42 609 konwersji, 0 różnic bazowy/obserwowany; 3 969 propozycji, 522 remisy. Port końcowej redukcji zwycięzcy zgodny na punktach z oryginału; 11 mutacji wykrytych.
- [x] Dodać wygenerowane rekordy do pełnego callera: 588 przypadków, 0 różnic bazowy/obserwowany; 12 672 rzeczywiste zapytania odtworzone w Odin, w tym 3 654 w nowej serii i faktyczne przejścia do rekordów nadrzędnych / oba helpery dostępności. Format CCH3, 16 mutacji wykrytych.
- [x] Obliczać niezależnie pierwszy blok punktacji do `006C6EF0`: najbliższy przeciwnik, taktyka, korekta pozycji i dwie sekwencje x87. 6 270 punktów kontrolnych w 588 wywołaniach, 0 różnic; dodatkowo 62 784 przypadki / 251 136 porównań, 0 różnic. [Kontrakt i domena](functions/choice-initial.md). Format CCH4, 19 mutacji w pełnym korpusie.
- [x] Obliczać niezależnie korekty gola/taktyki do `006C6FC6`: 6 300 punktów kontrolnych w 660 wywołaniach, 0 różnic; wszystkie wyniki gola 0/1/2 × bit 32 źródła oraz pominięcie na połowie. Format CCH5, 24 mutacje wykryte. [Kontrakt i zakres](functions/choice-goal-adjust.md).
- [x] Ustalić kontrakt bloku managera `006C6FC6..006C711A`: 110 instrukcji / 340 bajtów zgodnych z EXE. Przenieść numeryczną sekwencję `−5 × F1²`: 12 288 przypadków / 24 576 porównań, 0 różnic; 544 wejścia z wynikiem całkowitym zależnym od PC. [Kontrakt i raport](functions/choice-manager-context.md).
- [x] Złożyć korekty kontekstu managera z lookupem i składem: 6 300 zgodnych punktów kontrolnych w 660 wywołaniach, 0 różnic; ścieżki 1/2/3 zapytań, rzeczywiste rekordy i surowe f80. Format CCH6, 30 mutacji wykrytych.
- [x] Rozszerzyć pełny caller o celowane null/duplikaty/nieaktywne pierwsze dopasowanie i różne strony źródła/kandydata: 96 nowych przypadków, wszystkie 16 kombinacji osiągnięte; dokładny indeks lookupu porównany z oryginałem. Całość: 756 wywołań, 6 396 punktów kontrolnych, 0 różnic, 34 mutacje wykryte; CCH7. [Macierz i zakres](functions/choice-manager-context.md#targeted-full-caller-identity-coverage-cch7).
- [x] Przenieść korekty pozycji/atrybutów i taktyki `006C711A..006C723B`: 81 instrukcji / 289 bajtów zgodnych z EXE; obie sekwencje x87 i końcowe lokalne oceny samodzielnie odtworzone. 6 540 punktów kontrolnych w 900 wywołaniach, 0 różnic, 41 mutacji wykrytych. [Kontrakt](functions/choice-position-adjust.md).
- [x] Przenieść bramkę atrybutów/RNG `006C723B..006C72C4`: 37 instrukcji / 142 bajty zgodne z EXE; samodzielny iloczyn, próg PC→double, bound, wynik RNG i decyzja wywołania sąsiada. 6 684 punktów kontrolnych w 1 044 wywołaniach, 0 różnic, 48 mutacji wykrytych; CCH9. [Kontrakt i zakres](functions/choice-attribute-gate.md).
- [x] Złożyć port `006BCE80` z callerem i dalszym blokiem do `006C740D`: niezależne wyniki, współrzędne, wspólny RNG, dystans i jakość. 1 140 wywołań / 6 780 punktów kontrolnych, 0 różnic, 56 mutacji wykrytych. Format CCHA. [Kontrakt i celowane pokrycie](functions/choice-neighbor-step.md).
- [x] Przenieść `006C740D..006C75DD`: wskaźnik bajtowy, kolejność dwóch RNG, korekta jakości i geometria wybranego celu. 1 332 wywołania / 6 972 punkty kontrolne, 0 różnic, 64 mutacje wykryte; wszystkie cztery ścieżki losowań. Format CCHB. [Kontrakt](functions/choice-lane-adjust.md).
- [x] Przenieść ważony licznik i jakość `006C75DD..006C76C6`: exact word 1, 0/+3, <=1.5/+1, korekta liniowa i bonus potęgowy. 1 476 wywołań / 7 116 punktów kontrolnych, 0 różnic; 70 mutacji wykrytych, licznik do 60, wszystkie bonusy 2700/800/100. Format CCHC. [Kontrakt](functions/choice-density-adjust.md).
- [x] Złożyć kierunek akcji źródła i warunkową karę RNG `006C76C6..006C771E`: 1 572 wywołania / 7 212 punktów kontrolnych, 0 różnic, 81 mutacji wykrytych. Porównane rzeczywiste argumenty, bajt wyniku, short oraz pełny strumień RNG. Format CCHD. [Kontrakt](functions/choice-action-adjust.md).
- [x] Przenieść oceny selectorów 52/55 `006C771E..006C77FF`: 1 716 wywołań / 7 356 punktów kontrolnych, 0 różnic, 88 mutacji wykrytych. Porównane surowe f80 i wynik ftol; 10 nowych fixture’ów zachowuje całkowite różnice PC24/53/64. Format CCHE. [Kontrakt](functions/choice-selector-adjust.md).
- [x] Przenieść korekty presji/kontekstu `006C77FF..006C78E9`: 2 004 wywołania / 7 644 punkty kontrolne, 0 różnic; trzy współczynniki, 48 nowych wzorców, wszystkie 97 mutacji wykryte. Format CCHF. [Kontrakt](functions/choice-pressure-adjust.md).
- [x] Przenieść gałąź taktyki exact word 1 `006C78E9..006C79D5`: predykaty źródła, rzeczywisty RNG 100 000, wczesne odrzucenie, korekta x87 i trzy zmiany kontekstu. 2 292 wywołania / 7 932 punkty kontrolne, 0 różnic; 12 celowanych przejść po draw=0, wszystkie 111 mutacji wykryte. Format CCHG. [Kontrakt](functions/choice-tactic-one.md).
- [x] Przenieść `006C79D5..006C7AAA`: taktyka źródła i pola karne źródła/celu; 2 676 wywołań / 8 316 punktów kontrolnych, 0 różnic, 121 mutacji wykrytych. [Kontrakt](functions/choice-source-box.md).
- [x] Przenieść `006C7AAA..006C7C54`: dwie oceny i premie flag, 2 964 wywołania / 8 604 punkty kontrolne, 0 różnic; 16 celowanych mutacji wykrytych. [Kontrakt](functions/choice-cross-adjust.md).
- [x] Przenieść korekty pozycji/dystansu `006C7C54..006C7FA1`: 2 964 wywołania / 8 136 końcowych punktów, 0 różnic, 11 celowanych mutacji. [Kontrakt](functions/choice-route-adjust.md).
- [x] Przenieść bliskość, wolną drogę i aktywność `006C7FA1..006C8257`: ten sam pełny korpus, 0 różnic, 10 celowanych mutacji. [Kontrakt](functions/choice-near-adjust.md).
- [x] Domknąć końcowe losowania, relacje, akcje i samodzielny caller. [Pełny port i raport](functions/choice-caller-port.md).
- [x] Zdefiniować jawną domenę wejść i obliczać punkty/propozycje samodzielnie w Odin. Korpus nie dowodzi wszystkich kombinacji grafu ani live.
- [x] Rozszerzyć niezależny port i natywny oracle dispatchera do granicy przed `00711370`, bez atrap osiąganych helperów.

`006C6A30` ma 2 093 instrukcje, 24 różne cele CALL i dziewięć statycznych
miejsc RNG. Już wstępne wyjście zużywa dwa losowania i zapisuje wynik — nie
jest pustą ścieżką. Pełny port pozostaje otwarty.
[Analiza i kontrakty](functions/corridor-choice.md),
[raport helpera korytarza](experiments/corridor-result.json).

[Stan zależności i kolejność oracle](functions/choice-dependencies.md).
Łańcuch `006F9F90 -> 006CBC00 -> 006CD330` ma już pełny oracle i port
w opisanej domenie, bez ograniczania do wariantu bez RNG: 22 710 faktycznych
losowań, powtórzenie identyczne, dziesięć wykrytych mutacji. Wybrane słowo
tabeli kąta jest jawnym wejściem; inicjalizacja tabeli pozostaje poza portem.
[Kontrakt i wyniki](functions/angle-gate.md). Łańcuch
`006CB780 -> 006FA1E0 / 006F4650` również jest domknięty:
[opis i wynik](functions/goal-predicate.md), [raport](experiments/goal-predicate-result.json).
Próg jest porównany z rzeczywistym f32 oryginału; kody 0/1/2 nie są spłaszczone
do bool. Wspólne porównanie kąta wydzielono bez zmiany wyników pełnego oracle.
`006CBAD0` i `006BD5B0` są już porównane z oryginałem:
[opis](functions/forward-guards.md), [raport](experiments/forward-guards-result.json).
Doszedł [lookup 006E1CD0](functions/record-lookup.md) z zachowaniem null
i pierwszego trafienia. Na poziomie bezpośrednich wywołań pozostają większe
grupy `00713E90`, `00897DC0` i runtime numeryczny `00945FF0`,
wraz z ich zależnościami i integracją pełnego wyboru. Nie jest to szacunek
trzech małych zadań ani zamknięty graf.


`006BCE80` jest już domknięta dla rzeczywistych flag 0 tego callera:
[opis i domena](functions/neighbor-choice.md), [raport](experiments/neighbor-choice-result.json).
1 801 remisów i 81 wejść ze zmianą wybranej komórki między PC są porównane
z oryginałem, razem z pełnymi ocenami f80 i losowaniami. Powtórzenie identyczne,
14 mutacji wykrytych. Nie rozszerza to pokrycia na inne flagi ani na live.

## Aktualne TODO sesji — kontynuacja za `007110BB`

- [x] Domknąć analizę `006CE310` i `006BCBD0`, w tym rzeczywiste argumenty rejestrowe, signedness, aliasy wyjść, listę kandydatów, stałe x87 i dalsze zależności.
- [x] Wybrać kolejną jawną granicę dispatchera dochodzącą do zapisu `player+29`; rozdzielić wariant trybu 4 i pozostałe ścieżki, ustalić komplet wejść/wyjść bez skracania trudnych gałęzi.
- [x] Przygotować powtarzalne oryginalne oracle zależności i wybranej granicy, z faktycznymi wywołaniami RNG oraz zmianami pamięci; bez atrap brakujących funkcji.
- [x] Rozszerzyć wersjonowany ślad o nowe pola/listy, argumenty i wyniki RNG oraz zapisy; zachować v1/v2 i wykrywanie pierwszej różnicy/brakujących danych.
- [x] Portować domknięte zależności i krok w Odin, porównać z oryginałem i utrzymać regresję geometrii oraz decyzji cache.
- [ ] Przechwycić zwykłe wywołania w ponownie przygotowanym izolowanym meczu (poprzedni proces Arsenal–Bolton już nie działa), odtworzyć komplet wejść/wyjść i oddzielić pokrycie live od syntetycznego.

Poprzednia seria została zapisana w commicie `c31ed07`. Nowa analiza wskazuje
zapis słowa `player+29` za obliczeniem zależnym od `006BCBD0`, odległości i
warunkowego RNG. `006CE310` dostarcza pięć bajtów pomocniczych; jej wynik sam
nie jest wykonaniem akcji. [Eksport](functions/decision-continuation-static.json).

Bieżący wynik: `006CE310` ma już pełny oracle i port: 262 144 przypadki,
1 572 864 porównań bajtowych, 0 różnic, identyczne powtórzenie i wykryte
mutacje wszystkich sześciu wyjść. [Opis](functions/score-context.md),
[raport](experiments/score-context-result.json). To gotowa zależność; wynik całej granicy podano poniżej.

`006BCBD0` ma już oracle wykonujący oryginalną listę i kopiowanie rekordów
na prawdziwej prywatnej stercie Win32 (jawny tryb CRT 0, udane alokacje).
Port: 1 536 przypadków, 4 608 porównań skalarnych i 2 055 168 bajtów
rekordów wyjściowych z paddingiem, 0 różnic. Osobno 3 146 112 kombinacji
arytmetyki x87, 0 różnic. Powtórzenia identyczne; siedem mutacji wykrywanych.
45 wejść helpera i 6 320 par numerycznych zależy od PC — port nie używa
naiwnego hostowego float64. [Opis i domena](functions/pressure.md),
[raport](experiments/pressure-result.json). Brak pomiaru live tej funkcji.

Punkty 1–2 zamknięte dla opisanej domeny udanej alokacji: wybrano wejście
`007110BB` i dwa wyjścia przed `007111F9` / `00711339` (tryb 4 wychodzi
wcześniej bez zapisu +29). Nie pomijamy trudnych gałęzi pozostałych trybów.
Punkty 3–5 również zamknięte w opisanej domenie syntetycznej. Oryginalna
pełna granica i port Odin: 3 072 przypadki, 0 różnic, identyczne powtórzenie,
13 wykrytych mutacji; 1 245 rzeczywistych wywołań RNG, w tym 474 rekurencyjne.
Porównano pełne ramki, surowy wynik pressure, słowo +29, cache/BL, listy
z kopiami rekordów oraz argumenty, wyniki i stany wszystkich losowań.
126 wejść zależy od precyzji x87. Tryb 4: 294 wcześniejsze wyjścia bez zapisu.
[Raport kroku](experiments/decision-step-result.json).

Ślad v3: 144 zgodne rekordy, identyczne powtórzenie, wykrywane mutacje
wartości i brakujące dane, sprawdzona pierwsza różnica oraz kody CLI.
Zachowano v1/v2; regresja geometrii, cache, score i pressure bez różnic.
[Kontrakt v3](structures/decision-step-trace-v3.md),
[raport śladu](experiments/decision-step-trace-result.json).
**Pozostał punkt 6: przechwyt i replay tej granicy w działającym meczu.**
Dotychczasowy live dotyczy poprzedniej granicy cache.

Przygotowano tracer nowej granicy z siedmioma punktami i parowaniem
zagnieżdżonego RNG. Kontrolowany proces wykonujący oryginalny kod:
64 pełne pary zgodne z niezależnym oracle i dwoma replayami Odin; 34 losowania,
14 rekurencyjnych, 66 dopisanych kopii rekordów, 7 wcześniejszych wyjść trybu 4.
[Raport testu przechwytu](experiments/decision-tracer-self-result.json),
[instrukcja i ograniczenia](structures/decision-step-acquisition.md).
Poprzednia pauza nie przetrwała zakończenia procesu. Nowa izolowana kopia działa,
ale narzędzie UI nie powiązało okna Wine; nie potwierdzono zwykłej fazy meczu
ani nie uzbrojono przechwytu decyzji. Punkt 6 pozostaje otwarty.
[Kontrakt i zależności](functions/decision-continuation.md).

## Zamknięte TODO poprzedniej serii

- [x] Zbadać `006CE110` i `006CE310` oraz potrzebne wcześniejsze warunki `006CB700`/`006CB780`: eksport instrukcji, rzeczywiste wejścia/wyjścia, odczyty/zapisy, wywołania PRNG i graf dalszych zależności. Zacząć od kontynuacji dispatchera za `00711096`.
- [x] Wybrać najmniejsze rozszerzenie gotowego podkroku dochodzące do konkretnej decyzji i jej skutku. Ustalić jawne granice, warunki wejścia, używane pola i wszystkie wyjścia; oddzielić przygotowanie parametrów zdarzenia od faktycznego zapisu jego skutków. Nie zgadywać znaczenia gałęzi na podstawie nazw.
- [x] Przygotować oryginalny oracle dla wybranej granicy: komplet zależności, przypadki zwykłe/graniczne i powtórzenie od tego samego stanu. Przechwycić rzeczywiste argumenty/wyniki RNG i zmienione pola; nie zastępować brakującej logiki atrapami ani zerami. Domknąć zależności przed portem.
- [x] Dostosować format śladu i porównywarkę do rozszerzonego kroku: porządek rzeczywistych losowań, stan przed/po, decyzja i trwałe zmiany; dodać czas symulacji, jeśli krok go używa. Przy zmianie kontraktu nadać nową wersję i zachować obsługę v1. Sprawdzić pierwszą różnicę oraz mutacje losowań, zapisów i brakujące dane.
- [x] Zaimplementować rozszerzony krok i jego konieczne zależności w Odin, porównać z przygotowanym oryginałem oraz utrzymać regresję gotowych helperów i podkroku przestrzennego. Wyjaśnić pierwszą rozbieżność przed poszerzeniem granicy.
- [x] Przygotować zwykłą fazę kolejnego izolowanego meczu (obecny jest na Full Time), przechwycić pełne używane wejścia i wynik rozszerzonego kroku na granicach rzeczywistych wywołań, odtworzyć w Odin. Raportować wyłącznie zmierzone gałęzie, osobno od korpusu syntetycznego; sprawdzić przywrócenie instrukcji i zaktualizować pozostały zakres etapu 5.

Cel tej serii: przejść od dwóch zapytań przestrzennych do porównanej decyzji
z jej rzeczywistymi skutkami. Punkty zaczepienia i obecna granica:
[podkrok dispatchera](functions/spatial-preparation.md).
Zakres dalszych zależności ustali analiza; lista nie zakłada, że sześć punktów
zamknie cały dispatcher lub etap 5. Pełne warunki odbioru pozostają w
[TODO etapu 5](STAGE-5-TODO.md).

## Decyzja cache — bieżąca seria

Zamknięto analizę, granicę, oracle, ślad v2 i port. [Opis granicy](functions/role-cache-step.md),
[format v2](structures/spatial-step-trace-v2.md). Oryginał: 12 288 przypadków,
identyczne powtórzenie. Odin: 1 044 480 porównań, 0 różnic, 246 obserwacji
zmiany pól zawodników. Ślad: 240 rekordów, 0 różnic, wykryte mutacje sześciu
grup i 13 brakujących pól, zachowana obsługa v1. Regresja przygotowania:
909 792 przypadki / 1 819 584 porównania, 0 różnic.

Granica `00711046..007110BA` wybiera cache i rzeczywiście zmienia wskaźniki
cache/pola składu. Nie obejmuje pełnego zdarzenia ani aktualizacji wyniku.
Brak wywołań RNG i odczytów czasu w tej domkniętej granicy; nierozwiązane
`006F9F90` należy do zewnętrznego warunku `006CB780`, nie do tej granicy.
Punkt 6 zamknięty: [pomiar live](experiments/role-cache-live-01-result.json),
Arsenal–Bolton, 22.08.2001, pierwsza połowa, zegar 62..200. Przechwycono
100 pełnych par wejście/wyjście: 8 500 porównań, 0 różnic, zgodny ślad v2
i powtórzenie Odin. Strony 0/1: 58/42; zwracane indeksy 20/0. We wszystkich
przypadkach oba cache były ważne (0,20) i pozostały bez zmian; nie zmieniły
się sloty. Gałęzie unieważnienia, odbudowy cache i zmiany slotów są pokryte
**korpusem syntetycznym**, nie tym pomiarem live. PRNG i x87 zachowane,
64 KiB meczu bez nieoczekiwanych zapisów, oba miejsca breakpointów odczytane
niezależnie po odłączeniu i przywrócone. Gra pozostaje na pauzie w 19. minucie
przy 0:0; wynik spotkania nie jest częścią walidacji.

Całe TODO tej serii (6/6) zamknięte w jawnej granicy. Etap 5 nadal otwarty.
Następne rozszerzenie wymaga kontynuacji za `007110BB`, domknięcia używanej
logiki `006CE310` i ustalenia kolejnego faktycznego skutku z instrukcji;
nie należy utożsamiać wyniku jej pomocniczych obliczeń z wykonaniem akcji.

## Zamknięta seria: minimum odległości i podkrok dispatchera

- [x] Port `006C3950` do Odin: jawne wejścia 20 kandydatów, słowa taktyczne, cel i include-busy; zachować filtr bitu 0, float32 oraz wyniki szczególne 0/5000. [Analiza](functions/minimum-distance.md).
- [x] Porównać port `006C3950` z 2 519 424 wynikami oryginału; sprawdzić mutację wyniku, granice domeny i pomijane ścieżki odczytu. Nie zaliczać odrzuceń API jako wyników oryginału.
- [x] Live `006C3950`: 40 wywołań / 0 różnic bitów z Odin; jedyny obserwowany caller `00711069`, include-busy=1, obie strony, licznik 790..826. 80 próbek x87 `027F`, PRNG bez zmian, mutacja wykryta, sześć miejsc instrukcji przywrócone. Odczyt rejestrów Wine przez TOP sprawdzony na znanych wynikach i TOP 6/7. [Raport](experiments/minimum-live-01-result.json).
- [x] Wybrano podkrok przygotowania danych przestrzennych `00711046..00711095` w `007109F0`: 24 instrukcje, wyjście przed `00711096`; minimum odległości i ważona liczba pobliskich przeciwników. Domknięto brakującą zależność `006C3A00`. Brak RNG i trwałych zapisów meczu w tym zakresie. To przygotowanie danych, nie pełna akcja. [Opis i graf](functions/spatial-preparation.md).
- [x] Format śladu v1 i pierwsza różnica: 234 oryginalne/Odin rekordy, powtarzalność obu przebiegów; mutacje zapytań/wyników, stanu, RNG, kolejności i dwóch rozbieżności wykryte. Sześć prób brakujących pól odrzuconych. Sekwencja RNG podkroku jest pusta; nie jest to walidacja kroku losującego. [Format](structures/spatial-step-trace-v1.md).
- [x] Port podkroku i `006C3A00`: 909 792 przypadki oryginalnych instrukcji / 1 819 584 porównania / 0 różnic, PC24/53/64, 13 scenariuszy, obie strony. Powtórzenie identyczne, mutacje float/count wykryte; bufory meczu/taktyk i prywatne globale RNG bez zmian. Następne zależności `006CE110`/`006CE310`, wcześniejsze `006CB700`/`006CB780` i dalsze decyzje/zdarzenia pozostają poza granicą. [Raport](experiments/spatial-preparation-port-result.json).

Wynik portu `006C3950`: 2 519 424 porównania bitów float32 / 0 różnic, 982 odrzucone współrzędne na czytanych ścieżkach, 5 sprawdzonych pominiętych ścieżek, mutacja wykryta. [Raport](experiments/minimum-distance-port-result.json).

**Ta seria sześciu punktów zamknięta w opisanym ograniczonym zakresie.**
Realizuje fragmenty M1/M4; podkrok przygotowania nie wykonuje jeszcze akcji z M5.
**Nie zamyka całego punktu 5 planu**.
Pełna lista pozostałych prac i warunki odbioru: [TODO etapu 5](STAGE-5-TODO.md).
Stan na 2026-10-16: brak własnego pełnego meczu i brak pełnego śladu meczu
porównanego z oryginałem. Dotychczasowe wyniki dotyczą ograniczonych fragmentów.

Aktualny stan izolowanej gry: Full Time Blackburn 1–2 Arsenal, 18.08.2001;
tracer odłączony i instrukcje przywrócone. Następny etap: poszerzyć podkrok
o decyzję i skutki zdarzenia po zbadaniu kolejnych zależności oraz pozyskać
jego pełne wejścia live. Ślad złożonego podkroku pochodzi z prywatnego PE;
live dotyczy osobno samego `006C3950`.

## Zamknięta seria: predykat wyboru i następny odbiorca geometrii

- [x] Ustalić jawny kontrakt API Odin dla `006C3010`: badany zawodnik, 20 kandydatów danej strony, słowo taktyczne i cel. Zachować signed-byte filtering, porównania float32 oraz regułę remisu dla słowa równego 1; opisać odrzucanie wejść spoza domeny osobno od zachowania oryginału.
- [x] Zaimplementować predykat `006C3010` w Odin, wykorzystując gotowy lookup `006F09B0`; bez PRNG i modyfikowania stanu meczu. Nie przypisywać znaczenia słowu taktycznemu 1 bez dodatkowego dowodu.
- [x] Porównać port z 839 808 zapisanymi wynikami oryginału: wszystkie 12 scenariuszy, obie strony, PC24/53/64; sprawdzić wykrycie mutacji wyniku i granice domeny API. Każdą różnicę wyjaśnić przed rozszerzeniem zakresu.
- [x] Rzeczywiste wywołania `006C3010`: przygotowano zwykły mecz Blackburn–Arsenal (18.08.2001), 100 wywołań / 0 różnic z Odin, obie strony i cztery adresy powrotu, 200 próbek x87 `027F`, PRNG bez zmian wewnątrz każdego wywołania. Wejścia i wynik potwierdzają 84 bliższych kandydatów, 7 remisów i 9 akceptacji; wszystkie słowa taktyczne = 1. Pięć miejsc instrukcji niezależnie sprawdzone po odłączeniu. [Raport](experiments/selector-live-01-result.json).
- [x] Zbadać następnego małego odbiorcę geometrii `006C3950`: instrukcje, zależności, filtrowanie kandydatów i wartości szczególne; przygotować przypadki oryginału przed decyzją o porcie. Uzupełnić mapę połączeń z dispatcherem na podstawie zweryfikowanych odwołań.

Kolejność nowej serii: kontrakt → port `006C3010` → pełne porównanie
syntetyczne → rzeczywiste wywołania → przygotowanie `006C3950`.
Punkt startowy: [kontrakt i przypadki oryginału](functions/nearest-candidate.md).
Przy każdym zakończonym punkcie dopisać wynik, zakres i odnośnik do raportu.
Dogrywka, karne, pełny scheduler i port całego dispatchera nie należą do tej listy.

**Pięć punktów tej serii zakończone w opisanym zakresie.** Następny etap:
port `006C3950` i porównanie z przygotowanym korpusem; dodatkowe gałęzie live
`006C3010` (inne słowa taktyczne i akceptacja przy zerowej odległości) pozostają
bez obserwacji. Stan izolowanej gry po tamtej serii: pauza, minuta 71, ekran Arsenal
Tactics po czerwonej kartce Henry'ego; tracer odłączony. Ślad selektora dotyczy
wcześniejszego licznika 4..55 w pierwszej połowie, nie późniejszej karty/pauzy.

Wynik analizy `006C3950`: 63 instrukcje, pięć zweryfikowanych wywołań (w tym dispatcher `007109F0`), filtr bitu 0 słowa taktycznego, wartości 0/5000. Przygotowano 2 519 424 przypadki oryginału / 0 różnic kontraktu, powtórzenie identyczne. [Opis](functions/minimum-distance.md).

Wynik pierwszych trzech punktów: API `Selection_Subject` / 20 kandydatów, port `is_nearest_candidate`, 839 808 porównań / 0 różnic; 1473 odrzucone współrzędne, 4 zaakceptowane pominięte ścieżki, mutacja wykryta. [Raport](experiments/nearest-candidate-port-result.json).

## Zamknięta seria: geometria, zegar i dokładny replay

- [x] Geometria `006F09B0`: sprawdzono wszystkie 20 instrukcji, signed-byte narrowing i domenę x=0..8/y=0..11; eksport 108 dokładnych float32 z `00A15E44` i niezależna kontrola danych PE.
- [x] Port lookupu w Odin: wszystkie 11 664 pary źródło/cel × PC24/53/64 = 34 992 porównania / 0 różnic; 982 wejścia spoza domeny odrzucone, mutacja wyniku wykryta. [Opis i raport](functions/pitch-distance.md).
- [x] Pierwszy pomiar zegara: 11 jednostek/min potwierdzone dzieleniem w dwóch odbiorcach oraz GUI 5/7/8 przy liczniku 59/82/93. Pauza: stały zegar i PRNG; zsynchronizowany cykl Resume/Pause: 160 próbek. 31 bezpośrednich instrukcji zapisu zweryfikowanych w Ghidrze; zapisy przez aliasy i pełny scheduler poza tym zakresem. [Raport](experiments/clock-observation-result.json).
- [x] Przerwa i koniec regulaminowego czasu `006BD930`: 77 + 53 wywołania, 263 próbki x87 `027F`, 3 losowania / 0 rozbieżności PRNG, bez odświeżeń wewnątrz helpera. Przerwa: 536/495/+40 → 495/990/+0, wynik 1; koniec: 1019/990/+28 → próg 0, seria 4, wynik 4 i ekran wykonawców karnych. Sekwencja wejść/wyjść, bez śladu każdego zapisu wewnątrz funkcji. [Opis](functions/period-boundaries.md).
- [x] Komplet zależności na wejściu jednego rzeczywistego callera po zmianie Bergkamp → Lauren: 547 rekordów przy zatrzymanym zdarzeniu debuggera, powtórny odczyt identyczny; wszystkie modelowane końcowe wyjścia i granice losowań kontra Odin: 136 porównań / 0 różnic, mutacja wykryta. To pierwszy caller grupy aktualizacji, slot 0, nie wywołanie samego Laurena. [Opis](functions/entry-caller-replay.md).
- [x] Wydzielono mały predykat wyboru `006C3010` z pętli `006B98C0`: 75 instrukcji, cztery zależności, jawne wejścia/AL, reguła remisu zależna od słowa taktycznego badanego zawodnika. Przygotowano 839 808 przypadków oryginału, 12 scenariuszy, obie strony i PC24/53/64; kontrakt bez różnic, powtórzenie identyczne. Port selektora pozostaje następnym etapem. [Opis](functions/nearest-candidate.md).

Kolejność: geometria → pomiar zegara → granice okresów → dokładny replay
wywołania → pierwszy fragment wyboru akcji. Nie zamykamy całego silnika
na podstawie ukończenia pojedynczej serii. Szczegóły i punkty zaczepienia:
[mapa przebiegu](functions/inplay-flow.md).

**Ta seria sześciu punktów jest zamknięta w opisanym zakresie.** Stan
izolowanej gry po tamtej serii: pauza przy 90. minucie, ekran Arsenal Penalty Takers;
tracery odłączone, instrukcje przywrócone. Nie przeprowadzono serii karnych.

Następny etap do realizacji: port `006C3010` do Odin i porównanie z zapisanymi
839 808 wynikami oryginału. Dalej: rzeczywisty ślad użycia predykatu oraz
kolejne małe fragmenty dispatchera. Dogrywka, karne, producenci doliczonego
czasu i kolejność pojedynczych zapisów okresu pozostają poza zamkniętą serią.

## Zamknięta seria: pierwszy pomiar podczas gry

- [x] Pierwszy pomiar podczas gry: 22 wywołania, 308 losowań, 374 próbki x87; helper Odin zgodny w 594 porównaniach. Pełny caller na osobnej migawce z 5. minuty: 132 przypadki / 28 116 porównań / 0 różnic.
- [x] Pierwsza zmiana zawodnika i przydziału pozycji: Edu → Ljungberg oraz Vieira ↔ Bergkamp; 11 wywołań po zmianie zawodnika, 10/11 po zmianie pozycji (limit tracera).
- [x] Rozszerzono pełny replay o Liverpool i kontekst meczu po zmianie zawodnika/pozycji; zwykłe kluby, bez nowej walidacji afiliacji.
- [x] Pierwsza mapa pętli stanu, progów okresów i odbiorców atrybutów; wybrano `006F09B0` jako małą zależność geometrii do następnego portu. Pełny zegar i dispatcher pozostają dalszym zakresem.
- [x] Uzupełniająco: sekwencja GUI Copy All → Paste → Undo; widoczna geometria przywrócona, Cancel pozostawił 50 389 bajtów kontekstu meczu bez zmian. Bez nowego dowodu binarnego wszystkich 132 punktów edytora.

Celem sesji jest pierwszy porównany fragment rzeczywistego przebiegu meczu.
Każdą rozbieżność wyjaśniamy przed rozszerzeniem zakresu. Kolejność zgodna
z etapem 5 [planu](PLAN.md); wybór fragmentu do portu zależy od analizy.

### Wyniki punktów 1–4 — pierwszy ograniczony zakres

- [x] Potwierdzono działający izolowany proces i ekran wyboru składu Arsenal–Liverpool.
- [x] Dodano dołączanie tracera do istniejącego procesu oraz adres powrotu i bajty zawodnika przed/po wywołaniu.
- [x] Test launch/detach/attach: 48 uporządkowanych trafień, x87 `0x027F`, poprawne zakończenie procesów testowych; kompilacja bez ostrzeżeń.
- [x] Pomiar po rozpoczęciu meczu i niezależna kontrola przywrócenia czterech instrukcji.
- [x] Końcowy helper na obserwowanych bajtach: 594 porównania z Odin, zero różnic, kontrolna mutacja wykryta.
- [x] Osobna migawka zatrzymanego meczu: 547 rekordów / 272 178 bajtów; powtórny odczyt całej kolekcji identyczny.
- [x] Pełny caller oryginał/Odin na tej migawce: 132 przypadki, 28 116 porównań, zero różnic; oba przebiegi powtarzalne, mutacja wykryta.

[Test tracera](experiments/inplay-tracer-self-test.json). Dołączanie w Wine
generuje dodatkowy breakpoint `ntdll!DbgBreakPoint`; obsługę sprawdzono
na kontrolowanym procesie przed użyciem w grze. Tracer zmienia tymczasowo
pamięć instrukcji i czas wykonania.

Raporty: [ślad podczas gry](experiments/inplay-trace-result.json),
[migawka w pauzie](experiments/inplay-snapshot-result.json),
[pełny replay](experiments/inplay-caller-result.json),
[mapa sterowania i następny port](functions/inplay-flow.md).
Stan po tamtej serii: pauza, minuta 5, Arsenal–Liverpool 0:0; tracer odłączony.
W śladzie 1 naturalne wywołanie `update=false` wraca do `006FCB0D`,
pozostałe 21 `update=true` do `006BBE20`. Druga seria jest ucięta po slocie 9.
Pełny replay migawki i ślad wywołań są oddzielnymi eksperymentami:
nie przechwycono kompletu rekordów zewnętrznych dokładnie na wejściach tych
22 wywołań. Nie deklarujemy pełnej zgodności całego śladu meczu.

[Copy All w GUI](experiments/tactic-copyall-gui-result.json): With Ball →
Copy All → Without Ball → Paste → Undo → Cancel. Sprawdzono menu i widoczną
geometrię zaznaczonej komórki. Próby inspekcji drugiej komórki nie zmieniły
widocznego zaznaczenia, więc nie zaliczono ich jako dodatkowego pokrycia.
Po Cancel prefiks meczu 50 389 bajtów jest identyczny z migawką w pauzie.
Całe 132 punkty nadal mają wcześniejszy oracle, a nie nową binarną próbę GUI.

**Lista tej serii zamknięta w powyższym ograniczonym zakresie.** Następny
konkretny etap: `006F09B0` i tablica `00A15E44` — sprawdzić instrukcje,
wyeksportować dokładne bity, ustalić domenę i porównać oryginał/Odin dla
wszystkich poprawnych par współrzędnych. Potem kolejni odbiorcy geometrii
i pomiar pętli `006B98C0` oraz przejść okresów `006BD930`.
Pełny zegar, dispatcher i ślad całego meczu pozostają otwarte.

## Zamknięte TODO poprzedniej sesji

- [x] Podstawowa walidacja GUI edytora taktyki.
- [x] Pierwszy rzeczywisty zrzut przed rozpoczęciem meczu i kontrola struktury.
- [x] Podstawowe zewnętrzne rekordy staff/player i prefiksy obu klubów.
- [x] Relacje, menedżer i używane wiersze selekcji oraz stan sesji.
- [x] Pierwszy replay API na rzeczywistych danych: selektor źródła, 4 przypadki / 8 porównań / 0 różnic.
- [x] Rekordy linków, wiersze bazy, runtime ID aliasów i bieżąca data.
- [x] Replay lookupu, korekty linku i helpera źródłowego: 31 zawodników, PC24/53/64, 279 porównań / 0 różnic.
- [x] Kontekst rozgrywek/powiązań i stabilny stan oraz tablica PRNG.
- [x] Adapter i wykonanie pełnego API na 22 zawodnikach: 132 przebiegi, bez odrzuceń, powtarzalny wynik; źródła sprawdzone w 93 porównaniach.
- [x] Pełny caller na przechwyconych wejściach kontra Odin: 132 przypadki / 28 116 porównań / 0 różnic.
- [x] x87 na granicach odświeżania oraz ślad kolejności PRNG: 22 wywołania, 308 losowań, 374 próbki `0x027F`, bez rozbieżności.

TODO sesji zamknięte w opisanym zakresie. Pomiar dotyczy przygotowania meczu Arsenal–Liverpool (12.08.2001), przed potwierdzeniem składu; nie całego spotkania. [Raport](experiments/live-match-trace-result.json).

Dalsze rozszerzenia poza zamkniętą listą: ślad podczas gry i zmian zawodników, kolejne konteksty/kluby oraz pełna sekwencja GUI Copy All.

## Aktualny zakres odświeżania — licznik i pełna lista pól

**Tworzenie roboczych float32 w ciągłym przebiegu: 34/34 sprawdzone, 0/34 pozostało.**
**Ciągły przebieg odświeżania floatów dochodzi do oryginalnego końca funkcji:
`0x006EC010..0x006EECA9`. Wszystkie 18 bloków korekt/warunków są sprawdzone.**
Najnowszy test całego callera: 98 304 przypadki, 45 219 840 porównań, zero różnic;
x87 PC24/53/64. Integracja aliasów i rodziców przeszła testy syntetyczne pełnego przebiegu.
Pełny caller sprawdzono też na migawkach przed meczem oraz w pauzie w 5. minucie:
po 132 przypadki / 28 116 porównań / zero różnic.
Na wejściu jednego późniejszego rzeczywistego wywołania przechwycono już
pełny graf zależności i potwierdzono 136 wartości wyjścia/granic losowań;
nie rozszerza to zgodności na wszystkie wywołania meczu.
Końcowy rekord linku jest jawnym wejściem API; jego faktyczne
pochodzenie w testowanym wariancie potwierdza migawka oryginalnego wskaźnika.
Zaznaczenie pól poniżej dotyczy ich tworzenia; późniejsze korekty mają osobną
checklistę. Pełny test obejmuje także końcowe wartości wszystkich 34 floatów.

| Warstwa | Ile pól | Co jest sprawdzone | Co pozostaje |
| --- | ---: | --- | --- |
| Robocze `float32`, `+0x71..+0xF5`, krok 4 | 34 | Tworzenie i końcowe korekty wszystkich 34; pełny replay rzeczywistych migawek przed meczem i w 5. minucie | Pełna zgodność śladu przy kolejnych wywołaniach i dalsze warstwy meczu |
| Dalsze `int16`, `+0x11A..+0x196`, krok 2 | 63 | Tworzenie63/63, dispatcher63/63, obliczana kara i cały caller; także obie rzeczywiste migawki | Pełne wejścia na granicach kolejnych wywołań |
| Wspólne `+0x3B` | 1 pomocnicze `int16` | Wyliczenie i integracja z karą, także w pełnym replayu rzeczywistych migawek | Pełna sekwencja wywołań meczu |

**34 + 63 to dwie warstwy wartości, a nie 97 niezależnych atrybutów profilu.**
Potwierdzenie liczby 34: wszystkie 3139 instrukcji funkcji zostały przejrzane
pod kątem unikalnych docelowych offsetów `FST/FSTP float ptr [ESI+offset]`.
Adresy zapisów i status każdego pola: [pełny spis](structures/working-attribute-inventory.json).
Mapa 63 dalszych pól: [dispatcher int16](structures/derived-attribute-table.json).

**Połączenie obu warstw z obliczaną karą i całym callerem:**
98 304 syntetyczne przypadki,45 219 840 porównań,zero różnic.
Obejmuje `006EECB0..006F05C7`, wszystkie63 wejścia/wyjścia int16,
dziesięć bajtów pomocniczych i `006F44A0..006F45F1` z14 losowaniami.
[Raport](experiments/refresh-caller-result.json), [zakres i ograniczenia](functions/refresh-caller.md).

### Checklist: tworzenie 34 roboczych float32

Nazwy w nawiasach pochodzą ze sprawdzonej mapy społeczności; nie wszystkie
zostały niezależnie potwierdzone w GUI. Nienazwanym polom nie przypisujemy
zgadywanych etykiet. Lista jest uporządkowana według offsetu, nie kolejności kodu.

- [x] `0x71` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x75` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x79` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x7d` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x81` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x85` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x89` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x8d` (Crossing) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x91` (Decisions) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x95` (Dribbling) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x99` (Finishing) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0x9d` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xa1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xa5` (Handling) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xa9` (Heading) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xad` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xb1` (LongShots) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xb5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xb9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xbd` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xc1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xc5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xc9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xcd` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xd1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xd5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xd9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xdd` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xe1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xe5` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xe9` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xed` (Versatility) — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xf1` — tworzenie sprawdzone w ciągłym przebiegu.
- [x] `0xf5` — tworzenie sprawdzone w ciągłym przebiegu.

### Checklist: tworzenie wejść 63 pól int16

**63/63 sprawdzone, 0/63 pozostało.** Odhaczenie oznacza tworzenie wejścia
z floatów, dla wszystkich 63 także połączenie z gotowym dispatcherem.
Kara pozostaje jawnym wejściem tego połączenia; pominięte obliczenia kary
oraz pól pomocniczych nie są nim objęte. Kolejność poniżej: offsety pól.

- [x] `0x11A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x11C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x11E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x120` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x122` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x124` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x126` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x128` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x12A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x12C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x12E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x130` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x132` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x134` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x136` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x138` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x13A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x13C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x13E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x140` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x142` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x144` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x146` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x148` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x14A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x14C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x14E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x150` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x152` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x154` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x156` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x158` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x15A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x15C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x15E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x160` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x162` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x164` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x166` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x168` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x16A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x16C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x16E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x170` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x172` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x174` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x176` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x178` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x17A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x17C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x17E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x180` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x182` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x184` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x186` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x188` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x18A` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x18C` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x18E` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x190` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x192` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x194` — wejście i połączenie z dispatcherem sprawdzone.
- [x] `0x196` — wejście i połączenie z dispatcherem sprawdzone.

Tworzenie wszystkich wejść domknięte do `0x006F0425`; potem działa sprawdzony
dispatcher `0x006F0426..0x006F05B6`. Wyliczenie kary i pomocniczych bajtów
przed tworzeniem wejść oraz późniejsze `0x006F44A0` pozostają poza tą kompozycją.
Szczegóły: [pierwsze wejścia int16](functions/derived-input-head.md), [kolejne trzy grupy](functions/derived-input-opening.md), [komplet 63 wejść](functions/derived-inputs-complete.md).

### Dalsze korekty — ostatnia seria

- [x] `0x006EE239..0x006EE2CC`: limit staff i sześć mnożników.
- [x] `0x006EE2CD..0x006EE36D`: flaga `0x40000`, rzeczywisty PRNG `bounded(50)`.
- [x] `0x006EE36E..0x006EE45A`: powiązany rekord, signed progi i reputacja klubu.
- [x] `0x006EE45B..0x006EE496`: maska `0x17`, jakość i `staff57`.
- [x] `0x006EE497..0x006EE4CB`: maska `0x2088`, próg `4250`.
- [x] `0x006EE4CC..0x006EE502`: maska `0x38DA00`, jakość `1` / poniżej `6`.
- [x] `0x006EE503..0x006EE61C`: flaga `0x20000`, ścieżka bez losowania / `bounded(20)`.
- [x] `0x006EE61D..0x006EE72D`: flaga `0x40`, ścieżka bez losowania / `bounded(25)`.
- [x] `0x006EE72E..0x006EE744`: rzeczywiste wcześniejsze wyjście dla `record40=0`; uwzględniony wpływ bajtu na wcześniejszy wybór źródła.
- [x] Cztery funkcje porównujące relacje klub/menedżer: port i 393 216 porównań z oryginałem, bez różnic.
- [x] `0x006EE745..0x006EE82B`: relacja z klubem przeciwnika, korekty `+75` i `+F5`.
- [x] `0x006EE82C..0x006EE918`: relacja z menedżerem przeciwnika, korekty `+75` i `+F5`.
- [x] `0x006EE919..0x006EE9B2`: relacja z własnym klubem, korekta `+F5`.
- [x] `0x006EE9B3..0x006EEA75`: relacja z własnym menedżerem, korekty `+E1` i `+F5`.
- [x] `0x006EEA76..0x006EEBD9`: relacja z zawodnikiem wskazanym przez oryginalny selektor; porównany także wybrany slot.
- [x] `0x006EEBDA..0x006EEC43`: pierwszy signed iloraz z zapamiętanego linku, próg binary64 `1.01`, odejmowanie od `+E1`.
- [x] `0x006EEC44..0x006EECA9`: drugi iloraz, dodawanie do `+E1`, oryginalne zakończenie funkcji.


Szczegóły, testy i ograniczenia: [korekty wspólne](functions/refresh-shared-corrections.md), [losowania 20/25 i record40](functions/refresh-trait-draws.md), [korekty relacji](functions/refresh-relation-corrections.md), [pełny przebieg i końcowe korekty](functions/refresh-complete.md).

### Pozostałe bramki poza powyższą checklistą

- [x] Wszystkie wspólne/kontekstowe korekty floatów do `0x006EECA9`.
- [x] Tworzenie wszystkich **63/63 wejść int16** i połączenie z floatami oraz dispatcherem; kara jest jawnym wejściem.
- [x] `00540A50`: wszystkie82 pary aliasów, obie strony, priorytet i zmiany flag.
- [x] `005409B0/0053B3D0`: klasyfikacja i indeks rodzica.
- [x] `00600A50` z rodzicami oraz `008982B0/00897590`: resolver, wiersz i slot źródłowy na grafie.
- [x] Połączenie resolverów z lookupem rekordów i pełnym odświeżaniem: aliasy, wybór pierwszego/drugiego rekordu, rodzic i dziedziczona kontrola.
- [x] Pełne odświeżanie połączone z obliczaną karą, bajtami pomocniczymi i `0x006F44A0`; pełny caller sprawdzony syntetycznie.
- [x] Podstawowa walidacja GUI: zakładki,drag/Undo,Copy/Paste,Reflect,ograniczenia Overview; Copy All ma osobny oracle, bez nowej próby GUI.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

Poniżej znajduje się **chronologiczny dziennik** wcześniejszych etapów.
Starsze listy TODO opisują stan z chwili wpisu; aktualny zakres i licznik są powyżej.

## Historia — pierwsza seria

- [x] Połączyć się z Ghidrą i potwierdzić badany program oraz SHA-256.
- [x] Sporządzić manifest plików i rozpoznać deklarowaną wersję EXE (3.9.68; modyfikacje nadal do sprawdzenia).
- [ ] Zebrać konkretne ustalenia z forum i porównać je z naszym EXE.
- [x] Odczytać techniczny wpis Side Arrows i potwierdzić adres, pola oraz stałe formuły w EXE.
- [ ] Znaleźć odwołania do index.dat, staff.dat i club.dat.
- [x] Znaleźć loader index.dat i sekcje club/staff w indeksie.
- [x] Odtworzyć wstępny układ rekordów index.dat i porównać z plikiem.
- [x] Opisać pierwsze funkcje odczytu i szkic struktur danych.
- [x] Uruchomić diagnostyczny czytnik indeksu w Odin i zweryfikować 22 sekcje.
- [x] Uruchomić pełny proces kopii gry i odczytać ścieżkę EXE, CWD, PRNG i konteksty wątków.
- [ ] Potwierdzić pełny kontrolowany scenariusz GUI i meczu.
- [x] Wykonać izolowany fragment oryginalnego EXE w CrossOver z kontrolowanymi wejściami i x87.
- [x] Wybrać niewielki algorytm do pilotażu: skalowanie kary przez wszechstronność, 0x006EF5AF–0x006EF5D4.
- [x] Odtworzyć fragment skalowania w Odin i porównać z oryginalnymi instrukcjami: 3932160 przypadków, zero różnic.

## Bieżący etap — pełna kara pozycyjna

- [x] Zlokalizować dwie funkcje odczytujące maski pozycji: 0x006C38C0 i 0x006C38F0.
- [x] Potwierdzić inicjalizację czterech wskaźników tablic pozycji w kontekście meczu: [opis](structures/match-position-tables.md).
- [ ] Ustalić znaczenie bitów oraz rozdzielenie pozycji bazowej i strzałki.
- [x] Powiązać maski w PCT, obiekcie taktyki i kontekście meczu.
- [x] Odczytać 40 taktyk w Odin i sprawdzić 440 par masek niezależnym dekoderem.
- [x] Sprawdzić oryginalne przebudowanie masek z siatek: 40 bazowych i 440 celowo zmienionych kopii, zero różnic.
- [x] Powiązać statycznie etykiety With Ball/Without Ball z indeksami siatek oraz maski z rysowaniem Overview.
- [x] Przenieść funkcję obsługi edycji: 6600 operacji z porównaniem stanu i cofania, zero różnic.
- [ ] Potwierdzić powyższe kontrolowaną edycją w pełnym GUI gry.
- [x] Przenieść wyznaczanie masek z siatek do Odin: 6363 taktyki i 5320 operacji edycji, zero różnic.
- [x] Zweryfikować remisy, uśrednianie pozycji i aktualizację markerów, w tym nietypowy remis z GK.
- [ ] Odtworzyć obliczanie kary przed skalowaniem i wpływ na atrybuty.
- [x] Odtworzyć naliczanie bazowe: 6291456 porównań, zero różnic.
- [x] Odtworzyć połączone naliczanie z drugą maską, skalowaniem i zmianą stanu: 18874368 porównań, zero różnic.
- [x] Zlokalizować tabelę 63 dalszych przeliczeń pól i zapisać statyczną mapę gałęzi.
- [ ] Powiązać te pola z nazwami atrybutów i zweryfikować ich przeliczenia wykonaniem.
- [x] Odtworzyć osiem gałęzi i dispatcher 63 pól: 27561216 porównań, zero różnic.
- [x] Odczytać deklaracje player oraz źródło InMatchAttributesRaw; 20 bloków starych bajtów zgodnych z EXE.
- [x] Powiązać osiem bajtów nazwanych w społeczności z roboczymi polami float w 0x006EC010.
- [ ] Rozpoznać znaczenie złożonych pól int16, zachowując odrębność od atrybutów profilu.
- [x] Zmierzyć x87 w pełnym procesie po starcie: cztery wątki z 0x027F (53 bity).
- [ ] Przechwycić rzeczywisty control word x87 oraz wejścia podczas meczu.
- [ ] Porównać pełny algorytm z oryginałem na kontrolowanych scenariuszach.

## Dalsze etapy

- [x] Odtworzyć arytmetykę PRNG i jawny stan: 3 800 031 losowań, zero różnic.
- [ ] Przechwycić kolejność losowań podczas meczu oraz kontrolować pozostałe seedy/zegary.
- [ ] Odtworzyć pojedynczy mecz bez GUI.
- [ ] Odtworzyć aktualizację dnia i sezonu.
- [ ] Zintegrować interfejs raylib i sprawdzić długie przebiegi.

## Potwierdzone ustalenia

- Ghidra: cm0102.exe, PE, x86 32-bit little-endian, baza 0x00400000.
- SHA-256: 0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86.
- Obecna baza Ghidry zawiera 9241 funkcji; liczba może zmieniać się wraz z analizą.

Szczegółowy zakres i kryteria: [PLAN.md](PLAN.md).

Wyniki pierwszej sesji: [INITIAL_FINDINGS.md](INITIAL_FINDINGS.md).
Manifest obejmuje 812 plików. Powstały [czytnik Odin](../tools/inspect_db/main.odin), [raport sekcji](database_sections.csv) oraz [opis czytników](functions/database-readers.md).

Forum działa przez przeglądarkę. [Rejestr źródeł](sources.md) rozróżnia twierdzenia autora i wyniki weryfikacji.

Zakończono pilotaż [fragmentu kary pozycyjnej](functions/positional-penalty.md): [raport](experiments/penalty-pilot-result.json), [kod Odin](../src/sim/penalty/penalty.odin), [powtarzalny eksperyment](../tools/penalty_oracle/README.md). Pełna gra i debugger podczas meczu pozostają niesprawdzone. Osiągnięto pierwszy kamień milowy dla izolowanego skalowania, nie dla pełnej kary ani meczu.

Nazwy i komentarze pięciu czytników dodano w Ghidrze; zapis zmian: [ghidra_annotations.json](ghidra_annotations.json). Nie potwierdzono jeszcze zapisu projektu na dysk przez GUI.

Najnowszy wynik: [połączone naliczanie kary](functions/positional-penalty-combined.md), [raport 18,8 mln przypadków](experiments/penalty-full-result.json). Następny punkt: pochodzenie masek w taktyce oraz mapowanie i test dalszych pól atrybutów.

Kolejny etap zakończony: [63 przeliczenia pól](functions/derived-attributes.md), [raport 27,5 mln porównań](experiments/derived-attributes-result.json). Robocze nazwy wejść są w [mapie społeczności](structures/player-record-community-labels.json); nazwy złożonych wyjść i ślad meczu nadal otwarte.

Najnowszy etap: [pochodzenie masek taktyki](structures/tactic-layout.md), [raport 480 eksperymentów](experiments/tactics-normalization-result.json). W 115 z 440 miejsc taktyk obie maski się różnią; drugą maskę potwierdzono jako odtwarzaną z siatek, a nie bezwarunkowo przejmowaną z pliku. Następny punkt: interpretacja stanów/UI i port klasyfikatora pozycji.

2026-10-15: stan analizy zapisany i wypchnięty jako `a414b5a` na `origin/main`. Kolejny krok: port `split_position` i `reference_point` w `src/legacy/tactics/reference.odin`. Wyczerpujące porównanie wszystkich poprawnych masek 0..8191, dwóch stanów i 12 komórek: **192 048 punktów, zero różnic** względem oryginalnego x86. [Raport](experiments/tactic-reference-result.json). Uruchomienie: `python3 tools/penalty_oracle/run_reference.py`. Wybór najbliższej pozycji, remisy, aktualizacja markerów i etykiety UI pozostają do przeniesienia; funkcja punktów wzorcowych jest gotowa.


Najnowszy wynik: **[klasyfikator siatek w Odin](functions/tactic-classifier.md)**. Punkty wzorcowe: 192 048 porównań. Klasyfikacja: 6363 przypadki / 69 993 wywołania. Sekwencje edycji: 5320 wywołań z porównaniem masek, markerów, podsumowania i całych siatek po każdym kroku. Wszystkie porównania zgodne. Odtworzono szczególną regułę remisu obejmującego GK. Następny punkt: kontrolowana edycja taktyki w pełnej grze, potwierdzenie etykiet stanów oraz powiązanie wejść klasyfikatora i kary z rzeczywistym stanem meczu.


Kolejny etap bez dodatkowego ponaglenia: **[PRNG i seeding](functions/random-stream.md)**. Port tabelowego generatora i CRT przeszedł 3 800 031 losowań / 4 019 343 porównania stanu, zero różnic dla trzech precyzji x87. Zapisano [1285 miejsc wywołań w zakresie meczu](structures/random-match-callers.json), potwierdzono statycznie argument `-seed` i zewnętrzne reseedowanie CRT. Następna bramka to kontrolowany ślad pełnej gry.

Próba GUI: kopia gry w ignorowanym `build/runtime-game` została uruchomiona przez CrossOver, a następnie zakończona po sprawdzeniu procesu. Nie potwierdzono widoku gry. Computer Use zgłasza oczekiwanie na dokończenie uprawnień w oknie konfiguracji; brak sterowania GUI nie blokuje analizy statycznej i izolowanych eksperymentów. Oryginalny katalog `game/` nie służył jako katalog roboczy próby.

Diagnostyka GUI: użytkownik potwierdził włączenie Nagrywania ekranu i Dostępności. Po resecie sesji CUA i ponownej próbie CrossOver narzędzie nadal zgłasza `Computer Use permissions are not granted`. Do sprawdzenia po pełnym ponownym uruchomieniu aplikacji ChatGPT/Codex; nie zakładamy, że brakuje któregoś systemowego przełącznika.


Aktualny etap: **[edytor i nazwy stanów](functions/tactic-editor.md)**. Potwierdzono statycznie With Ball → stan 1 i Without Ball → stan 0 oraz drogę masek do rysowania Overview. Oryginalny callback edycji porównano z Odin: 2641 sekwencji / 6600 operacji, zero różnic, w tym kopia do cofania i blokady.

**[Pełny proces i izolacja](experiments/runtime-isolation.md)**: dostęp Computer Use działał po dodaniu helpera do nagrywania ekranu; poprzedni brak uprawnień jest rozwiązany. Pozostały przekroczenia czasu obsługi okien Wine/CrossOver. Odtworzono przekierowanie CWD przez rejestr; oddzielna butelka `cm-analysis` wskazuje kopię gry. Dwa odczyty procesu potwierdzają izolację, stabilny PRNG i x87 0x027F w czterech wątkach ([raport](experiments/runtime-startup-result.json)). Nie jest to jeszcze pomiar meczu. Użytkownik został zapytany, czy Mac jest odblokowany; odpowiedź pozwoli wykluczyć jedną z przyczyn timeoutów GUI.


Dalszy krok: reguły widoczności Overview i siatek są w `src/legacy/tactics/visibility.odin`. Porównano 638 000 wyników na 2320 taktykach, w tym wszystkie wartości signed-char markerów i wielokrotne nakładanie; zero różnic ([raport](experiments/tactic-visibility-result.json)). Nazwy i komentarze sześciu funkcji eksportowano do [ghidra_editor_annotations.json](ghidra_editor_annotations.json).

Automatyczna kontynuacja: włączono heartbeat tego czatu co godzinę (`kontynuacja-analizy-cm-01-02`). Ma przechodzić do kolejnych wykonalnych etapów, aktualizować tę listę i nie ponawiać bez końca niezmienionych błędów GUI. Powiadomienia dotyczą istotnych wyników albo nowych blokad.

2026-10-15: użytkownik potwierdził odblokowanie Maca. Ponowny odczyt CrossOver nadal kończy się `timeoutReached`; blokada ekranu jest wykluczona i nie ma nowego dowodu na brak uprawnień. Analiza statyczna trwa dalej: potwierdzono bezpośrednią ścieżkę intro 0x005CCCD0 → 0x005CD0BD → parser `-seed` 0x0081B890. Losowanie wyboru obrazu intro poprzedza parser, dlatego snapshot startowy nie potwierdza zastosowania argumentu. Szczegóły w [opisie PRNG](functions/random-stream.md).

2026-10-15, kolejna próba: **GUI gry dostępne**. Po zamknięciu procesów i czystym starcie przez vendorowy launcher `cm0102.app` można odczytać okno i wysyłać wejście. Escape przeprowadził z czarnego intro do Setup Game; Start New Game → Select League(s) → Next wyświetla prośbę o CD. Potrzebna ścieżka do lokalnego nośnika, o którą zapytano użytkownika. Meczu ani edycji taktyki jeszcze nie potwierdzono. Raport odczytu procesu odświeżono; probe zawiera teraz kandydaty adresów ze stosu. Szczegóły: [izolacja i GUI](experiments/runtime-isolation.md).

2026-10-15: **CD wykryte, ładowanie bazy rozpoczęte**. Zamontowane
`/Volumes/CM0102` jest już przypisane jako D: w `cm-analysis`.
Potwierdzenie OK usunęło komunikat Insert CD; widoczny postęp ładowania
Player histories. Kontynuacja do kontrolowanej rozgrywki.

Po odczycie nośnika gra pokazała „CD Not Required”, następnie formularz
Enter Name. Baza została załadowana. Wprowadzanie tekstu przez typeText
pozostawiło tylko ostatnie litery (M / S); klawisze Tab i Return działają,
lecz kliknięcia na tym etapie zgłaszają `noWindowsAvailable`. Ponowne
powiązanie aplikacji i Raise nie usunęły błędu. Zrzuty okna nadal działają.
Nie potwierdzono zatwierdzenia menedżera ani wejścia do meczu.

2026-10-15, kontynuacja niezależna od GUI: rozpoznano statycznie
**[akcję Undo edytora](functions/tactic-undo.md)**. Przycisk ma akcję 15;
fragment `0x008A1312..0x008A133B` kopiuje 0x3C1F bajtów z backupu do
taktyki i zużywa dostępny krok cofania, zachowując sam backup. Brak
przeliczenia klasyfikatora i resetu flagi `changed` w tym fragmencie.
Test wykonania Undo i jego port pozostają do wykonania; wcześniejszy
raport edytora potwierdzał jedynie tworzenie kopii.

2026-10-15: **Undo przeniesione i porównane: 24 576 przypadków, zero
różnic** ([raport](experiments/tactic-undo-result.json)). Test oryginalnych
42 bajtów wykrył i skorygował wcześniejsze założenie: `changed` leży
w kopiowanym obszarze, więc Undo przywraca jego wartość z backupu.
Model edytora przechowuje teraz również `backup_changed`. Porównano
pola częściowej taktyki, zachowanie kopii oraz flag; pełny handler/UI
i sekwencje wielu oryginalnych wywołań pozostają osobną walidacją.

Dalsza walidacja Undo: 49 152 oryginalne wywołania na 24 576 przypadkach.
Po drugim cofnięciu cały bufor UI pozostaje niezmieniony; zero różnic
w porównaniu obsługiwanych pól z Odin.

2026-10-15: na prośbę użytkownika wstrzymano godzinowe wznawianie
(status PAUSED). Dwa kolejne etapy wykonano w jednej turze:
- [x] Odbicie komórki: 140 sekwencji, 6960 operacji / 76 560
  klasyfikacji; zero różnic względem oryginalnego 0x005B47A0.
- [x] Kopiowanie/wklejanie komórek i całych stanów: 140 sekwencji,
  8080 operacji / 456 720 klasyfikacji; zero różnic.
- [x] Przenieść i porównać callback UI wklejania, w tym gating,
  schowek oraz tworzenie kopii Undo w sekwencjach operacji.
Szczegóły: [operacje siatek](functions/tactic-grid-operations.md),
raporty tactic-mirror-result.json i tactic-clipboard-result.json.

2026-10-15: **Callback UI wklejania przeniesiony do Odin**:
140 sekwencji / 46 000 operacji wklejania i Undo, zero różnic
([raport](experiments/tactic-paste-result.json)). Porównano bieżącą
taktykę, backup, podsumowania oraz flagi po każdej operacji. Oryginalny
callback dodatkowo sprawdzono pod kątem niezmienności całego UI przy
odrzuceniu, pełnej kopii Undo i zachowania schowka. Uwzględniono także
nietypowe bajty trybu i rodzaju schowka. Szczegóły:
[operacje siatek](functions/tactic-grid-operations.md).
Następna bramka: edycja i wklejanie w pełnym GUI oraz powiązanie
masek i atrybutów z rzeczywistym stanem meczu.

2026-10-15: na prośbę użytkownika ponownie uruchomiono automatyczną
kontynuację kolejnych bramek co godzinę. Poprzednia automatyzacja nie
istniała już w aplikacji; utworzono aktywny heartbeat tego czatu
`kontynuacja-analizy-cm-01-02`. Powiadomienia tylko o istotnych wynikach,
ukończeniu, nowych blokadach lub wymaganej akcji użytkownika.

2026-10-15: **Akcje kopiowania z trwałym schowkiem zakończone**:
140 sekwencji / 120 800 operacji kopiowania, wklejania i Undo,
zero różnic ([raport](experiments/tactic-copy-actions-result.json)).
Kopiowanie działa przy blokadzie edycji; Overview zachowuje poprzedni
schowek. Porównano oba bufory schowka po każdym kroku. Wykonano
oryginalne ciała akcji 16/17, nie cały dispatcher wejścia.

Dostęp Computer Use w tej sesji potwierdzony przez bibliotekę @oai/sky:
lista aplikacji i odczyt panelu CrossOver działają. Odczyt launchera
`/Users/pushupek/Applications/CrossOver/cm0102.app` ponownie zgłosił
`timeoutReached`; bramka pełnego GUI pozostaje otwarta.

2026-10-15: **Połączenie masek taktyki z karą w częściowym kontekście
meczu przeniesione i porównane**. Nowy port
`src/legacy/match/positions.odin`: trzy czytniki masek, flagi slotów
oraz naliczanie kary i aktualizacja właściwego licznika drużyny.
40 par PCT, 15 728 640 odczytów masek, 168 960 obliczeń kary,
zero różnic ([raport](experiments/match-positions-result.json)).
Szczegóły i granice: [tablice pozycji](structures/match-position-tables.md).
- [x] Zweryfikować połączenie tablic obu drużyn, slotów i flag z karą
  na rzeczywistych maskach PCT w syntetycznym kontekście.
- [ ] Przechwycić i porównać te wejścia w uruchomionym meczu.
- [ ] Odtworzyć wcześniejsze odświeżanie i tworzenie pól atrybutów;
  późniejszy dispatcher 63 pól ma już osobny port i raport.

2026-10-15: **Pierwsze robocze atrybuty przed karą przeniesione**:
Decisions (+0x91) i Handling (+0xA5) z funkcji 0x006EC010.
18 874 368 porównań bitów float32, zero różnic przy x87 24/53/64.
[Raport](experiments/working-attributes-result.json),
[opis zakresu](functions/derived-attributes.md). Port ma jawną ograniczoną
domenę modyfikatora (wielokrotności 2^-16, |x|<=65536).

## TODO tej sesji — stan po roboczych atrybutach

- [x] Callback wklejania: blokady, schowek, backup Undo — 46 000 operacji.
- [x] Akcje kopiowania i trwały schowek — 120 800 operacji.
- [x] Połączenie masek obu drużyn z karą — 15 728 640 odczytów
  i 168 960 obliczeń kary.
- [x] Pierwsze dwa robocze pola float (Decisions, Handling)
  — 18 874 368 porównań.
- [ ] Odtworzyć wcześniejsze wyliczenie wspólnego +0x3B i modyfikatora.
- [ ] Odtworzyć pozostałe robocze float i tworzenie kombinacji int16.
- [ ] Potwierdzić edycję w pełnym GUI — odczyt gry ostatnio timeout;
  sam panel CrossOver i Computer Use działają.
- [ ] Przechwycić wejścia, x87 i PRNG podczas rzeczywistego meczu.

Wyniki powyżej mają zero różnic w zapisanych korpusach; nie oznaczają
ukończenia całego odświeżania atrybutów ani walidacji pełnego meczu.

2026-10-15: **Całkowita korekta przed tworzeniem +0x3B przeniesiona**:
0x006EC3F0..0x006EC4CC, port `refresh_adjustment`.
8 388 608 porównań, zero różnic ([raport](experiments/refresh-adjustment-result.json)).
Potwierdzono dzielenie w stronę zera, zawijanie sumy int8 przed clampem
oraz specjalny zakres tylko dla maski równej dokładnie 1.
[Opis i zależności](functions/refresh-inputs.md).
- [x] Odtworzyć całkowitą korektę z pól +0x33/+0x31 i trzech bajtów staff.
- [ ] Odtworzyć dalsze float od 0x006EC4CD i wszystkie zapisy +0x3B.
- [ ] Odtworzyć tworzenie lokalnego modyfikatora +0x14.
Cały wcześniejszy punkt wyliczenia +0x3B i modyfikatora pozostaje otwarty.

2026-10-15: **Kontekstowy float stos+0x1C przeniesiony**:
0x006EC4CD..0x006EC646, port `refresh_context_float`.
221 184 porównań float32, zero różnic dla x87 24/53/64
([raport](experiments/refresh-float-result.json)). Potwierdzono gałęzie
8/10, wybór dzielnika, próg 12/13, skalowanie wyłącznie maski równej 1
oraz pomijanie obliczeń dla zerowego signed bajtu wejściowego.
Szczegóły: [wejścia odświeżania](functions/refresh-inputs.md).
- [x] Odtworzyć kontekstowy float od 0x006EC4CD.
- [ ] Odtworzyć wszystkie zapisy +0x3B od 0x006EC647.
- [ ] Odtworzyć tworzenie lokalnego modyfikatora +0x14.
Wcześniejszy float +0x18 pozostaje wejściem nowego portu;
całe odświeżanie 0x006EC010 nadal nie jest zakończone.

2026-10-15: **Arytmetyka wszystkich zapisów +0x3B przeniesiona
w trzech oddzielnych blokach**: obie inicjalizacje, korekta i końcowe
ograniczenia/przeskalowanie. 22 020 096 porównań int16, zero różnic
przy x87 24/53/64 ([raport](experiments/refresh-common-result.json)).
Zachowano zawijanie słowa, kolejność limitów i oryginalny __ftol.
- [x] Odtworzyć arytmetykę zapisów +0x3B od 0x006EC647.
- [ ] Odtworzyć helper 0x0053CE90 i tworzenie lokalnego modyfikatora
  +0x14 pomiędzy zapisami.
- [ ] Połączyć bloki ze wszystkimi zmianami modyfikatora i porównać
  całą ścieżkę, bez pomijania wywołań pomiędzy blokami.
Zakres i domeny: [wejścia odświeżania](functions/refresh-inputs.md).
Nie jest to jeszcze pełne odświeżanie 0x006EC010 ani ślad meczu.

2026-10-15: **Helper powiązania i pierwsze utworzenie modyfikatora
połączone z inicjalizacją +0x3B**. Oryginalny nieprzerwany przedział
0x006EC647..0x006EC858: 98 304 scenariusze, 294 912 porównań pól,
zero różnic ([raport](experiments/refresh-modifier-result.json)).
Porównano helper, +0x3B i bity float32 dla x87 24/53/64.
- [x] Port bezpośredniego lookupu helpera 0x0053CE90/0x004CF5F0
  oraz fallbacku bez aliasu (club+0x53=NULL).
- [x] Port pierwszego tworzenia lokalnego modyfikatora +0x14
  i porównanie połączonego przedziału z inicjalizacją.
- [ ] Ogólne rozwiązywanie aliasów klubu przez 0x00540A50;
  port lookupu jawnie odrzuca nieznany wynik resolvera.
- [ ] Późniejsze zmiany modyfikatora 0x006EC859..0x006EC9C5.
- [ ] Połączenie pełnej ścieżki ze sprawdzonym finałem +0x3B.
Szczegóły i zakres: [wejścia odświeżania](functions/refresh-inputs.md).

2026-10-15: **Późniejsze zmiany modyfikatora i finał +0x3B połączone**.
Nieprzerwany oryginalny zakres 0x006EC647..0x006ECA83:
1 179 648 scenariuszy, 3 538 944 porównania pól, zero różnic
([raport](experiments/refresh-section-result.json)).
Wykonano rzeczywiste helpery i wszystkie bloki między inicjalizacją
a finałem +0x3B; wcześniejsze floaty i korekta są jawnymi wejściami.
Opis zawijania int16 i nieosiągalnych dodatnich progów residual:
[wejścia odświeżania](functions/refresh-inputs.md).

## Aktualne TODO tej sesji — po zintegrowanym +0x3B

- [x] Callback wklejania, Undo, akcje kopiowania i trwały schowek.
- [x] Połączenie masek obu drużyn i flag slotów z karą pozycyjną.
- [x] Robocze Decisions i Handling w opisanej domenie liczbowej.
- [x] Korekta całkowita i kontekstowy float poprzedzające +0x3B.
- [x] Inicjalizacja, korekta, pierwsze i późniejsze zmiany modyfikatora
  oraz finał +0x3B — jeden nieprzerwany test oryginału.
- [ ] Odtworzyć generator wcześniejszego float stos+0x18
  i połączyć go z już sprawdzonym kontekstowym float stos+0x1C.
- [ ] Odtworzyć ogólne aliasy klubu w 0x00540A50;
  obecny port wymaga znanego wyniku resolvera w fallbacku.
- [ ] Odtworzyć pozostałe robocze atrybuty i tworzenie kombinacji int16.
- [ ] Połączyć i zweryfikować pełne odświeżanie 0x006EC010.
- [ ] Pełne GUI: potwierdzić edycję taktyki — ostatni odczyt gry timeout;
  panel CrossOver i Computer Use działały.
- [ ] Przechwycić wejścia, x87 i kolejność PRNG podczas rzeczywistego meczu.

Wszystkie ukończone punkty mają zero różnic w zapisanych korpusach;
nie jest to deklaracja zgodności całej funkcji ani pełnego meczu.

2026-10-15: na prośbę użytkownika kontynuować kolejne wykonalne punkty
bez ponaglania i przypominać aktualne TODO po każdych trzech zakończonych
etapach. Przy szerokim punkcie rozdzielać rzeczywiste, nazwane zależności;
nie oznaczać całego punktu jako gotowego po częściowej walidacji.

Zakończona seria trzech zależności generatora +0x18:
1. [x] Helper różnicy dat 0x0054CDB0: 3 014 656 porównań, zero różnic.
2. [x] Helper źródłowy 0x006EBD70 z rzeczywistym lookupem i datami:
   86 016 scenariuszy / 172 032 porównania, zero różnic.
3. [x] Numeryczny generator +0x18 (wiek/staż/drużyna) i połączenie
   z kontekstowym +0x1C: 1 376 256 scenariuszy / 6 881 280 porównań,
   zero różnic, również dla znaku zera. Regresja kontekstowego float
   221 184 porównania, zero różnic.
Szczegóły i granice: [generator źródłowy](functions/refresh-source.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po serii generatora

- [x] Kopiowanie/wklejanie, Undo, schowek i połączenie masek z karą.
- [x] Decisions i Handling oraz ścieżka +0x3B/modyfikatora.
- [x] Daty, helper źródłowy i numeryczne tworzenie +0x18/+0x1C.
- [ ] Wybór zawodnika źródłowego 0x00897590 i pełne połączenie początku
  odświeżania — nadal zależność generatora, nie ukończony cały początek.
- [ ] Właściwe tworzenie lokalnych +0x24/+0x28 i pozostałych roboczych
  atrybutów oraz kombinacji int16.
- [ ] Ogólne aliasy klubu 0x00540A50.
- [ ] Pełna integracja i porównanie 0x006EC010.
- [ ] Walidacja edycji taktyki w GUI (ostatnio timeout gry).
- [ ] Dane meczu, rzeczywisty x87 i kolejność PRNG.

2026-10-15: kolejna seria trzech etapów zakończona:
1. [x] Selekcja źródła 0x00897590 i mapowanie wiersza:
   67 200 scenariuszy / 134 400 porównań, zero różnic.
2. [x] Rzeczywisty wybór osadzonego zawodnika oraz lokale +0x24/+0x28:
   98 304 scenariusze / 491 520 porównań, zero różnic.
3. [x] Cały początek od wejścia 0x006EC010 do 0x006ECA83:
   98 304 scenariusze / 786 432 porównania, zero różnic. Porównano
   selekcję, helper źródłowy, pięć floatów i finał +0x3B; oryginał
   wykonał własny prolog i wszystkie helpery wewnątrz tego zakresu.
Opis, raporty i ograniczenia: [selekcja źródła](functions/source-selection.md).
Pierwszą próbę wrappera z pominiętą inicjalizacją lokalnego pola odrzucono;
końcowy raport pochodzi z wykonania od rzeczywistego wejścia funkcji.
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po połączeniu początku odświeżania

- [x] Selekcja źródła dla sprawdzonych ścieżek bez rodziców/ogólnych aliasów.
- [x] Początek 0x006EC010..0x006ECA83: generator, lokale i +0x3B.
- [x] Wcześniejsze porty schowka, masek/kary oraz Decisions/Handling.
- [ ] Pozostałe robocze atrybuty i tworzenie kombinacji int16.
- [ ] Ogólne aliasy klubu 0x00540A50 i przechodzenie po rodzicach
  w 0x00600A50, wykraczające poza obsługiwane ścieżki selekcji.
- [ ] Cała funkcja odświeżania 0x006EC010 i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność losowań PRNG.

2026-10-15: kolejny etap atrybutów roboczych:
1. [x] Baza +0x7D, 0x006ECA84..0x006ECADC: signed wiek >36,
   modyfikator zapisany w binary64, wynik binary32. 215 040 porównań,
   zero różnic dla x87 24/53/64. Dalsze korekty pola nadal otwarte.
   Szczegóły: [baza +0x7D](functions/working-base.md).
Licznik do kolejnego przypomnienia TODO: 1 z 3 nowych etapów.
Następny zakres: korekty klubu i masek +0x7D od 0x006ECADD.

2026-10-15: zakończono dwa następne etapy serii atrybutów roboczych:
2. [x] Cały helper 0x00544410 z oryginalną konwersją 0x00945640:
   1 376 256 porównań, zero różnic dla x87 24/53/64.
3. [x] Korekty i skala +0x7D, 0x006ECB0C..0x006ECBC9, z rzeczywistym
   helperem i czytnikami masek: 319 488 porównań bitowych, zero różnic.
   Wynik resolvera sterowania klubem jest wejściem; wywołanie resolvera
   w 0x006ECADD..0x006ECB0B i ciągłe połączenie z bazą nadal otwarte.
Szczegóły: [helper i finał +0x7D](functions/working-finish.md).
Próba z przepełnieniem signed i128 podczas kwadratu mantysy 64-bitowej
została odrzucona; oba raporty końcowe wykonano po poprawce ws_square.
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po serii pola +0x7D

- [x] Selekcja źródła w sprawdzonych ścieżkach i początek do 0x006ECA83.
- [x] Baza +0x7D oraz helper managera i numeryczny finał tego pola.
- [ ] Resolver sterowania klubem przed finałem +0x7D i ciągłe połączenie
  z początkiem funkcji. Następnie pozostałe pola od +0x8D i kombinacje int16.
- [ ] Ogólne aliasy klubu 0x00540A50 i pozostałe ścieżki rodziców 0x00600A50.
- [ ] Cała funkcja odświeżania 0x006EC010 i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: zakończona seria trzech etapów integracji +0x7D:
1. [x] Resolver 0x00600A50(club,0,1,NULL,0), w obsługiwanych ścieżkach
   bez rodziców, z rzeczywistymi stanami sesji: 1184 porównania, zero różnic.
2. [x] Ciągły zakres 0x006ECA84..0x006ECBC9, oryginalny resolver,
   helper managera i maski: 196 608 scenariuszy / 393 216 porównań,
   zero różnic. Porównana także oryginalna lokalna flaga common>150.
3. [x] Cały początek 0x006EC010..0x006ECBC9: 98 304 scenariusze /
   983 040 porównań, zero różnic. Obejmuje selekcję do przemapowanych
   wierszy dla managerów, lokale, common, +0x7D i flagę high.
Szczegóły i ograniczenia: [ciągły początek do +0x7D](functions/refresh-through-7d.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po pełnym połączeniu +0x7D

- [x] Początek 0x006EC010..0x006ECBC9, w tym +0x7D i resolver w
  obsługiwanych ścieżkach; wcześniejsze schowki, maski i kara bez zmian.
- [ ] Pozostałe atrybuty robocze od +0x8D (następny zakres 0x006ECBCA)
  i późniejsze kombinacje int16.
- [ ] Ogólne aliasy 0x00540A50, przechodzenie po rodzicach i pozostałe
  warianty 0x00600A50. Nie oznaczamy całego resolvera jako gotowego.
- [ ] Cała funkcja odświeżania 0x006EC010 i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność losowań PRNG.

2026-10-15: kolejna seria trzech etapów +0x8D:
1. [x] Baza 0x006ECBCA..0x006ECC06: 43 008 porównań bitowych,
   zero różnic dla x87 24/53/64.
2. [x] Pełny skaner taktyki 0x005B8DC0 z getterem i wybór przeciwnej
   drużyny w 0x006D5B20: 5 767 168 porównań, zero różnic.
3. [x] Ciągły początek 0x006EC010..0x006ECCB5, do korekty masek
   i dolnego ograniczenia +0x8D: 98 304 scenariusze / 1 081 344 porównania,
   zero różnic. Nieliniowy krok od 0x006ECCB6 nadal NIE jest portowany.
   20 550 rekordów tego korpusu wymaga dalszego nieliniowego kroku.
Szczegóły: [baza i maski +0x8D](functions/working-8d-masks.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po bazie i maskach +0x8D

- [x] Początek 0x006EC010..0x006ECCB5 w sprawdzanych domenach.
- [ ] Nieliniowy finał +0x8D od 0x006ECCB6, w tym oryginalny helper
  potęgowania 0x00945FF0 (następny etap); potem pozostałe pola i int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: przygotowano dodatkową zależność nieliniowego finału +0x8D:
- [x] Referencyjny oracle pełnego oryginału 0x006ECCB6..0x006ECCEF,
  z rzeczywistym helperem potęgowania: 393 216 wykonań. Potwierdzono
  196 608 ścieżek bez zmiany dla high=0 i zachowanie control word.
- Dla 65 536 wejść z high=1 tryb 24-bitowy różni się od 53/64 w 3071
  wynikach float32. W tym korpusie tryby 53 i 64 mają te same wyniki.
- [ ] Port nieliniowego kroku nadal otwarty: FYL2X/F2XM1 i pośrednie
  zaokrąglenia nie zostały zastąpione niezweryfikowanym hostowym pow.
Opis i granice: [oryginalny helper potęgowania](functions/working-8d-power.md).
Licznik do kolejnego przypomnienia TODO: 1 z 3 nowych etapów
(ukończona referencja oryginału, nie ukończony port).

2026-10-15: zamknięto serię nieliniowego finału +0x8D w opisanej domenie:
1. [x] Referencja oryginalnego pow przygotowana wcześniej (393 216 wykonań).
2. [x] Deterministyczny port Q96 z jawnymi zaokrągleniami x87 24/53/64:
   6 475 866 porównań końcowego float32, zero różnic. Bez hostowego log/pow.
   Przybliżenie transcendentalne nie jest dowodem zgodności wewnętrznych
   80-bitowych wyników ani wszystkich wejść/sprzętów.
3. [x] Ciągły 0x006EC010..0x006ECCEF, razem z rzeczywistym CRT pow:
   98 304 scenariusze / 1 081 344 porównania, zero różnic.
   20 550 rekordów korpusu przechodzi przez nieliniowy krok.
Szczegóły i granice: [finał +0x8D](functions/working-8d-power.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po nieliniowym finale +0x8D

- [x] Ciągły początek 0x006EC010..0x006ECCEF, końcowe +0x7D i +0x8D
  w sprawdzanych domenach, z oryginalnymi helperami w oracle.
- [ ] Przedłużenie ciągłego odświeżania od 0x006ECCF0 przez Decisions
  (+0x91; wcześniejszy samodzielny port istnieje), kolejne pola i int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: zakończona seria trzech etapów Decisions / +0x95:
1. [x] Rozszerzony kontrakt modyfikatora float32 dla Decisions i Handling,
   bez zmiany starego API 2^-16: 1 769 472 porównania obu oryginalnych
   fragmentów, zero różnic, x87 24/53/64.
2. [x] Całe +0x95 (0x006ECD32..0x006ECDC9), w tym skalowanie modyfikatora
   przez binary64(0.35), maska i dolne ograniczenie: 294 912 porównań,
   zero różnic.
3. [x] Ciągły 0x006EC010..0x006ECDC9: 98 304 scenariusze /
   1 277 952 porównania, zero różnic. Wprowadzona maska 0x8AC uruchamia
   nową korektę w 24 576 przypadkach; porównano wszystkie wcześniejsze pola.
Szczegóły: [Decisions i +0x95](functions/working-decisions-95.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po Decisions i +0x95

- [x] Ciągły początek do 0x006ECDC9: wcześniejsze generatory, +0x7D,
  +0x8D, Decisions +0x91 i całe +0x95 w sprawdzanych domenach.
- [ ] Pole +0x99 od 0x006ECDCA, ciągła integracja Handling i pozostałe
  pola robocze oraz kombinacje int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: zamknięto serię trzech etapów +0x99:
1. [x] Baza i uporządkowane maski 0x006ECDCA..0x006ECEA9:
   294 912 porównań, zero różnic (x87 24/53/64).
2. [x] Cały finał +0x99 z rzeczywistą klasyfikacją object+0xF9 i CRT pow:
   2 359 296 porównań, zero różnic. W 129 933 grupach przełączenie
   klasyfikatora pomija rzeczywiście zmieniające wynik potęgowanie.
3. [x] Ciągły 0x006EC010..0x006ECEF6: 98 304 scenariusze /
   1 376 256 porównań, zero różnic; porównano wszystkie 14 wyników.
Szczegóły: [pełne +0x99](functions/working-99.md).
Licznik do kolejnego przypomnienia TODO: 0 z 3 nowych etapów.

## Aktualne TODO po pełnym +0x99

- [x] Ciągły początek do 0x006ECEF6, razem z końcowymi +0x7D/+0x8D,
  Decisions, +0x95 i pełnym +0x99 w sprawdzanych domenach.
- [ ] Ciągła integracja Handling od 0x006ECEF7 (uwaga: nadpisuje dawny
  kontekstowy local+0x1C przez common binary64), potem +0xA9 i dalsze
  pola robocze oraz kombinacje int16.
- [ ] Ogólne aliasy klubów, rodzice i pozostałe warianty resolvera.
- [ ] Cała funkcja odświeżania i pełna integracja z karą.
- [ ] Walidacja GUI edytora — ostatnio timeout gry.
- [ ] Rzeczywisty mecz: wejścia, x87 i kolejność PRNG.

2026-10-15: Handling (+0xA5) połączony z ciągłym 0x006EC010..0x006ECF3E:
98 304 scenariusze / 1 474 560 porównań, zero różnic. Diagnostyczny trampoline
zachowuje dawny kontekst local+0x1C przed jego nadpisaniem; wykonuje następnie
przeniesione oryginalne FSTP/MOV bez zmiany rejestrów, flag ani stosu x87.
Aktualna checklista: 6/34, następne Heading +0xA9.
Licznik do kolejnego przypomnienia TODO: 1 z 3 ukończonych pól.

2026-10-15: Heading (+0xA9) połączony do 0x006ECFAD:
393 216 osobnych porównań finału nieliniowego (próg 18, binary64 1.2)
oraz 98 304 scenariusze / 1 572 864 porównania ciągłego przebiegu,
zero różnic. Model Q96 zachowuje ograniczenia opisane przy +0x8D.
Aktualna checklista: 7/34, następne LongShots +0xB1.
Licznik do kolejnego przypomnienia TODO: 2 z 3 ukończonych pól.

2026-10-15: LongShots (+0xB1) połączony do 0x006ECFE2:
98 304 scenariusze / 1 671 168 porównań, zero różnic. Arytmetyka używa
sprawdzonego working_attribute_float z rzeczywistym wspólnym modyfikatorem.
Aktualna checklista: 8/34, następne +0xB5. Zakończono trzy pola:
Handling +0xA5, Heading +0xA9, LongShots +0xB1.
Licznik do kolejnego przypomnienia TODO: 0 z 3 ukończonych pól.

2026-10-15: +0xB5 połączone do 0x006ED086:
491 520 porównań oryginalnej krzywej oraz 98 304 scenariusze /
1 769 472 porównania ciągłego przebiegu, zero różnic. Zachowano poszerzony
binary32(2.2) = 2.200000047683716, pierwszy wynik binary32 i opcjonalną
potęgę binary64(1.2) ponad progiem 16. Zakres drugiego kroku rozszerzono
w osobnym helperze, bez zmiany wcześniej zweryfikowanego API Heading.
Aktualna checklista: 9/34, następne +0xB9.
Licznik do kolejnego przypomnienia TODO: 1 z 3 ukończonych pól.

2026-10-15: +0xB9 połączone do 0x006ED3E4:
98 304 scenariusze / 1 867 776 porównań, zero różnic. Nowy skaner
0x005B8960 i wybór własnej taktyki: 5 767 168 osobnych porównań, zero różnic.
Korpus poszerzono o maskę 0x898 i przesunięcie zależne od wariantu, by objąć
obie ścieżki player+0x12 oraz wszystkie gałęzie skalowania pozycyjnego.
Odrzucono próbę z błędnym odczytaniem ESP+0x24 przy dwóch wypchniętych
argumentach: rzeczywistym celem zapisu jest local+0x1C. Stary local24
jest tylko zachowywany i dopuszcza małe skończone reszty dla p=64.
Nowa diagnostyka zachowuje wszystkie pięć prefixowych lokalnych wartości
przed Handling; oryginalne FSTP/MOV nadal wykonują się po przechwyceniu.
Aktualna checklista: 10/34, następne +0xBD.
Licznik do kolejnego przypomnienia TODO: 2 z 3 ukończonych pól.

2026-10-15: +0xBD połączone do 0x006ED426: 98 304 scenariusze /
1 966 080 porównań, zero różnic. W oryginale wspólna wartość pozostaje
na stosie x87 do następnego pola; jedynie syntetyczny koniec testu ją usuwa.
Checklista 11/34. Zamknięto trójkę B5, B9, BD; przypomniano TODO.

2026-10-15: +0xC5 połączone do 0x006ED529: 98 304 scenariusze /
2 064 384 porównania, zero różnic. Uwzględniono binary64 1.0125 dla
maski taktyki przeciwnika, klamrowanie rozszerzonego wyniku i próg 18
z wykładnikiem 1.25. Checklista 12/34; licznik przypomnienia 1/3.

2026-10-15: +0xC9 połączone do 0x006ED56B: 98 304 scenariusze /
2 162 688 porównań, zero różnic. Modyfikator *0.5 zapisany jako binary64,
FST binary32 i porównanie zera przed zdjęciem rozszerzonego wyniku x87.
Checklista 13/34; licznik przypomnienia 2/3. Następne +0xCD.

2026-10-15: +0xCD połączone do 0x006ED926: 98 304 scenariusze /
2 260 992 porównania, zero różnic. Uwzględniono zależność od local18 z B9,
reputację, dystans pozycyjny i wpływ menedżera. Oryginalna ścieżka CRT dla
ujemnej podstawy wykonuje się po relokacji danych NaN/status/errno w prywatnym
obrazie testowym; instrukcje obsługi błędu nie są zastąpione atrapą.
Checklista 14/34; zamknięto C5, C9, CD i przypomniano TODO.

2026-10-15: +0xD1, +0xDD, +0xE9 sprawdzone kolejno w ciągłym przebiegu:
- D1: 98 304 scenariusze / 2 359 296 porównań, zero różnic.
- DD: 98 304 scenariusze / 2 457 600 porównań, zero różnic.
- E9: 98 304 scenariusze / 2 555 904 porównania, zero różnic.
Korpus rozszerzono o wieki 37,38,39,40 dla granic mnożników D1.
D1 używa .8 powyżej39 i .9 powyżej37; DD odejmuje zapisany binary64
modyfikator*.67; E9 zużywa wspólne ze stosu x87 bez odejmowania modyfikatora.
Granica 0x006EDA07, checklista 17/34, następne F1 od 0x006EDA08.
Zamknięto trójkę D1, DD, E9; licznik przypomnienia 0/3.
Szczegóły i ograniczenia: [B9–E9](functions/refresh-b9-through-e9.md).

2026-10-15: +0xF1 połączone do 0x006EDB27: 98 304 scenariusze /
2 654 208 porównań bez różnic. Korpus obejmuje ability79/80/124/125.
Gałąź skill43>10 i ability>=125 zachowuje local28 z D1; własna taktyka
mnoży rozszerzony wynik bez pośredniego FST. Próg17, wykładnik binary64(1.2).
Checklista18/34; licznik przypomnienia1/3.

2026-10-15: +0x71 połączone do 0x006EDBD0: 98 304 scenariusze /
2 752 512 porównań bez różnic. Uwzględniono tryby meczu0/1/8/32,
sumę player44+player3D zawijaną do i8, ograniczenia player1B,
stałą binary64(2/3), poszerzone binary32(.2), próg12 i potęgę1.25.
Checklista19/34; licznik przypomnienia2/3; następne79.

2026-10-15: +0x79, +0x75, +0x81, +0x85, +0x89, +0x9D i +0xA1
kolejno zweryfikowane w ciągłym przebiegu: po 98 304 scenariusze, odpowiednio
2 850 816 / 2 949 120 / 3 047 424 / 3 145 728 / 3 244 032 /
3 342 336 / 3 440 640 porównań, wszystkie bez różnic.
79 stosuje mnożnik wieku przed *.5 bez pośredniego FST; 75 nie dodaje .2.
81/85/89 dodają poszerzone binary32(.2). 9D zachowuje pierwotną precyzję
mnożenia wieku i odejmuje modifier*binary32(.1); A1 używa stałej
binary64 o bitach3FE2492492492492. Checklist26/34, następneAD.
Przypomnienia TODO wykonane przy20/34 i23/34, przy26/34 zamknięto89/9D/A1.

2026-10-15: +0xAD i +0xC1 sprawdzone: po98 304 scenariusze,
3 538 944 i3 637 248 porównań, zero różnic. AD używa oryginalnej
stałej binary32 bits3D088889; C1 zachowuje porządek signed porównań
sumy i8 oraz oryginalne granice zapisów/potęgowania. Checklista28/34.
Szczegóły dalszego odcinka: [F1–F5](functions/refresh-f1-through-f5.md).

2026-10-15: +0xD9 i +0xD5 sprawdzone w ciągłym przebiegu:
po98 304 scenariusze, 3 735 552 i3 833 856 porównań bez różnic.
D9 korzysta z tego samego player3D co suma dla71/C1; D5 sprawdza
rzeczywistą tożsamość wskaźników rozgrywek i kategorie4/5/8/9/12/-1.
Checklista30/34, następneE1; trójkaAD/C1/D9 zamknięta i przypomniano TODO.
Kompilację przyspieszono po rozpoznaniu rekurencyjnej analizy wyrównania
zagnieżdżonych wyników: nowe wewnętrzne snapshoty odF1 mają struct #packed.
Nie są strukturami pamięci gry ani zewnętrznym ABI. Wszystkie dotknięte
porównania odF1 doD5 ponowiono, zero różnic i aktualne odciski źródeł.

2026-10-15: E1/E5/ED sprawdzone: po98 304 scenariusze,
3 932 160 / 4 030 464 / 4 128 768 porównań bez różnic.
E1 iED konwertują signed bajty bez dodatkowych mnożników; E5 zachowuje
osobne limity trybów1/8/32, w tym wyjątek20->19 dla trybu1.
Checklista33/34, następneF5. Zamknięto trójkęD5/E1/E5 i przypomniano TODO.

2026-10-15: F5 sprawdzone do0x006EE238: 98 304 scenariusze /
5 308 416 porównań, zero różnic; powtórzono po finalnym ograniczeniu
zakresu local24. Obejmuje wszystkie34 tworzone pola oraz ponowne porównanie
11 wartości po dwóch blokach wspólnych korekt. Korpus F5 dodaje wszystkie
granice wieku i parzyste/nieparzyste sumy i8. Liczniki gałęzi i odciski
źródeł są wrefresh-through-f5-result.json. F5 jest bezwarunkowo tworzone
dopiero przy006EE231; wcześniejszy warunkowy zapis006EE071 zostaje nadpisany.
API skończone wyklucza staff5B=-20/-21 (mianownik0) oraz niezerowy
abs(local24)<2^-64. Nie oznacza to gotowej funkcji ani walidacji meczu.
**Checklista tworzenia pól zamknięta:34/34.** Następny etap:
0x006EE239..0x006EECA9, następnie63 int16, aliasy i pełna integracja/GUI/mecz.

2026-10-15: trzy kolejne bloki korekt do0x006EE45A sprawdzone:
589 824 scenariusze /23 003 136 porównań fragmentu, zero różnic;
86 016 rzeczywistych losowań i28 896 zawinięć PRNG, zgodny wynik ipełny stan.
Ciągły przebieg od0x006EC010:98 304 scenariusze /9 142 272 porównania,
zero różnic. Obejmuje unsigned database0A>8, signed staff5B<15,
wyjście staffID>=limit, flagę40000 iwarunkowe bounded(50), signed progi
link44=-25/-75, other44=15, staff5B=10, other0B=3750 oraz club80+250.
Zamknięto trzy punkty; przypomniano TODO. Następny zakres:006EE45B..006EECA9.

2026-10-15: kolejne trzy bloki masek17/2088/38DA00 sprawdzone do006EE502:
4 423 680 porównań oryginalnego fragmentu, zero różnic; wszystkie32 pojedyncze
bity, osiem kombinacji, wszystkie256 wartości signed staff5B, progi4250/4251.
Ciągły przebieg:98 304 scenariusze /9 240 576 porównań bez różnic, razem
z wcześniejszymi wartościami i stanem PRNG. Zapis snapshotu przed flagami
zachowuje oryginalny TEST oraz równoważne kierunki JZ/fallthrough.
Zamknięto drugą trójkę i przypomniano TODO. Osiem bloków korekt jest gotowych;
34/34 tworzone pola pozostają sprawdzone. Następny zakres:006EE503..006EECA9.
Nowe API korekt ogranicza wartości do zera lub2^-120<=abs(value)<=2^120,
aby zachować zapas do przepełnienia i nie przeładowywać subnormalnych wyników.
Oba wcześniejsze raporty tej serii ponowiono po finalizacji tego kontraktu.

2026-10-15: trzy następne punkty zakończone do0x006EE744.
Osobno dwie korekty trait:393 216 scenariuszy /16 515 072 porównania,
zero różnic;290 112 losowań,4 800 ścieżek bez losowania,48 192 przypadki
dwóch losowań i71 328 zawinięć. Zachowano kolejność20000->40 oraz
różne granice20/25, signed progi4/5,5/6,9/10 i5250/5251.
Ciągły przebieg:98 304 scenariusze /13 467 648 porównań bez różnic.
Obejmuje21 840 nowych losowań,7 200 przypadków dwóch nowych pobrań,
5 520 sekwencji50+20+25,5 400 zawinięć po wcześniejszym punkcie oraz
24 576 rzeczywistych wyjść record40=0. Bajty1/128/255 kontynuują.
Odrzucono wcześniejszą próbę fixture z record40 zmienionym bez aktualizacji
home alternate/row:różnica PC24 profile2 pattern1 raw1 w pierwszym local.
record40 wpływa również na006EC06D/006EC108; po powiązaniu wyboru źródła
oba odczyty oryginalnego selektora oraz cały dalszy ciąg są zgodne.
Snapshot przed trait zachowuje poprzednie wartości i PRNG, wykonuje oryginalne
MOV-y oraz zapisuje high przed możliwym wcześniejszym wyjściem.
Zaktualizowano raporty z odciskami źródeł; przypomniano TODO po trzech punktach.
Następny zakres:006EE745..006EECA9. Tworzenie34/34 pozostaje sprawdzone.

## Relacje — funkcje porównujące wskaźniki

Zamknięto osobną bramkę czterech funkcji `0x00547D60`, `0x00547D30`,
`0x00547810`, `0x00547840`. Port zachowuje tożsamość wskaźnika i warunki null.
Walidacja: 98 304 konfiguracje, 393 216 porównań, zero różnic.
Dwa różne obiekty z identycznym ID pozostają różne; wszystkie 4096 masek
trafień w 12 miejscach, duplikaty, puste miejsca i puste argumenty są sprawdzone.
Szczegóły: [funkcje relacji](functions/refresh-relation-helpers.md).

Granica ciągłego przebiegu pozostaje `0x006EE744`; implementacja korekt
od `0x006EE745` jest następnym krokiem. Licznik przypomnienia TODO: 1 z 3.

## Relacje — cztery bloki korekt i integracja

Zamknięto dwie kolejne bramki: izolowany port czterech bloków klub/menedżer
oraz ich połączenie z pełnym dotychczasowym odświeżaniem.
Izolowany test: 98 304 przypadki / 3 342 336 porównań / zero różnic.
Ciągły przebieg: 98 304 przypadki / 16 809 984 porównania / zero różnic.
Granica przesunięta do `0x006EEA75`; 15 bloków korekt/warunków sprawdzonych.
Przypomniano aktualne TODO po trzech bramkach razem z funkcjami pomocniczymi.
Licznik do następnego przypomnienia: 0 z 3.
Szczegóły: [korekty relacji](functions/refresh-relation-corrections.md).

## Koniec funkcji odświeżania floatów — trzy kolejne bramki

1. Relacja z wybranym zawodnikiem: ciągły test do `006EEBD9`,
   98 304 przypadki / 20 250 624 porównania / zero różnic. Wybrany slot
   porównany z wartością AL z oryginalnego wywołania selektora.
2. Izolowane końcowe korekty `+E1`: 221 184 przypadki /
   7 520 256 porównań / zero różnic, osobne punkty końcowe obu gałęzi.
3. Pełny przebieg do oryginalnego RET `006EECA9`: 98 304 przypadki /
   23 986 176 porównań / zero różnic. Porównane wszystkie wcześniejsze
   punkty, 34 końcowe floaty, PRNG oraz faktyczny zapamiętany link i jego
   trzy signed int32. Żadnego zastępowania końcowego epilogu.

Aktualny TODO: wejścia 63 int16; aliasy/rodzice i warianty resolvera;
pełne połączenie z karą pozycyjną; GUI edytora; rzeczywiste wejścia, x87 i PRNG.
Przypomniano TODO po trzech bramkach. Licznik następnego przypomnienia: 0 z 3.
Szczegóły i ograniczenia: [pełne odświeżanie](functions/refresh-complete.md).

## Pierwsze sześć wejść int16 — trzy bramki

1. `006EECBE..006EECE9`: bajt pomocniczy BL; wszystkie 256 signed wejść
   przy x87 PC24/53/64, 768 porównań bez różnic.
2. `006EF840..006EFA24`: tworzenie `+11A,+11C,+11E,+120,+122,+124`;
   98 304 przypadki / 589 824 porównania / zero różnic.
3. Połączenie pełnego odświeżania floatów, bajtu pomocniczego, sześciu wejść
   oraz pierwszych sześciu wpisów oryginalnego dispatchera:
   98 304 przypadki / 25 362 432 porównania / zero różnic.
   Kara jest jawnie wstrzyknięta po tworzeniu wejść. Nie domyka to
   pominiętej części kary ani pomocniczych bajtów wywołującej funkcji.

Tworzenie wejść int16: 6/63 gotowe,57 pozostało. Następny fragment006EFA25.
Aktualne TODO przypomniano po trzech bramkach; licznik przypomnienia0 z3.
Pozostają także aliasy/rodzice, pełne połączenie z wyliczeniem kary,
GUI edytora oraz rzeczywiste wejścia/x87/PRNG meczu.

## Kolejne trzy grupy wejść int16 — stan18/63

Sprawdzono grupy zapisywane do:

1. `+18C,+190,+18E` (`006EFA25..006EFACE`).
2. `+126,+128,+12A` (`006EFACF..006EFB28`).
3. `+12C,+196,+12E,+130,+132,+134` (`006EFB29..006EFC1B`).

Izolowany test trzech kolejnych punktów końcowych:294912 przypadków,
2064384 porównania, zero różnic, PC24/53/64.
Połączenie z pełnym odświeżaniem floatów, pierwszymi sześcioma wejściami
oraz oryginalnym dispatcherem:98304 przypadki,27721728 porównań,zero różnic.
Dispatcher wykonuje63 wpisy, ale dowód tworzenia wejść obejmuje tylko18;
pozostałe45 wartości fixture nie są traktowane jako odtworzony kod gry.
Kara pozostaje jawnym wejściem, wstrzykniętym po tworzeniu wejść.

TODO:45 wejść int16 (następny kod006EFC1C), aliasy/rodzice klubów,
pełne wyliczenie kary i integracja,GUI edytora,rzeczywiste wejścia/x87/PRNG.
Przypomniano TODO po trzech grupach. Licznik przypomnienia:0 z3.
Szczegóły: [kolejne wejścia int16](functions/derived-input-opening.md).

## Domknięcie wszystkich63 wejść int16

Trzy kolejne grupy oryginału:

1. `006EFC1C..006EFEC7`: osiem wejść, stan26/63.
2. `006EFEC8..006F01F0`: siedemnaście wejść, stan43/63.
3. `006F01F1..006F0425`: dwadzieścia wejść, stan63/63.

Test izolowany trzech punktów końcowych:294912 wykonań,7667712 porównań,
zero różnic. Nowa kompozycja `refresh_to_derived_all` wykonuje także pełny
builder wszystkich63 wejść i dispatcher wszystkich63 wyników.
Test integracyjny:98304 przypadki,40108032 porównania,zero różnic,
PC24/53/64. Wszystkie wcześniejsze punkty i PRNG nadal sprawdzane.
Kara jawna; pominięte obliczenia kary, bajtów pomocniczych i006F44A0
nadal wymagają połączenia. Nie jest to jeszcze cała funkcja callera/mecz.

TODO przypomniano po trzech grupach: aliasy/rodzice i resolver;
pełna kara oraz pominięte etapy callera;GUI edytora;realne wejścia/x87/PRNG.
Licznik do następnego przypomnienia0 z3.
Szczegóły: [komplet wejść int16](functions/derived-inputs-complete.md).

## Resolvery klubów — trzy zamknięte bramki

1. `00540A50`:82 uporządkowane pary runtime ID, obie strony, warunki kraju
   i+244, zmiana parametru direction oraz czyszczenie+244 przy błędnym celu.
   39840 przypadków /159360 porównań /zero różnic.
2. `005409B0/0053B3D0`: signed próg afiliacji i indeks rodzica z rekordu
   kraju, trzy rozmiary bazy i trzy liczby klubów dodatkowych.
   4608 przypadków /9216 porównań /zero różnic.
3. `00600A50` z dziedziczonym kontekstem staff, bramkami sesji i przejściem
   do rodzica; połączone `008982B0/00897590`: wiersz i slot źródłowy.
   49152 przypadki /147456 porównań /zero różnic. Dwa poziomy rodziców,
   różne obiekty staff o tym samym ID i signed/progowe flagi sesji.

Razem316032 porównania bez różnic. Te testy nie zastępują wcześniejszego
pełnego korpusu float/int16: nowe API grafu i aliasów wymagają jeszcze
połączenia z lookupem rekordów i pełnym callerem. Oryginalne ścieżki
błędów/logowania oraz cykle nie są wykonywane; model odrzuca błędne migawki.
Dokumentacja: [resolvery klubów](functions/club-resolvers.md).
TODO przypomniano po trzech bramkach; licznik0 z3.

## Integracja resolverów — kolejne trzy bramki

1. Lookup `004CF5F0` i korekta `0053CE90`: pierwszy/drugi rekord,
   priorytet trafień bezpośrednich nad aliasem, alias odwrotny, braki i mutacje flag.
   65536 przypadków /262144 porównania /zero różnic.
2. Pełne odświeżanie oraz63 wejścia i63 wyjścia dispatchera z aliasami
   i różnymi rekordami pierwszym/drugim:98304 przypadki /40108032 porównania,
   zero różnic, PC24/53/64.
3. Ten sam przebieg z grafem rodziców, klubem3/95, dziedziczoną kontrolą
   staff i obiema stronami meczu:98304 przypadki /40108032 porównania,
   zero różnic. Klub95 pozostawia zapamiętany link pusty, przez co oryginał
   pomija zależne korekty i losowania; ten wariant także porównano.

Regresja bazowego pełnego przebiegu:40108032 porównania, zero różnic.
Graf integracyjny obejmuje jedno przejście do rodzica; dwa przejścia pokrywa
osobny test resolvera. Kara pozostaje jawnym wejściem. Nie jest to test meczu.
Raporty: [lookup](experiments/club-link-result.json),
[aliasy](experiments/refresh-with-aliases-result.json),
[graf](experiments/refresh-with-club-graph-result.json).

Aktualne TODO po trzech bramkach:
- [ ] Wyliczenie kary i pominięte etapy `006EECEA..006EF83F`.
- [ ] Integracja późniejszego `006F44A0`.
- [ ] GUI edytora.
- [ ] Rzeczywiste wejścia meczu, x87 i kolejność PRNG.

Licznik przypomnienia TODO:0 z3.

## Cały caller — trzy kolejne bramki

1. Obliczana kara `006EECBE..006EF5D7`, licznik drużyny i dispatcher63 pól:
   98304 przypadki /40206336 porównań /zero różnic.
   Skalowanie korzysta z odświeżonego `+ED`, także0 i wartości ujemnych.
2. Dziesięć bajtów `+10E..+117`, kod `006EF5D8..006EF83F`:
   98304 przypadki /41189376 porównań /zero różnic.
3. `006F44A0..006F45F1`,14 losowań i10 bajtów `+104..+10D`:
   98304 przypadki /45219840 porównań /zero różnic.
   Porównano każdą granicę, wynik i końcowy stan PRNG;274174 wywołania
   z ujemną granicą,936 z zerową,64824 przypadki zawinięcia tabeli.

Cały caller `006EECB0..006F05C7` wykonuje oryginalną karę, pomocnicze
bajty i końcowy helper. Nie wstrzykuje już gotowej kary ani nie pomija helpera.
Dotyczy syntetycznych migawek i PC24/53/64, nearest-even, CRT mode0.
Kontrola zgodności starego API:18874368 przypadków,zero różnic.

Aktualne TODO po trzech bramkach:
- [ ] Walidacja GUI edytora i widocznych etykiet stanów.
- [ ] Rzeczywiste migawki wejść meczu i ich połączenie z portem.
- [ ] Przechwycenie rzeczywistego x87 i śladu kolejności PRNG podczas meczu.

Licznik przypomnienia TODO:0 z3.
Szczegóły: [cały caller](functions/refresh-caller.md).

## Przygotowanie odczytu rzeczywistego kontekstu meczu

Bramki GUI i rzeczywistego meczu nadal otwarte. Aktualna próba probe:
`cm-analysis` zawiera0 procesów `cm0102.exe`. W bieżącej turze brak narzędzi
Komputer; użytkownik potwierdził możliwość ponownego dołączenia pluginu.
Nie uruchamiano gry i nie odświeżano starego raportu startowego.
[Stan gotowości](experiments/runtime-readiness-result.json).

Dodano `tools/runtime_probe/capture_match.py` i `match_snapshot.c`:
wykrywanie kontekstu po czterech wskaźnikach taktyki i samoodwołaniach
pierwszych zawodników obu stron; odczyt50389 bajtów, w tym40 obiektów
zawodników i tablic taktyki. Skan ograniczony do256MiB, odrzucane są
niepełne odczyty, niejednoznaczność i przekroczenie budżetu.

Test narzędzia:15 kontroli. Osobny proces odczytał kontrolowany obiekt
procesu testowego; zapis porównano bajt po bajcie. Sprawdzono także
odrzucanie uszkodzonych wskaźników/stron/slotów i limitu skanowania.
[Test kolektora](experiments/match-capture-self-test.json).
To przygotowanie do migawki meczu; zewnętrzne rekordy staff/player/club
nie są jeszcze zbierane, a odczyty nie są atomowe.

TODO bez zmian:GUI edytora; rzeczywiste wejścia meczu; x87 i ślad PRNG.
Nie zaliczono kolejnej bramki meczu na podstawie testu kolektora.

## Ponowny start i weryfikacja kolektora na działającym procesie

Uruchomiono istniejącą kopię `build/runtime-game/cm0102.exe` w `cm-analysis`,
`-windowed -seed12345 -nonetwork`. Moduł i CWD potwierdzają izolację.
Odczyt4 wątków:każdy x87 `0x027F`, PRNG stabilny między dwoma odczytami.
To obserwacja po starcie; GUI ani mecz nie zostały potwierdzone.

Próba kolektora ujawniła równoważne mapowanie modułu przez dysk `Y:`.
Poprawiono walidację: rozwiązuje mapowania `dosdevices` i porównuje lokalną
ścieżkę EXE, nadal wymagając właściwego CWD. Test8 przypadków:poprawne
aliasy Z/z/Y akceptowane, obcy katalog/dysk, UNC i ścieżka względna odrzucane.
Regresja kolektora:15 kontroli zgodnych, w tym zapis z procesu testowego.

Skan działającej gry:24150072 bajty,0 błędów odczytu,bez przekroczenia
limitu,0 kandydatów kontekstu meczu. Nie zapisano migawki meczu.
[Wynik skanu](experiments/match-scan-result.json).
Narzędzia Komputer nadal nie są udostępnione tej turze. Gra pozostaje
uruchomiona; potrzebny dostęp do GUI, aby przejść dalej.
TODO GUI/rzeczywiste wejścia/x87 i ślad PRNG nadal otwarte.

## GUI dostępne alternatywną drogą — 2026-10-16

Brak pluginu Komputer nie blokuje już odczytu: `CGWindowList` wskazuje okno
CM, a `screencapture -l` zapisuje wyłącznie jego obraz. WinAPI potwierdza
PID/uchwyt/tytuł, ustawia fokus i wysyła rzeczywiste wejście myszy/klawiatury.
Samo `PostMessage` nie zmieniało ekranu; `SendInput` działa. Obraz GDI
BitBlt/WM_PRINTCLIENT był niedostępny, dlatego dowód obrazu pochodzi z macOS.

Utworzono neutralnego menedżera `test manager`, objęto Arsenal i zakończono
konfigurację. Ekran News potwierdza powołanie i datę14 lipca2001.
Pełne teksty przetrwały wpisywanie znak po znaku — wcześniejsza blokada
formularza menedżera jest rozwiązana.

GUI edytora:
- [x] Overview,With Ball iWithout Ball: wybór zakładki i różna geometria.
- [x] Przesunięcie lewego FC w Without Ball: punkt zmienia położenie,
  a nazwa taktyki otrzymuje gwiazdkę.
- [x] Undo przywraca widoczne położenie i usuwa gwiazdkę.
- [ ] Copy/Paste i cofnięcie — skopiowano komórkę Without Ball,
  wysłano przełączenie With Ball i otwarcie Edit; wynik wklejenia jeszcze
  niezweryfikowany. W tym miejscu przerwano na prośbę o commit/push.
- [ ] Reflect i cofnięcie oraz blokada edycji punktu w Overview.

[Raport i hashe lokalnych zrzutów](experiments/tactic-gui-result.json).
To obserwacje wizualne, bez nowej migawki bajtów UI; mapowanie stanów0/1
nadal pochodzi z wcześniejszej analizy instrukcji i testów callbacków.
Aktualne TODO: dokończyć powyższe GUI, rzeczywista migawka i integracja
wejść meczu, przechwycenie x87 i kolejności PRNG podczas meczu.

## Dokończenie trzech przypadków GUI — 2026-10-16

1. Copy komórki Without Ball → Paste With Ball: widoczna geometria odpowiada
   źródłu i pojawia się gwiazdka. Undo odtwarza With Ball i usuwa gwiazdkę.
2. Reflect: po asymetrycznej edycji źródła lewa komórka odbija punkt do prawej.
   Undo odtwarza geometrię celu oraz wybór komórki źródłowej; wcześniejsza
   edycja źródła pozostaje, zgodnie z jednopoziomowym cofnięciem.
3. Overview: kontrolowany drag nie zmienia widocznego punktu. Copy/Copy All/
   Paste/Reflect są niedostępne mimo niepustego schowka.

Komórkę piłki wybiera prawy przycisk myszy. Po testach Cancel i potwierdzenie
odrzuciły wszystkie testowe zmiany. Dowód jest wizualny; brak nowego odczytu
bajtów UI i pełnej równości binarnej. Copy All ma wcześniejszy oracle,
nie zaliczono go jako nowego testu GUI. [Raport](experiments/tactic-gui-result.json).

Commit8483311 wypchnięto na origin/main. Powyższe dopisano już po nim.
TODO przypomniano po trzech przypadkach:
- [ ] Rzeczywista migawka meczu i połączenie wejść z portem.
- [ ] Rzeczywiste x87 i ślad kolejności PRNG podczas meczu.
Licznik przypomnienia:0 z3. Najbliższy sparing:Arsenal–Waterford Utd,
23 lipca2001 (wyjazd). Rozpoczęto Continue Game z14 lipca;
widoczny etap przeliczania Inter-Toto Cup. To nie jest jeszcze mecz Arsenalu.

## Pierwszy rzeczywisty zrzut meczu — 2026-10-16

Wybrano jedenastkę Arsenalu i zatwierdzono wejście do sparingu. Ekran gry
pokazuje Waterford Utd–Arsenal, 23 lipca 2001, minutę 0, wynik 0:0,
przycisk Kick Off Match. Gra pozostaje przed pierwszym gwizdkiem.

Kolektor znalazł dokładnie jeden kontekst, odczytał 115466424 bajty bez
błędów i przekroczenia limitu. Zapisano 50389 bajtów pod adresem 0x94ea190;
dwa kolejne odczyty były identyczne. Audit potwierdził cztery wskaźniki taktyki,
31 obsadzonych rekordów, po 11 unikalnych pozycji startowych każdej strony,
9 pustych miejsc rezerwowych Arsenalu i skończone wartości 34 floatów
każdego obsadzonego rekordu. Zapisano także 63 wartości int16 na rekord.
To kontrola struktury i wyjść, nie porównanie z ponownie obliczonym API.

Próbki x87 przed i po odczycie: 0x027F. Nie ustalają precyzji wewnątrz
callera i nie stanowią śladu PRNG. Pełny replay wymaga rekordów zewnętrznych.
[Dowód GUI](experiments/live-match-gui-result.json),
[zrzut](experiments/live-match-capture-result.json),
[audit](experiments/live-match-audit-result.json). Binarny zrzut i obraz
są lokalne w ignorowanym build/. Następny punkt: kolekcja rekordów zewnętrznych.

## Podstawowe rekordy zewnętrzne — 2026-10-16

Odczytano31 rekordów staff po110 bajtów i31 player po70 bajtów,
rekord spotkania przez+41 oraz oba kluby przez+244:65 rekordów,6808 bajtów.
Każdy rekord odczytano dwukrotnie, a całość ponownie po przejściu wskaźników;
wszystkie wyniki zgodne. Wszystkie40 obiektów inline nadal są identyczne
z wcześniejszym prefiksem. Ekran gry nadal pokazuje Kick Off,0:0,23 lipca.

Nowy kolektor nie modyfikuje pamięci procesu. Kontrolowany test4096 bajtów
przeszedł, niepoprawny adres odrzucono; osiem błędnych planów/procesów
odrzucono bez wyniku. Kompilacja-Wall-Wextra-Werror bez ostrzeżeń.
[Raport rzeczywisty](experiments/live-match-records-result.json),
[test kolektora](experiments/record-collector-self-test.json).
Dane surowe pozostają lokalnie w build/live-match-records.json.

Nie jest to jeszcze pełny replay API:pozostają relacje,menedżerowie,
tablice sesji i strumień PRNG. Zakończono drugi podpunkt od ostatniego
przypomnienia TODO; licznik2/3.

## Relacje i selektor na rzeczywistym meczu — 2026-10-16

Dalsza kolekcja:59 rekordów,2119 bajtów. Obejmuje12 rekordów relacji,
menedżera Arsenalu, stan właściwej sesji, progi baz oraz zwykłe/alternatywne
wiersze obu drużyn i używane identyfikatory staff. Waterford ma pustego
menedżera w tym zrzucie. Poprzednie65 rekordów i40 obiektów inline oraz
wskaźnik meczu i liderzy pozostały identyczne. Wszystkie nowe rekordy
odczytano ponownie po przejściu zależności; zero różnic. Test offline
potwierdza dokładną trasę odczytu i odrzuca6 mutacji wejść.

Wykryto istotną granicę:staff_limit15879 nie określa rozmiaru tablicy.
Wiersz Waterford zawiera wygenerowane rekordy do indeksu15902; odczytane
ID potwierdzają ich istnienie. Kolektor używa niezależnego limitu fizycznych
indeksów oraz kontroli odczytu. Nie zmieniono logiki portu.

Po trzecim zakończonym punkcie przypomniano TODO. Następnie zakończono
pierwszy replay rzeczywistych wejść:oryginalny selektor i Odin zgadzają się
w4 przypadkach /8 porównaniach. Waterford row3751 slot2 w obu wariantach;
Arsenal row517 slot7 albo alternatywny pusty row4279 i fallback slot0.
To wykonanie oryginału w prywatnym PE, bez ingerencji w działającą grę.
Nie jest pełnym replayem odświeżania ani śladem rzeczywistych wywołań.

[Zależności](experiments/live-match-session-result.json),
[test kolektora](experiments/session-collector-checks.json),
[replay selektora](experiments/live-source-selector-result.json).
Pozostają linki i wiersze bazy oraz dopięcie pełnego API; następnie
x87 wewnątrz odświeżania i kolejność PRNG. Licznik po przypomnieniu:1/3.

## Linki i helper źródłowy na rzeczywistych wejściach — 2026-10-16

Kolekcja rozszerzona o196 rekordów /2596 bajtów:12 wierszy bazy po79 bajtów,
12 linków po80 bajtów,82 pary runtime ID aliasów,trzy ID krajów aliasów,
korzenie tablic i bieżącą surową datę.19 zawodników ma ID>=staff_limit
i pomija lookup;pozostałych12 ma bezpośredni link do klubu. Nie trzeba
było odczytywać klubów docelowych aliasów. Każdy nowy odczyt i cała
kolekcja powtórzone; wcześniejsze dane zewnętrzne,sesja i40 obiektów
inline nadal identyczne. To sekwencyjny odczyt,nie atomowa migawka.

Offline:test dokładnego przejścia,odrzucenie2 zbyt dużych indeksów oraz
braku pierwszego linku z pominięciem drugiego. Replay:31 zawodników razy
trzy precyzje PC24/53/64 =93 przypadki,279 porównań,zero różnic.
Oryginalne004CF5F0,0053CE90 i006EBD70 wykonują lookup,korektę i helper
źródłowy wraz z datami w prywatnym PE;wyniki zgodne z Odin. Wskaźniki
i indeksy linków przeniesiono do lokalnych buforów,bez zmiany rekordów.
Ścieżka aliasu odrzucana w tym korpusie;inicjalizacja CRT dat pominięta
zweryfikowaną flagą. Nie jest to jeszcze pełne odświeżanie.

[Zebrane dane](experiments/live-match-links-result.json),
[test kolektora](experiments/link-collector-checks.json),
[replay](experiments/live-refresh-source-result.json).
Po kolejnych trzech punktach przypomniano całe TODO;licznik0/3.
Dalej:pozostałe rekordy kontekstu i adapter pełnego API,pełny replay,
potem x87 wewnątrz odświeżania i kolejność wywołań PRNG.

## Kontekst i podłączenie pełnego API — 2026-10-16

Pobrano122 rekordy /204391 bajtów:rekord rozgrywek,powiązane kluby,kraje
zawodników,specjalne ID,CRT mode oraz stan i całą tablicę PRNG. Rekord
rozgrywek ma ID72 i kategorię1;specjalny globalny ID wynosi31. Tablica
51000 elementów ma oczekiwany hash EXE. Stan obserwowany:CRT1763917602,
index16899,bias26915. Jest stabilny przed/po odczycie. Cały wcześniejszy
prefiks50389 bajtów i wszystkie rekordy pozostały identyczne;nowe rekordy
odczytano ponownie. Offline:6 uszkodzonych stanów/tabel odrzuconych.
To nie jest atomowa migawka ani stan przechwycony na wejściu odświeżania.

Adapter tworzy jawne wartości API dla22 zawodników boiskowych,zachowując
tożsamości wskaźników dla relacji. Nie obejmuje grafu afiliacji ani pełnego
callera dla rezerwowych bez prawidłowego slotu flag. Źródła adaptera
sprawdzono przeciw93 wcześniej wykonanym wynikom oryginalnego helpera.
Pełne refresh_caller wykonało132 niezależne przebiegi:22 zawodników,
PC24/53/64 i oba warianty update_state. Bez odrzuceń;powtórny przebieg
z identycznymi wejściami dał identyczny plik wyników. Zapisano bity34 floatów,
63 wejścia/wyjścia int16,karę/licznik,bajty pomocnicze/losowane i stan PRNG.

To sprawdzenie adaptera i wykonania API,nie dowód zgodności pełnych wyników
z oryginalnym callerem. Każde wywołanie resetuje wejścia i PRNG do tej samej
obserwacji przed Kick Off;precyzja/update to warianty testu,nie zmierzone
argumenty oryginalnych wywołań.

[Kontekst](experiments/live-match-context-result.json),
[test kolektora](experiments/context-collector-checks.json),
[wejścia](experiments/live-refresh-input-result.json),
[wykonanie API](experiments/live-refresh-api-result.json).
Następne:oryginalny pełny caller na tych samych wejściach i porównanie,
a następnie x87 i kolejność PRNG w działającym meczu. Licznik TODO:2/3.

## Pełny caller na zapisanym meczu — 2026-10-16

Zakończono porównanie oryginału z Odin:22 zawodników boiskowych,
PC24/53/64 i update=false/true:132 przypadki /28116 porównań /0 różnic.
Obejmuje34 float32 bitowo,63 wejścia i63 wyjścia int16,karę/licznik,
10 bajtów pomocniczych,10 wynikowych,14 granic i14 wyników losowań
oraz końcowy CRT/index/bias. Oryginał i Odin dają powtarzalny wynik;
kontrolowana zmiana pojedynczego bitu jest wykrywana.

Harness odtwarza zapisane dynamiczne adresy w osobnym procesie,bez dostępu
do uruchomionej gry. Nie nadpisuje istniejących obszarów:kolizja alokacji
przerywa replay. Sprawdza zgodność nakładających się zapisanych bajtów.
Globale/table kopiowane są do prywatnego PE;wskaźniki PRNG relokowane.
Każdy przypadek przywraca wszystkie dane wejściowe;hooki diagnostyczne
wykorzystują dopełnioną kopię bieżącego zawodnika. Kod arytmetyczny
oryginału i wcześniejsze helpery wykonują się przez dotychczasowy harness.

Pięć sekcji obiektowych i relokacje domyślnego harnessu są identyczne
z kompilacją źródła548ef6b. Nie uruchamiano ponownie całego starego
korpusu syntetycznego,bo opcjonalny tryb nie zmienił jego kompilacji.
[Replay](experiments/live-refresh-caller-result.json),
[kontrola kompilacji](experiments/refresh-caller-build-isolation.json).

Granice:jeden zrzut przed Kick Off,zwykłe kluby i gracze z poprawnymi
slotami;nie ma dowodu całej symulacji meczu. Precyzja i update to jawne
warianty testu,nie zmierzone argumenty wejściowe działającego oryginału.
Pozostały pomiar x87 i kolejność PRNG w żywym meczu. TODO przypomniano
po trzecim punkcie;licznik0/3.

Test podłączenia/odłączenia do nowej izolowanej kopii (bez uzbrajania):
0 przechwyconych wywołań, poprawne odłączenie, siedem instrukcji bez zmian
i ta sama tożsamość procesu. [Raport](experiments/decision-idle-smoke-result.json).
