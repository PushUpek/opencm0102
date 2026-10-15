# Baza pola +0x7D

Zakres oryginału: `0x006ECA84..0x006ECADC`. Port:
`src/sim/penalty/working_base.odin`.

Wejścia: signed int16 wspólnego pola +0x3B, signed byte zawodnika +0x1E,
signed byte wieku z lokalnego +0x12 oraz float32 modyfikatora +0x14.
Dla wieku >36 skill jest mnożony przez binary64 0.75. Modyfikator
jest mnożony przez binary64 0.8 z precyzją x87, po czym zapisywany
jako binary64. Następnie oryginał podwaja skill, dodaje common,
odejmuje zapisany modyfikator i mnoży przez binary64 0.1.
Wynik zostaje zapisany jako float32 w obiekcie +0x7D.

Osobny wynik high odtwarza signed common>150. Test sprawdza ten warunek
po stronie portu; nie przechwytuje oryginalnego lokalnego +0x30.

Walidacja: `python3 tools/penalty_oracle/run_working_base.py`.
215 040 porównań bitowych, zero różnic. Wszystkie signed byte skill,
7 wartości common (w tym granice int16 i 150/151), wiek -128/0/36/37/127,
8 modyfikatorów i x87 24/53/64, nearest-even. Raport:
`research/experiments/working-base-result.json`.

Oracle wykonuje oryginalne instrukcje w prywatnej kopii obrazu EXE.
Relokuje trzy operandy stałych i wstawia return po oryginalnym zapisie.
Wrapper dostarcza rejestry i lokalny modyfikator, sprawdza zachowanie
control word. Plik gry pozostaje niezmieniony. Zakres nie obejmuje
późniejszych korekt klubu, maski, dolnego ograniczenia i skali pola +0x7D.
Korpus nie wyczerpuje wszystkich wspieranych wejść; brak danych z meczu.
