# Komentarz i ciągły cleanup dispatchera

Zakres serii 2026-10-25: od filtrów komentarza do kolejki i rekurencji,
replay134B, rzeczywistych wywołań komentarza w dotychczasowym ciągłym replay
oraz epilogu dispatchera na ścieżkach, które rzeczywiście zwróciły z callera
akcji i wykonały zapis source+198=1000h.

Porty:

- `commentary_filters.odin`:006D60B0 i006D5D80; wszystkie odtworzone ramiona
  z zachowaniem zmiany poprzedniego komunikatu oraz kolejności RNG.
- `commentary_replay.odin`:006D1770, obie listy kandydatów w108 komórkach,
  losowanie pozycji i odrzucanie zajętych miejsc,22 rekordy pozycji.
- `commentary_run.odin`: kolejność filtr → rollback/rekurencja → pogoda →
  wariant → replay → rodziny rekurencyjne. Argumenty rekurencji i zapisy
  znaczników wylicza port; wyniki helperów nie są wejściami.
- `decision_execution_commentary.odin`: pięć rzeczywistych miejsc CALL,
  kolejka i znaczniki porównane wraz z wcześniejszym stanem i uporządkowanym RNG.
- `action_assign_carrier.odin`:006F0630, w tym stary posiadacz i aliasy.
- `action_direction_apply.odin`:006CFCD0/006EA4E0 i006BB9A0.
- `decision_execution_cleanup.odin`: własność listy, zwolnienia payload/node
  i stan końcowy. SEH, rejestry oraz stos są sprawdzane osobno w native ABI.

Oracle cleanupu zachowuje punkt kontrolny **przed** zniszczeniem listy.
Nie porównuje zwolnionej pamięci. Następnie oryginał wykonuje00713CC5,
0068D040, rzeczywiste HeapFree i00713BDE do RET4. Dziennik zwolnień
ma tokeny200+j dla payload oraz100+j dla węzła; ich kolejność jest porównana.
Head staje się null; count, dangling tail i cursor pozostają zgodnie z oryginałem.
Na12 ścieżkach zwracających dispatcher dostaje już posiadaną niepustą listę
jednego węzła. To jawne wejście własności ramki; payload ma446 zerowych bajtów.
Nie udajemy, że te węzły powstały w funkcji pressure w tej próbce.
Pozostałe przypadki zachowują granice wcześniejszych portów.

Odtworzenie porównań, powtórzeń i prób mutacyjnych:

```sh
python3 -B tools/penalty_oracle/run_commentary_series.py
```

Raport zbiorczy: [commentary-series-result.json](../experiments/commentary-series-result.json).
Raporty składowe zachowują SHA256 wejść, źródeł i programu oracle.
Starsze raporty z poprzednich serii są historycznymi migawkami źródeł.

Granice:

- Kod2153 kończy się jawną granicą006D7649 przed helperem aktora/daty00717470;
  pełna obsługa tego komunikatu pozostaje otwarta.
- Filtr nie dopuszcza null match dla1F6F (odczyt niezainicjalizowanej lokalnej
  w oryginale). Replay dotyczy poprawnego niezerowego kontekstu i slotów0–10;
  ścieżka diagnostyczna ujemnych slotów pozostaje poza kontraktem.
- Testy filtrów pokrywają wybrane pary kodów i surowe profile. Test pogody
  przechodzi wszystkie65536 niskich słów z trzema PC, przy zmienianych kodach;
  nie jest pełnym iloczynem wszystkich kodów, pogód i boisk.
- Cleanup obejmuje zwykły powrót bez wyjątku; nie dowodzi zgodności unwindingu
  wyjątków ani zakończenia każdej akcji całego meczu.
- Kolejne helpery są porównane osobno. Caller zatrzymuje się po rzeczywistym
  komentarzu; następne skutki nie są uznane za zaimplementowane przez sam
  fakt istnienia portów tych helperów.
- Dynamiczne wyniki komentarza/replay należą do wywołującego; należy zwolnić
  draws/marks/codes/entries, a także poprzedni wynik ciągłej kompozycji.
