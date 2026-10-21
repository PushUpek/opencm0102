# Domknięcie zależności 00600A50 → 006D42A0

2026-10-21, oryginalny EXE SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Port `records.decision_eligible` obsługuje dokładne argumenty dispatchera:
`00600A50(club,0,fixture_byte,0,0)`. `decision_fixture_gate` odtwarza
`006D42A0(match,side)` na tych samych surowych rekordach i tabelach.
Wcześniejszy [external lookup](external-lookup.md) obejmował inny wariant
`(club,1,1,0,0)`, pomijający dwie nowe kontrole kalendarza.

## Zamknięty graf i dane

Audyt ośmiu funkcji: 643 instrukcje, wszystkie bajty zgodne z EXE.
Graf bez diagnostyki: `006D42A0 → 00600A50 → 005FE040 / 0053B900 /
005FD480 / 005FD6B0 / 005409B0 / 0053B3D0`. Nie ma bezpośrednich wywołań
RNG ani operacji x87 w tym grafie. [Eksport](decision-eligibility-static.json),
[audyt](../experiments/decision-eligibility-audit.json).

`00600A50` jest cdecl. `005FE040` pobiera nagłówek kalendarza w ECX,
rekord rozgrywek na stosie i kończy RET4. Dla indeksu
`competition.year-current_year+16` zwraca dword z wiersza stride `0xA6EF`,
offset `+9ACE`. Niezerowa wartość odrzuca bieżący rekord. Następna
kontrola inline sprawdza inny dword tego wiersza, `+9A01`. Oba warunki
używają niezerowości, bez interpretowania bitu znaku jako wyniku ujemnego.

Dopiero po tych kontrolach niezerowy fixture byte pozwala ominąć dostępność.
Przy przejściu do rodzica byte jest zerowany, a wskaźnik wybranego rekordu
rozgrywek pozostaje zachowany. Dlatego nowy rekord rozgrywek rodzica nie
zastępuje automatycznie pierwszego niepustego wskaźnika. Pozostała logika
używa istniejącego modelu rekordów, obu bajtów dostępności i progu właściciela
399/400; żaden wynik helpera nie jest wejściem portu.

`006D42A0` od razu odrzuca fixture type 1 lub 9. Wybiera klub przez
fixture `+1C/+20`, czyta byte `+40`, a następnie wywołuje pełne `00600A50`.
Po true sprawdza bit `0x4000` dword `match+9766+side*18E3`; po false
wymaga byte 3 albo 4 z `match+1AB+side`. Kontrakt wyniku obejmuje AL,
nie wszystkie wyższe bity EAX.

## Oracle i port

32 768 konfiguracji / 65 536 wyników, **0 różnic**. Oryginał bazowy,
oryginał z pasywnymi licznikami i powtórzenie obserwowane dają identyczny
korpus. Rzeczywiste wejścia helperów w obserwowanym przebiegu:
56 592 przejścia `0053B3D0`, 2611 `005FD480`, 3025 `005FD6B0`,
27 212 `005FE040`. 4811 dodatnich wyników eligibility i 6911 dodatnich
wyników bramki; obie strony, fixture types 0/1/2/9/128/255 i bytes
0/1/128/255. Wszystkie 14 klas mutacji wykryte, w tym oba dwordy
kalendarza, tożsamość rodzica i wynik bramki.

Sprawdzono zachowanie wszystkich buforów wejść (również kalendarza,
wygenerowanych rekordów i nagłówka), trzech słów stanu PRNG, CW/TOP x87
oraz znacznika diagnostyki. [Raport](../experiments/decision-eligibility-result.json).

```
python3 tools/penalty_oracle/run_decision_eligibility.py
```

Kod: `src/sim/records/decision_eligibility.odin`.
Domena: poprawne niepuste kluby, skończone przejścia rodziców, wymagane
rekordy i poprawne indeksy kalendarza. Brakujące rekordy i cykle są błędem
portu wejść, a nie domyślnym false. Diagnostyczne ścieżki UI pozostają poza
portem, nie są zastępowane atrapami. Korpus ma cztery tożsamości klubów
oraz rozgrywek, 17 wierszy kalendarza i 160 mapowań rekordów; nie dowodzi
wszystkich kombinacji grafu, innych argumentów `00600A50`, live ani meczu.

Następna integracja: rzeczywisty helper w bloku `007118EA..00711A87`.
