# G2: przechwycenie i klasyfikacja strzału — 2026-11-08

**G2 pozostaje otwarta.** Praca wyłącznie na zachowanych zrzutach. Okno
`g4-live-20261108l` nadal ma **dwa pełne zgodne obiegi** (242→244, 1657 RNG).
Przedłużony fragment trzeciego obiegu wzrósł z **2233 do 2237 zgodnych RNG**,
z **5/5 próbkami pierścienia komentarzy i 5/5 próbkami pól fizycznych**.
Nie jest to trzeci pełny obieg ani porównanie końcowej pełnej areny.

## Co zmieniono

1. `006CC540 → 006CD3D0 → 0070DFD0`: przekazanie oryginalnej wartości f32
   z tabeli odległości, liczonej od komórki startowej toru do bieżącej komórki.
   Tabeli nie zastępuje obliczany pierwiastek.
2. `0070E062..0070E0A3`: początkowy wynik RNG, zawężony do signed16,
   dzielony przez `distance + binary64 1.0` w precyzji x87, potem rzeczywiste
   obcięcie do liczby całkowitej. Suma nie jest po drodze zaokrąglana do f32.
   Niezależna od oceny strzału granica następnego RNG to `signed16(result)+100`.
3. `0070E0B8`: gdy nowy draw jest niezerowy, przechwycenie zwraca normalnie;
   wynik zerowy nadal jawnie zatrzymuje port przed efektami `0070E0CF`.
   Poprawiono też warunek wejścia: zerowy `player+10D` nie wyklucza próby,
   jeżeli `match+8EAE` odpowiada stronie zawodnika.
4. `00703B25..00703BEB`: klasyfikacja wyniku strzału, z odróżnieniem stylu
   oraz właściwym żądaniem RNG. Dla zwykłego strzału próg wynosi 240;
   bramkarz ma osobną ocenę. Funkcja liczbowa obsługuje również natywny
   próg 120, ale nowy adapter nie obejmuje jeszcze karnego (akcja 51).
5. Nowa kontynuacja czystego toru strzału aktualizuje liczniki prób/celnych,
   pole aktywności, karę za niecelny strzał, RNG(staff5A), cel piłki i RNG(15)
   dla klasy odległości. Przeniesiono flagę stylu z pierwszej odpowiedzi
   bramkarza. Dispatcher zatrzymuje niepusty pending slot przed tym wywołaniem,
   więc obsługiwane wywołanie przekazuje czwarty argument równy jeden.

Adapter zachowuje wcześniejszą obsługę wyspecjalizowanej ścieżki obrony oraz
jawne granice dla nieobsługiwanych gałęzi. Zerowy draw RNG(staff5A) zatrzymuje
się na `00703D3B`, przed reakcją zawodnika. Nie podstawia wyników ze zrzutu.

## Dowód natywny i jego zakres

| Zakres | Przypadki | Wynik |
|---|---:|---|
| Skalowanie początkowego RNG przechwycenia | 207 552 | 0 różnic |
| Klasyfikacja wyniku strzału | 524 288 | 0 różnic |
| Rzeczywisty dispatcher: sześć argumentów strzału, ponowne wykonanie | 8 | 0 różnic |

Pierwszy oracle wykonuje oryginalny blok x86 i oryginalny `00945640` (ftol).
Obejmuje wszystkie 108 pozycji tabeli odległości, cały signed16 przy f32 1.41,
przypadki zawężenia pełnego i32, niepozytywnego dzielnika oraz PC24/53/64.
Sprawdza odtworzenie CW i wysokości stosu x87. Dziedzina portu liczb jest
ograniczona do wartości akceptowanych przez `sb_f32`, w szczególności wszystkich
odległości boiska; nie obejmuje NaN, nieskończoności ani subnormali.

Drugi wykonuje oryginalne instrukcje klasyfikacji dla całego signed16,
obu progów (120, 240), obu stylów i dwóch wariantów odpowiedzi RNG.
Sprawdza klasę, żądaną granicę oraz liczbę wywołań. **Dostawca RNG jest tu
kontrolowany**: ten oracle nie weryfikuje implementacji RNG ani efektów strzału.

Oba generatory wykonano dwukrotnie z identycznym wynikiem. Mutacja oczekiwanej
wartości została wykryta przez każdy checker. Hashe źródeł są w raportach:
[skalowanie](experiments/shot-intercept-roll-2026-11-08.json),
[klasyfikacja](experiments/shot-result-choice-2026-11-08.json),
[ABI](experiments/shot-caller-abi-2026-11-08.json).

## Regresja fragmentu żywego zapisu

Nowy format serii `0x35533247` przechowuje rzeczywiste wejścia/powroty dwóch
pełnych obiegów i samo rzeczywiste wejście trzeciego. **Nie dopisuje powrotu**.
Checker sprawdza naturalne zatrzymanie portu, dokładny prefiks uporządkowanego
RNG, pięć zapisanych próbek i zatrzask granicy bez dalszej zmiany stanu.

`00703ECA` jest obecną granicą **portu**; oryginał nie został tam zatrzymany.
Końcowy stan RNG pochodzi z natywnego śladu przed następnym losowaniem w tym
samym obiegu. Nie ma natywnego końcowego obrazu areny w tej granicy, zatem
nie deklarujemy zgodności wszystkich pośrednich zapisów nowego adaptera.

[Źródła okna](experiments/g4-live-20261108l-partial2237-window.json),
[wynik i trzy mutacje](experiments/g4-live-20261108l-partial2237-check.json),
[pełny replay](experiments/g4-live-20261108l-gate-check.json).
Mutacje obejmują draw z nowej części prefiksu, fizyczne pole ostatniego
zapisanego wejścia i oczekiwaną granicę; wszystkie kończą się błędem checkera.

## Co dalej

Dokończyć kontynuację `00703ECA → 00703FA9`: flagę ewentualnego bloku,
`006CE310`, korektę pola `match+4786` i wybór komentarza/reakcji dla klasy
strzału. Następny rzeczywisty RNG w obecnym śladzie to `006D5D8A`.
[Instrukcje i audyt następnej zależności](experiments/g2-next-shot-outcome-dependency-2026-11-08.json).
Ważne: lokalne `+14` przy `00703FF7` to wcześniejsza flaga helpera bramkarza,
nie wynik wywołania `006CE310`.
To pozostały kod do przeniesienia; samo zapisane wejście nie jest tu jeszcze
wykazanym blokerem. Oddzielne przeszkody pozostałych okien (rejestr zdarzeń,
kalendarz, graf kierunku i różnica `00711EFC`) pozostają opisane w
[poprzednim raporcie](LOOP-G2-EVENTS-RESERVE-2026-11-08.md).

## Odtwarzanie

```bash
python3 -B tools/penalty_oracle/run_shot_intercept_roll.py
python3 -B tools/penalty_oracle/run_shot_result_choice.py
python3 -B tools/penalty_oracle/run_shot_caller_abi.py
python3 -B tools/runtime_probe/check_loop_series_capture.py g4-live-20261108l
python3 -B tools/runtime_probe/prepare_loop_partial_window.py g4-live-20261108l
python3 -B tools/audit/run_checks.py --only shot_intercept_roll --only shot_result_choice --only loop_g4_live_20261108l_partial2237
```

Pełny replay l ma nadal oczekiwany kod wyjścia 3 (jawna granica). Pochodne
okno partial2237 oraz krótsze prefix2 mają w core przechodzić kodem zero.
Oracle wykonują prywatną kopię oryginału; plik gry pozostaje niezmieniony.

## Końcowe sprawdzenie i archiwum

**Core 466/466 PASS**, bez pominięć, brakujących korpusów i błędów kompilacji;
`make check`: **9/9 pakietów PASS**. [Raport core](experiments/regression-g2-shot-prefix-core-2026-11-08.json).
W tym krótkie okna prefix2, n/prefix14, refresh/prefix55 oraz nowy partial2237.
Trzy generatory/przygotowanie Python przechodzą sprawdzenie składni,
`git diff --check` przechodzi. Hashe źródeł pięciu raportów natywnych oraz
wszystkich źródeł/wyjść partial2237 odpowiadają plikom po zakończeniu pracy.

Ponowne pełne replaye potwierdzają pozostałe zakresy: e 1/1635, i 4/3993,
m 2/2428, n 14/11038 (pełne obiegi/dłuższy prefiks RNG). Stary full-regulation
pozostaje na 176/139199; refresh ma nadal 55 pełnych zgodnych obiegów i pierwszą
różnicę w losowaniu 44554 przy `00711EFC`, port 5386/native 5322. Późniejsze
63 powroty portu w tym raporcie nie zwiększają liczby zgodnych obiegów.

Dowody: `research/fixtures/loop-g2-shot-prefix-2026-11-08.zip`.
[Manifest i kontrola CRC/SHA256](experiments/loop-g2-shot-prefix-archive-2026-11-08.json).
Poprzednie dwa archiwa są zachowane osobno, z hashami w nowym manifeście.
Pakiet zawiera wejścia nowych sprawdzeń i stan źródeł; nie zawiera prywatnego
EXE ani wszystkich historycznych korpusów całego profilu core.
