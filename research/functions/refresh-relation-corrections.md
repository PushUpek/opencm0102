# Korekty relacji, 006EE745..006EEA75

Grupy oznaczają offsety w rekordzie `staff+65`, opisane w
[funkcjach pomocniczych](refresh-relation-helpers.md). Tożsamość celu jest
wskaźnikiem, a w porcie tokenem; ID bazy nie zastępuje tożsamości.
W obrębie każdego bloku pierwsza pasująca grupa ma pierwszeństwo.

Niech `B` oznacza signed `staff+5B`, a `A` signed `staff+59`.
`q=(25-B)*binary32(0.2)` i `r=(50-B-A)*binary32(0.1)`.
Stałe z oryginału: `00968990=40A00000` (5),
`0096D668=3E4CCCCD`, `0096AFC4=3DCCCCCD`.
Każde FMUL/FADD/FSUBR podlega wybranej precyzji x87, a każdy zapis FSTP
odrębnie zaokrągla do binary32. Bloki działają kolejno na poprzednim wyniku.

| Blok | Pierwsza grupa | Korekta | Alternatywna grupa | Korekta |
| --- | --- | --- | --- | --- |
| Klub przeciwnika | Club_10 | F5 += 5; 75 += q | Club_04 | F5 -= r; 75 -= r |
| Menedżer przeciwnika | Manager_28 | F5 += 5; 75 += q | Manager_1C | F5 -= r; 75 -= r |
| Własny klub | Club_04 | F5 += 5 | Club_10 | F5 -= q |
| Własny menedżer | Manager_28 | F5 -= q; E1 -= q | Manager_1C | F5 += 5; E1 += 5 |

Własna strona to `object+27`; przeciwnik to druga strona (0/1).
Kluby są w `match->record+1C/+20`, menedżerowie w `match+904D+side*D0`.
Wcześniejszy warunek `record40=0` pomija wszystkie te bloki.
Nie dochodzą żadne wywołania PRNG.

## Dowody

- Izolowany oryginalny fragment, cztery osobne punkty końcowe:
  98 304 przypadki, 3 342 336 porównań, zero różnic.
- Ciągły oryginalny przebieg `006EC010..006EEA75`:
  98 304 przypadki, 16 809 984 porównania, zero różnic.
- Oba testy obejmują PC24/53/64, obie strony, brak relacji/celów,
  sprzeczne trafienia grup, a test izolowany także signed granice obu bajtów,
  wartości dodatnie/ujemne i oba zera.
- Ciągły test rozdziela wskaźniki klubów przy identycznych danych klubu;
  migawka przy `006EE745` zachowuje poprzedni punkt walidacji. Porównuje nadal
  wszystkie wcześniejsze pola i stan PRNG, następnie nowe 34 wartości końcowe.

Uruchomienie: `python3 tools/penalty_oracle/run_relation_corrections.py`
oraz `python3 tools/penalty_oracle/run_refresh_through_relations.py`.
Raporty są w `research/experiments/` pod odpowiednimi nazwami `*-result.json`.
Plik gry pozostaje niezmieniony; fixture modyfikuje tylko prywatny obraz pamięci.

Zakres portu: skończone wejścia zero lub `2^-32 <= abs(value) <= 2^32`,
nearest-even, maskowane wyjątki, strona 0/1. To ograniczenie dokładnego akumulatora.
Ciągły fixture ma current staff59=0; pozostałe wartości sprawdza izolowany test.
Ogólne aliasy/rodzice klubów oraz rzeczywisty przebieg meczu nadal są poza dowodem.
