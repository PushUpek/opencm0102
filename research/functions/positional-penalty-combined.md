# Połączone naliczanie kary — 2026-10-15

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Odtworzono przedział 0x006EECBE–0x006EF5D7 w Odin. Zawiera naliczanie bazowe, dodatki od drugiej maski, skalowanie przez wszechstronność i zmianę bajtu stanu drużyny. Nie obejmuje poprzedzającego odświeżenia atrybutów 0x006EC010 ani późniejszych przeliczeń całej funkcji 0x006EECB0.

## Dowód wykonania

Oryginalne instrukcje i oryginalne helpery wykonano w CrossOver, w syntetycznym kontekście. Zmiany w prywatnej kopii pamięci: relokacja operandów adresujących stałe i RET na końcu badanego fragmentu. Nie podmieniano helperów i nie uruchamiano entrypointu gry. Pliki oryginału pozostają niezmienione.

| Zakres | Przypadki | Różnice |
| --- | ---: | ---: |
| Kara bazowa do 0x006EF1B5 | 6291456 | 0 |
| Połączony fragment do 0x006EF5D8 | 18874368 | 0 |

Sprawdzono wszystkie wartości pierwszej maski 0..8191, 16 profili atrybutów 0..20, 8 drugich masek dla części bazowej oraz 12 wariantów dla połączonej (w tym równość obu masek), oba stany flagi taktycznej, obie strony i różne sloty zawodników. Test połączony obejmuje także włączone/wyłączone aktualizacje i początkowe wartości bajtu stanu sprawdzające jego zawijanie. Każdy zestaw wykonano w x87 PC=24/53/64, nearest-even.

Nie jest to wyczerpanie wszystkich kombinacji 12 atrybutów i wszystkich drugich masek. Faktyczny control word x87 podczas meczu pozostaje nieprzechwycony.

Kod: `src/sim/penalty/base.odin`, `src/sim/penalty/compute.odin`. Raporty z sumami źródeł i oracli: `research/experiments/penalty-base-result.json` i `penalty-full-result.json`.

## Wejścia bez zgadywanych nazw

Pole obiektu +0x6D wskazuje rekord atrybutów. W API zachowano jego bajty +0x0F..+0x1A jako tablicę. Ich sportowe nazwy są jeszcze do niezależnego potwierdzenia. Pierwsza i druga maska pochodzą z wcześniej opisanych tablic meczu.

Priorytet pierwszej roli: bity 0x1, 0x2, 0x4, 0x8, 0x10, 0x20, 0x40. Zwykła kara roli to `trunc(-1.5*(20-skill))`. Wyjątki:

- bit 0x1 przekształca bajt +0x0F: poniżej 16 używa `trunc(0.75*x+5)`, od 16 przyjmuje 20; kara to `2*x-40` po tej transformacji;
- dla bitu 0x8 wybór +0x12/+0x11/+0x16 zależy od obu masek;
- bit 0x10 wybiera maksimum z +0x13 oraz (+0x14−5);
- dla bitu 0x20, bez skrajnego boku 0x80/0x800, pojawia się iloczyn +0x14 i (+0x15 lub +0x1A), mnożony przez binarne double 0.05. Wybór drugiego bajtu zależy od flagi 0x200000.

Pierwsza maska dodaje też karę boku według priorytetu 0x80/0x100/0x200/0x400/0x800, a bit 0x1000 dodaje (+0x1A−20).

Flaga 0x200000 pochodzi z pola odczytanego przez 0x005B5270, w kontekście meczu spod `M+0xAA6D+side*0x18E3+slot*8`. Jej nazwa biznesowa pozostaje nieustalona.

## Druga maska i zmiana stanu

- Dodatkowa kara roli jest naliczana tylko wtedy, gdy maski się różnią. Dla zwykłych gałęzi ma współczynnik −0.75. Bity rozpatrywane są w kolejności 0x2/0x4/0x8/0x10/0x20/0x40.
- Składnik boku drugiej maski jest naliczany również przy równych maskach. Ma postać `trunc(side_skill/2)−10`.
- Przy włączonej aktualizacji, bit 0x20 drugiej maski i brak 0x20/0x40 w pierwszej mogą zwiększyć `M+0xAF+side` o 1. Bit 0x40 drugiej maski i brak 0x40 w pierwszej mogą zwiększyć go o 2. W obu przypadkach druga maska musi zawierać któryś z bitów 0x100/0x200/0x400, a dodatkowa gałąź roli musi być rzeczywiście wybrana. Bajt zawija się modulo 256. Znaczenie licznika pozostaje nieustalone.

Weryfikacja forum: uniwersalny opis, że kara strzałki jest czterokrotnie słabsza, nie opisuje wprost wszystkich gałęzi naszego builda. W zwykłych gałęziach współczynniki wynoszą −1.5 i −0.75, a obcięcia i wyjątki dodatkowo zmieniają proporcje. Nadal trzeba potwierdzić, jak edytor taktyki zapisuje obie maski przy strzałkach i bez nich.

## Dalszy wpływ na atrybuty

Po naliczeniu +0x37 funkcja czyta karę m.in. przy 0x006EF609, 0x006EF64F, 0x006EF69D, 0x006EF72C i 0x006EF77A. Na końcu występuje pętla 63 pól int16: od +0x11A do +0x196, sterowana tabelą pod 0x006F05E8. Odtworzono adresy i matematyczne postacie gałęzi w `research/structures/derived-attribute-table.json`.

Pełny port i test różnicowy63 wejść/wyjść są już gotowe. Najnowszy
[pełny caller](refresh-caller.md) łączy floaty, obliczaną karę, bajty pomocnicze,
dispatcher i14 końcowych losowań:98304 przypadki,45219840 porównań,
zero różnic. Starsze liczby powyżej opisują izolowany korpus kary.
API `compute` zachowuje kontrakt1..20; `compute_working` używa odświeżonego
binary32 `+ED`, które w korpusie pełnym obejmuje signed zakres-128..127.
