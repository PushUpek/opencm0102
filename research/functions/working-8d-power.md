# Nieliniowy finał +0x8D: oryginał i korpus referencyjny

Status: **port i ciągła integracja ukończone w opisanej niżej domenie**.
Pierwszy raport original-only pozostaje wyłącznie korpusem referencyjnym;
walidację portu opisują nowe raporty w końcowych sekcjach.

W 0x006ECCB6..0x006ECCEF wynik +0x8D > binary64(16) oraz niezerowy
EBX (wcześniejsza flaga common>150) wybierają:

1. FLD float32 wartości, FSUB binary64(16) w bieżącej precyzji.
2. FLD binary64(1.25) i CALL 0x00945FF0.
3. FADD binary64(16), FSTP float32 do +0x8D.

Wrapper 0x00945FF0 zamienia argumenty na stosie x87 i zapisuje bazę
jako binary64. Dalej 0x00946012 odtwarza ją z pamięci i wykonuje FYL2X.
Dla dodatnich, skończonych wejść w sprawdzanym zakresie helper
0x0094BBD0 wykonuje:

- Kopię wyniku FYL2X i FRNDINT (nearest-even w naszym kontrakcie).
- FSUBR / FXCH / FCHS w celu uzyskania części ułamkowej.
- F2XM1, FLD1, FADDP.
- FSCALE przez wcześniej wydzieloną część całkowitą i usunięcie jej ze stosu.

To nie jest pojedyncze wywołanie matematycznego pow. Istnieją pośrednie
zaokrąglenia, a instrukcje transcendentalne wymagają osobnej oceny zgodności.
0x0094BBE5 zachowuje bity precision control (AND 0x300), maskuje wyjątki
i wybiera najbliższe zaokrąglenie (OR 0x7F). **Nie wymusza p=53**.
0x0094BC6E / 0x0094BCB9 przywracają zapisany control word.
Global 0x00DE2F84 w obrazie Ghidry zawiera zero. Oracle sprawdza też zero
w załadowanym prywatnym obrazie; alternatywny tryb CRT nie jest objęty.

## Pomiar

`python3 tools/penalty_oracle/run_working_8d_power_original.py` wykonuje
**393 216 oryginalnych przebiegów**: 65 536 wartości float32 w [16,65536],
flaga high 0/1 i trzy tryby x87 24/53/64. Wejścia obejmują gęste pasma
przy 16, 32 i 65536 oraz deterministyczne próbki szerszego zakresu.

Oracle wykonuje cały oryginalny nieliniowy fragment i jego prawdziwe helpery
CRT. Relokuje operandy stałych/globali w pamięci i wstawia ret dopiero
po ostatnim zapisie. Nie uruchamia entry pointu gry i nie zmienia pliku EXE.
Sprawdza zachowanie control word. Runner sprawdza SHA-256 EXE przed i po,
długość wyniku oraz 196 608 przypadków bez modyfikacji dla high=0.

Dla high=1 różnice wyników float32 między trybami:

| Tryby | Liczba różnych wyników na 65 536 wejść |
| --- | ---: |
| 24 / 53 | 3071 |
| 24 / 64 | 3071 |
| 53 / 64 | 0 |

Brak różnic 53/64 w tym korpusie nie dowodzi równoważności tych trybów.
Wyniki 24-bitowe pokazują konieczność zachowania ścieżki zaokrągleń.
Nie potwierdzają zgodności z hostowym pow ani dokładności jakiegokolwiek portu.

Raport: `research/experiments/working-8d-power-original-result.json`.
Korpus binarny: ignorowany `build/working-8d-power-original.bin` (odtwarzalny
runnerem, SHA-256 zapisany w raporcie). Disassembly pomocniczy:
`research/experiments/working-8d-power-static.json`.
Referencja została przygotowana przed implementacją. Ujemne/NaN/Inf/
przepełnienia, niezamaskowane wyjątki i inne tryby CRT pozostają poza
aktualnym zakresem także po poniższym porcie.


## Port całkowitoliczbowy i pośrednie zaokrąglenia

`src/sim/penalty/working_power.odin` nie wywołuje hostowych log/pow.
Używa przybliżeń w signed i128 o 96 bitach po kropce (Q96):

- Normalizacja dodatniego delta do m*2^e, m w [1,2).
- z=(m-1)/(m+1), log(m)=2*(z+z^3/3+z^5/5+...).
- Stała 1/ln(2) zamienia wynik na log2; następnie mnożenie przez 5/4.
- Wynik modelujący FYL2X zaokrąglany do 64-bitowej mantysy.
- FRNDINT nearest-even oraz odejmowanie części całkowitej z precyzją p.
- 2^fraction-1 z szeregu exp(fraction*ln2)-1, z aproksymacją Q96,
  następnie zaokrąglenie do 64-bitowej mantysy.
- Dodanie 1 z precyzją p, dokładna zmiana wykładnika (FSCALE),
  dodanie 16 z precyzją p i finalny zapis float32.

Mnożenie Q96 korzysta z 48-bitowych części, aby nie wykonywać przepełniającego
się iloczynu 192-bitowego w i128. Wynik redukcji oraz dzielenia przez małe
liczby są zaokrąglane nearest-even. Szeregi kończą się po zaniku składnika
w Q96 albo po najwyżej 63 iteracjach. Stałe to zaokrąglone do najbliższej
liczby całkowitej ln(2)*2^96 i 2^96/ln(2), obliczone Python Decimal z
130 cyframi precyzji. Przy tym delta ma najwyżej 24 znaczące bity:
float32 z [16,65536] minus dokładne 16 mieści się na jego siatce.

**Q96 pozostaje przybliżeniem instrukcji transcendentalnych.** Nie twierdzimy,
że wewnętrzne 80-bitowe wyniki lub wszystkie implementacje sprzętowe
FYL2X/F2XM1 są bitowo identyczne. Porównywanym kontraktem jest końcowy
float32 zapisywany przez oryginał pod CrossOver, na skończonych korpusach.
Obliczenia są deterministyczne w kodzie portu i zachowują jawne pośrednie
zaokrąglenia 24/53/64; nie są zastąpione pojedynczym pow.

Publiczne `working_8d_power` obsługuje finite float32 z [0,65536],
flagę high i trzy tryby nearest-even. Dla high=false lub value<=16
zwraca niezmienione bity, również -0. Poza domeną zwraca ok=false.

## Rozszerzona walidacja portu

`python3 tools/penalty_oracle/run_working_8d_power.py`:
**6 475 866 porównań, zero różnic**. To 393 216 porównań ze wcześniejszą
referencją plus 6 082 650 porównań rozszerzonego oryginału.
Dodatkowe wejścia (1 013 775 wartości, częściowo nakładające się):

- Pierwotne 65 536 wartości.
- 65 536 próbek w każdym z 12 pasm wykładnika float32 (16..65536).
- Po 2049 sąsiednich floatów wokół 16+k^4 dla k=1..15.
- 131 072 wzory bitowe z niezależnego deterministycznego mieszania.

Każde wejście wykonano z obiema flagami high i w każdej precyzji x87.
Oracle zachowuje rzeczywiste instrukcje i wszystkie helpery CRT, z końcowym
ret dopiero po ostatnim zapisie. Control word i EXE SHA-256 są sprawdzane.
Checker dodatkowo sprawdza granicę 16, -0 i odrzucenie wejść poza domeną.
Próba robocza z hostowym f64 log/pow również zgadzała się z małą referencją,
ale została pozostawiona wyłącznie w ignorowanym build/; końcowy port i
rozszerzony raport dotyczą wariantu Q96.
Raport: `research/experiments/working-8d-power-result.json`.

## Ciągła integracja do końca +0x8D

`src/legacy/match/refresh_through_8d.odin` przekazuje wynik masek oraz
rzeczywiście obliczoną wcześniejszą flagę high do `working_8d_power`.
`python3 tools/penalty_oracle/run_refresh_through_8d.py`:
**98 304 scenariusze / 1 081 344 porównania, zero różnic** dla x87 24/53/64.
Oryginał biegnie od rzeczywistego wejścia **0x006EC010 do 0x006ECCEF**,
z prologiem, źródłem, resolverami, maskami, skanerem taktyki i CRT pow.
Przechwycenie diagnostyczne i epilog następują dopiero pod 0x006ECCF0.

To samo wejście co w korpusie przed potęgowaniem pozwala sprawdzić całe
przekazanie danych. 20 550 rekordów z high i wartością >16 wykonuje
nieliniowy krok. Porównano wcześniejszy slot/helper, pięć lokalnych floatów,
common, +0x7D, high oraz **końcowe** +0x8D. Nie porównywano tylko osobno
wywołanego pow z podanym ręcznie wejściem.
Raport: `research/experiments/refresh-through-8d-result.json`.

Dalsze pola od 0x006ECCF0, ogólne aliasy i przechodzenie po rodzicach,
wyjątki CRT oraz żywy mecz nadal nie należą do tego zakończonego zakresu.
