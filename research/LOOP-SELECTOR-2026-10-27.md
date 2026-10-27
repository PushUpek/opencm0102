# Wspólna pętla: selektor, ryzyko i skutki akcji — 2026-10-27

Punkty 3–4 pozostają otwarte: nie ma jeszcze ukończonego ticka ani 55 jednostek.
Poniższe wyniki to ciągłe prywatne wykonanie oryginalnego x86 z tego samego
pojedynczego wejścia live `loop-choice-live-20261027`, od korzenia `006B98C0`.
Rzeczywisty prefiks live ma 394 RNG; każda kontynuacja niezmienionego wejścia
zachowuje go jako dokładny początek. Warianty PC24/64 są jawnie syntetyczne, osobno wykonane w oryginale.

| Kontynuacja | Uporządkowane wejścia RNG | Stop przed | Diagnostyka |
|---|---:|---|---:|
| selector-init | 466 | 006C8924 | 87 wartości |
| selector-factor | 468 | 006C8B3C | 89 wartości |
| selector-gate | 469 | 006C913A | 92 wartości |
| selector-return | 469 | 006FB4F9 | 77 wartości |
| action-risk | 473 | 006CFFBE, caller 006FB512 | 88 wartości |
| risk-return | 474 | 006FB517 | 88 wartości |
| action-effects | 476 | 006FCB11 | 88 wartości |
| action-correction | 477 | 006FCC27 | 88 wartości |
| action-cost | 477 | 006FCE73 | 88 wartości |

Każdy wiersz: **zero różnic** w całej kanonicznej arenie 1 MiB, końcowym PRNG,
uporządkowanych granicach/stanach/PC RNG i porównywanych lokalnych wartościach.
Powtórzone wykonanie oryginału jest identyczne; 288 regionów tylko do odczytu
pozostaje niezmienionych. Obserwatory są wyłączane w dodatkowym przebiegu:
stan, RNG i dostępne wspólne lokale muszą pozostać identyczne.

## Osiągnięty selektor komendy 0x6C

Rzeczywisty CALL `006FB4F4` ma dziewięć argumentów. Sprawdzane są źródło,
strona, komenda, pięć adresów wyjściowych jako offsety ramki callera i flaga.
`006C87E0` sam wyznacza stronę przeciwną i komórkę piłki `(6,6)`, która ma
jednego aktywnego kandydata: indeks 8, slot 8, busy 0, token `20005586`.
Źródło to indeks 28, token `2000785E`.

Połączono istniejące `action_target_initialize` i `action_target_factor`.
Bramka komendy `0x6C` ma własny kontrakt: baza 10/500/1000, korekta pola
bramkowego +1300, dzielenie przez rzeczywisty faktor, próg zapisany jako f64
z `(10.5-distance)*candidate75 + candidate10A + candidate10D` i warunek stanu.
Nie użyto bramki kind16 ani przechwyconego wyniku wyboru.

Na tym wejściu rzeczywisty próg jest ujemny, kandydat zostaje odrzucony.
Oryginalny iterator i epilog zwracają NULL; port wylicza ten sam brak wyboru.
Ścieżka przyjętego kandydata ma jawną granicę `006C915A`; nie została zaliczona
jako pełny selektor wszystkich komend. NULL zwrócony przez selektor nie usuwa
pierwotnego celu akcji: to osobne argumenty wykorzystywane dalej przez `006FAD40`.

## Ryzyko z właściwego callera

Po powrocie selektora rzeczywisty CALL `006FB512 → 006CFE10` otrzymuje źródło,
komendę `0x6C`, drugiego zawodnika NULL, drugą komendę 0 i flagę 0. Połączono
istniejącą ocenę severity, recovery i injury risk, a następnie korekty i wybór
zdarzenia w pętli po ryzyku. Na tym wejściu nie zostaje wybrane zdarzenie;
oryginał wykonuje własny epilog i RET20, wracając do `006FB517`.
Wynik recovery ani decyzja o zdarzeniu nie są wejściami zastępczymi.

`006CFE10` występuje też wcześniej w tej samej pętli. Globalny breakpoint na
`006CFFBE` zatrzymywał wcześniejsze wywołanie i dawał inną arenę, mimo zgodnego
adresu. Poprawiono obie strony:

- Oryginał uzbraja checkpoint wyłącznie przy CALL `006FB512`. Wcześniejsze
  wywołania wykonują swoje rzeczywiste instrukcje bez zatrzymania.
- Port ma jawne `loop_checkpoint_caller=006FB512`, więc wcześniejsza ścieżka
  kierunku nie uznaje tego checkpointu za swój koniec.
- Tożsamość scenariusza zapisuje `checkpoint_caller`; bit 31 słowa CW w rekordzie
  korpusu przenosi tę kwalifikację. Dolne 16 bitów i faktyczny CW x87 pozostają
  niezmienione. Starsze korpusy mają ten bit wyzerowany.
- Mutacja usuwająca tę kwalifikację w scenariuszu `action-risk` jest wykrywana.

Callee nadpisuje pierwszy argument na stosie jako scratch. Źródło przy stopie
ryzyka jest więc sprawdzane z rzeczywiście używanego ESI; pozostałe argumenty
pozostają czytane ze stosu. Przy dalszym powrocie lokale ryzyka są pobierane
przez obserwator zachowujący rejestry i wykonujący skradzione instrukcje,
a potem porównywane z wynikiem portu. Przebieg bez obserwatora potwierdza
niezmienność stanu i RNG.

## Dalsze skutki

Osiągnięta ścieżka zapisuje `F576`, `8D4A`, zwiększa `source+1`, zwalnia
poprzedniego posiadacza `F582`, czyści `4786/1A7/source+29/source+19C`, zapisuje
`8ED6/8EB9/8EA6`, wylicza pogodowy faktor f32 i losowanie porównawcze,
a następnie odejmuje koszt od signed word `source+35`.
Zero-bound RNG nadal występuje w uporządkowanym śladzie wywołań, choć sam PRNG
nie musi się przy nim przesunąć.

PC24 i PC64 przechodzą do `006FCE73` po **477 wejść RNG**, bez różnic.
Nie zaliczono gałęzi perturbacji pozycji, aktywnego komentarza, dodatkowego
refresh ani przyjętego kandydata; pozostają jawne granice.

## Odtwarzanie i kontrole

- `research/fixtures/loop-selector-2026-10-27.zip`: **89 surowych plików,
  11 etykiet**, manifest SHA-256 i tożsamość EXE.
- `restore_loop_scenarios.py` odtwarza teraz cztery archiwa, zachowując
  różniące się lokalne pliki i regenerując korpusy z jawnym callerem.
- Łączne odtworzenie w pustym katalogu: **508/508 surowych i 255/255 plików
  replay identycznych**, także zachowanie różniącego się wejścia:
  `experiments/loop-selector-clean-restore-20261027.json`.
- Końcowy zestaw **218/218 PASS**: `experiments/regression-loop-selector-2026-10-27.json`.
  Pełna przebudowa dała 217 PASS i jednorazową awarię kompilatora Odin (-11)
  dla starszego `pc64_accept_score`; jego ponowna przebudowa dała PASS, a cały
  zestaw uruchomiony ponownie na tych binariach ma 218 PASS. Pierwszy raport
  zachowano w `experiments/regression-loop-selector-build-2026-10-27.json`,
  ponowienie w `experiments/regression-loop-selector-retry-2026-10-27.json`.
- Guards `action-risk`: **93/93 mutacji wykrytych**, w tym utrata callera.
- Guards `action-cost`: **92/92 mutacji wykrytych**.
- Raporty: `research/experiments/loop-choice-live-20261027-<kontynuacja>-result.json`;
  warianty mają prefiks `loop-choice-live-20261027-pc24/pc64`.

```sh
python3 tools/runtime_probe/restore_loop_scenarios.py
python3 tools/runtime_probe/replay_loop_graph.py loop-choice-live-20261027 --action-cost
python3 tools/runtime_probe/check_loop_continuation_guards.py loop-choice-live-20261027-action-risk
python3 tools/runtime_probe/check_loop_continuation_guards.py loop-choice-live-20261027-action-cost
```

## Nadal do wykonania

Najbliższy stop to **006FCE73**: dalsze gałęzie wykonania akcji, rzeczywiste
przekazanie piłki i końcowe skutki `006FAD40`, następnie powrót do `006FA250`
i dispatchera. Dalej pozostają pozostałe aktywowane granice, dokończenie kolejki
i korzenia. Zegar 6→7 i 22 wywołania energii dotyczą prefiksu, nie pełnego ticka.
**Punkty 3–4 oraz G2/G3 nadal są otwarte.**
