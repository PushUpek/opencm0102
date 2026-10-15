# +0x8D: baza, warunek taktyki i korekta masek

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Ta seria kończy się przed nieliniowym krokiem pod 0x006ECCB6.

## 1. Baza +0x8D

`src/sim/penalty/working_8d.odin`, proc `working_8d_base`, odtwarza
0x006ECBCA..0x006ECC06:

- Modyfikator local+0x14 jest mnożony przez binary64(0.6) w wybranej
  precyzji x87, następnie zapisany jako binary64 local+0x3C.
- Signed player+0x23 zostaje podwojony, dodany do signed common+0x3B,
  po czym odejmowany jest zapisany modyfikator.
- Mnożenie przez binary64(0.1) i zapis float32 do object+0x8D.

`python3 tools/penalty_oracle/run_working_8d_base.py`: **43 008 porównań
bitowych, zero różnic** dla x87 24/53/64. Wszystkie signed byte,
siedem common (-32768,-1,0,150,151,32766,32767), osiem modyfikatorów
(0, +/-2^-16, 0.125, 5.5, 20, +/-65536). Oracle wykonuje oryginalny
fragment i sprawdza zachowanie control word.
Raport: `research/experiments/working-8d-base-result.json`.

## 2. Warunek 0x005B8DC0 i wybór przeciwnika

Port: `src/legacy/tactics/predicate.odin`. Skaner zwraca false, jeśli
którykolwiek slot 0..10 w pierwszym lub drugim zestawie ma jednocześnie
jakikolwiek bit 0x880 i jakikolwiek bit 0x0C. W przeciwnym razie true.
Nie przypisujemy temu warunkowi niepotwierdzonej nazwy piłkarskiej.
Oryginał wykonuje odrębne testy 0x04 i 0x08, równoważne tej formule
przy stabilnej migawce. Dla drugiego zestawu ostatni test używa
oryginalnego gettera 0x005B2AE0.

0x006D5B20 wybiera osadzoną taktykę M+0x91E2 przy zerowym argumencie,
a M+0xAAC5 przy niezerowym. Odświeżanie przekazuje !player.side,
więc skanowany jest **przeciwnik**. Port w
`src/legacy/match/opponent_predicate.odin` odzwierciedla tę zależność.
Warunek dotyczy wszystkich slotów taktyki, nie tylko masek bieżącego gracza.

`python3 tools/penalty_oracle/run_tactic_predicate.py`: **5 767 168
porównań, zero różnic**. Każda maska u16 jako pojedyncza zmienna
w każdym z 11 slotów, w obu zestawach, na obu wybieranych stronach.
Porównano bezpośredni skaner oraz helper wyboru strony. Druga drużyna
ma celowo odmienne dane (akceptowane 0x880 albo odrzucane 0x884), aby
zamiana strony była widoczna. Sprawdzono argumenty helpera 0,1,255.
Oracle wykonuje całe oryginalne funkcje, bez atrap i bez wstawiania ret.
Nie wyczerpuje wszystkich kombinacji 22 masek w jednej taktyce.
Raport: `research/experiments/tactic-predicate-result.json`.
Disassembly: `research/experiments/tactic-predicate-static.json`.

## 3. Ciągły początek przez korektę masek +0x8D

`working_8d_masks` odwzorowuje 0x006ECC07..0x006ECCB5. Jeśli skaner
przeciwnika zwraca true, obie maski bieżącego gracza mają bit z 0x880
i któraś ma bit z 0x60, float32 baza jest mnożona przez binary64(1.025)
i zapisywana jako float32. Potem oryginał ogranicza wynik od dołu do zera.
Ujemne zero nie spełnia porównania <0 i nie jest zastępowane dodatnim.
API stosuje jawne zaokrąglenia x87, ma domenę rc_float_valid i nie wywołuje pow.

`src/legacy/match/refresh_through_8d_masks.odin` łączy ten krok z całym
wcześniejszym portem. `python3 tools/penalty_oracle/run_refresh_through_8d_masks.py`:
**98 304 scenariusze / 1 081 344 porównania bitowe i całkowite, zero różnic**
dla x87 24/53/64. Oryginał wykonuje nieprzerwanie
**0x006EC010..0x006ECCB5**, w tym rzeczywisty resolver, selekcję źródła,
generatory, +0x7D, bazę +0x8D, skaner przeciwnika i oba czytniki masek.
Dopiero pod 0x006ECCB6 prywatny tail przechwytuje wcześniejsze lokale
i flagę oraz wykonuje epilog.

Porównano slot, helper źródła, pięć floatów, common, +0x7D, high i +0x8D.
Korpus ma 32 profile, cztery układy źródła i wszystkie packed bytes.
Pierwsze maski należą do {0,1,0x880,0x8A0,0x8C0,0x8E0,0x884,0x888},
drugie do {0,0x880,0x8A0,0x8C0,0x8E0,0x884,0x888,0x20}.
Obie drużyny mają odmienne maski. Nadal testowane są osadzone źródła
0..19, oba warianty resolvera i przemapowane wiersze managerów.
Raport: `research/experiments/refresh-through-8d-masks-result.json`.

## Nadal otwarte

Następny blok 0x006ECCB6..0x006ECCEF dla wyniku >16 i high!=0
wywołuje 0x00945FF0 z potęgą 1.25, a potem dodaje 16. Wrapper tego helpera
zapisuje argument bazowy jako binary64. Nie zastępujemy go ogólnym pow
bez dowodu zgodności. **20 550** rekordów końcowego korpusu spełnia warunek
wejścia do tego kroku; raport celowo kończy się przed nim. Zgodność tych
rekordów nie jest dowodem gotowego finału +0x8D.

Wszystkie korpusy są skończone, migawki stabilne, wskaźniki/indeksy prawidłowe.
Brak ogólnych aliasów i przejść po rodzicach, brak rzeczywistego meczu.
Plik gry nie jest zmieniany; runnery sprawdzają SHA-256 przed i po.
