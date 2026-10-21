# Rzeczywista gałąź byte 5 — 2026-10-21

Odczytowy filtr wejścia wybiera wyłącznie rzeczywiste
`match+1AB+side == 5`. Nie zmienia pól meczu, taktyki ani RNG.
Rejestracja obejmuje `007110BB..007118EA`, samodzielny replay Odin,
pełną ramkę, uporządkowane RNG, listę i netto zmiany meczu.

## Próby

Dwie pierwsze próby Anderlecht–FC Haka: 120 s i 300 s, zero trafień.
Przywrócenie 78 miejsc każdorazowo sprawdzone. Nie stanowią pokrycia gałęzi.

ÍBV–Newcastle, 7.08.2001, Inter-Toto Final Leg 1: sześć wejść byte 5,
150 RNG ogółem, sześć RNG `00711714`, jeden strzał, zero różnic w dwóch
powtórzeniach. Strona 1, bounds 20/32/2/20/18/18; wszystkie wyniki dodatnie,
więc `source+100` pozostaje bez zmian. Cleanup 81/81.
[Raport](../experiments/decision-margin-active-20261021-c-result.json),
[szczegóły wejść i losowań](../experiments/decision-margin-active-20261021-c-coverage.json).

Lazio–Vardar, 8.08.2001, Champions Cup Qual.3 Leg 1, Olimpico Roma:
32 rzeczywiste wejścia byte 5, 1144 RNG, 32 RNG `00711714`, siedem strzałów,
cztery zmiany `+39`. Dwie dekrementacje strony 0: wywołanie 12, zegar 405,
`+100` 3→2; wywołanie 16, zegar 409, 2→1. W obu bound=22 i result=0.
Zero różnic w dwóch powtórzeniach, wszystkie 14 klas mutacji wykryte.
Cleanup 81/81 potwierdzony odczytem.
[Raport](../experiments/decision-margin-active-20261021-d-result.json),
[surowe wartości i RNG](../experiments/decision-margin-active-20261021-d-coverage.json),
[cleanup](../experiments/decision-margin-active-20261021-d-cleanup.json).

TODO 18 zamknięte w tym zmierzonym zakresie: faktyczne byte 5, losowania
i warunkowe dekrementacje. Razem 38 kwalifikujących wywołań / 1294 RNG,
38 nowych losowań, dwie dekrementacje; obie strony w dwóch meczach.

## Granice

To pokrycie zmierzonych wywołań. Brak obietnicy równoważności całego meczu,
wszystkich taktyk, stanów i gałęzi dispatchera. Nowe korekty dystansu od
`00711761` pozostają oddzielnym wymaganiem live.
