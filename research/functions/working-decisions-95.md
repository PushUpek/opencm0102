# Decisions +0x91 i pole +0x95 w ciągłym odświeżaniu

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Ta seria zamyka trzy etapy do granicy 0x006ECDCA.

## 1. Modyfikator float32 dla Decisions i Handling

Wcześniejszy `working_attribute` w `working.odin` przyjmuje tylko
modyfikatory na siatce 2^-16. Kontrakt tego portu i jego wcześniejszy raport
pozostają niezmienione. Nowy `working_attribute_float` w
`src/sim/penalty/working_float.odin` przyjmuje zero lub dowolny float32
o module w [2^-32,65536], również ujemne zero. Odrzuca NaN/Inf i pozostałe
wartości poza domeną rc_float_valid.

Decisions 0x006ECCF0..0x006ECD31 bierze signed byte player+0x24,
podwaja go, dodaje signed common+0x3B, odejmuje float32 local+0x14,
mnoży przez binary64(0.1) i zapisuje float32 do object+0x91.
Każda operacja ma wybraną precyzję x87 24/53/64. Po FST float32
oryginał porównuje nadal niezdjęty wynik extended z zerem i ewentualnie
zastępuje zapisane pole zerem.

Handling 0x006ECEF7..0x006ECF3E daje tę samą arytmetykę dla player+0x2A
i object+0xA5. Oryginał przejściowo zapisuje common do binary64;
cały zakres int16 jest tam dokładny. Nowy wspólny port sprawdzono z obiema
oryginalnymi ścieżkami, a nie tylko z jedną.

`python3 tools/penalty_oracle/run_working_float.py`:
**1 769 472 porównania bitowe, zero różnic**. Osiem common, wszystkie
signed byte, 16 wzorów modyfikatora (w tym +/-2^-32, +/-binary32(0.1),
+/-binary32(0.35), sąsiednie floaty i granice +/-65536). Dodatkowo wszystkie
int16 common dla czterech modyfikatorów spoza dawnej siatki przy skill=0.
Oba pola, trzy precyzje. Oracle sprawdza zachowanie control word i EXE SHA-256.
Raport: `research/experiments/working-float-result.json`.

To nie wyczerpuje wszystkich kombinacji wspieranych float32. Samodzielne
sprawdzenie Handling nie oznacza jeszcze połączenia go z ciągłym prefixem.

## 2. Całe pole +0x95

`working_95_attribute` odtwarza 0x006ECD32..0x006ECDC9:

1. local+0x14 * binary64(0.35), zaokrąglenie x87 i zapis binary64 local+0x54.
2. Signed player+0x26 *2 + signed common, minus zapisany scaled modifier.
3. Mnożenie przez binary64(0.1), zapis float32 do +0x95.
4. Gdy pierwsza maska ma 0x20 i którykolwiek bit 0x0C, mnożenie
   zapisanego float32 przez binary64(0.95) i kolejny zapis float32.
5. Ponowne wczytanie i ograniczenie ujemnej wartości do zera.

Kolejność maski i dolnego ograniczenia jest zachowana. Porównanie z zerem
w tym polu dotyczy wartości wczytanej po FSTP, a nie wcześniejszego extended.

`python3 tools/penalty_oracle/run_working_95.py`:
**294 912 porównań bitowych, zero różnic** dla trzech precyzji.
Korpus obejmuje osiem common, 16 modyfikatorów, wszystkie signed byte,
osobny przebieg wszystkich masek u16, obie strony, NULL match oraz sloty
-1/11. Oryginał wykonuje wszystkie instrukcje pola i prawdziwe czytniki masek.
Druga strona ma inne maski, aby wykryć błędny wybór tabeli.
Raport: `research/experiments/working-95-result.json`.

## 3. Połączenie do końca +0x95

`src/legacy/match/refresh_through_95.odin` używa wspólnego common i
rzeczywiście wygenerowanego local+0x14 z poprzedniego prefixu, potem
oblicza Decisions i +0x95 z tą samą migawką pozycji.

`python3 tools/penalty_oracle/run_refresh_through_95.py`:
**98 304 scenariusze / 1 277 952 porównania, zero różnic**.
Oryginał wykonuje nieprzerwany zakres od rzeczywistego wejścia
**0x006EC010..0x006ECDC9**, z całą wcześniejszą logiką, nieliniowym pow,
Decisions i +0x95. Dopiero pod 0x006ECDCA oracle wstawia przechwycenie
lokalnych wyników i epilog w prywatnym obrazie pamięci.

Porównano slot, helper źródła, pięć lokalnych floatów, common,
+0x7D, high, końcowe +0x8D, Decisions i +0x95 — 13 wyników na przypadek.
Player+0x24 i +0x26 mają odrębne permutacje wszystkich signed byte.
32 profile, cztery układy źródła, wszystkie packed bytes, trzy precyzje.
W stosunku do wcześniejszego korpusu jedna maska pierwszego zestawu
została zmieniona z 0x884 na 0x8AC. Dzięki temu **24 576 przypadków**
spełnia warunek maski 0x20 i 0x0C, zamiast pomijać całą nową korektę.
Wszystkie wcześniejsze wyniki nadal są porównywane w tym zmienionym korpusie.
Raport: `research/experiments/refresh-through-95-result.json`.

## Granice

Wszystkie korpusy są skończone i używają stabilnych migawek. Oracle zmienia
wyłącznie prywatny obraz pamięci; plik gry jest kontrolowany SHA-256.
W domenie nadal brak ogólnych aliasów/rodziców klubów oraz błędnych indeksów.
Nieliniowe +0x8D zachowuje ograniczenia wcześniejszego modelu Q96:
porównano końcowy float32, nie wewnętrzne 80-bitowe wartości transcendentalne.
Nie przeprowadzono pomiaru żywego meczu.

Następny blok zaczyna się pod **0x006ECDCA**, generuje +0x99 z własną
skalą modyfikatora, dwiema korektami masek i warunkowym nieliniowym finałem.
Handling ma już osobno zweryfikowaną arytmetykę, ale jego ciągła integracja
oraz późniejsze pola i kombinacje int16 pozostają otwarte.
