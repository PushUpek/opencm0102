# Wejście oceny nastawienia drużyny — 2026-10-28

Punkty3–4 i G2/G3 pozostają otwarte. Najdalszy sprawdzony scenariusz ma
**11 pełnych /12 podjętych /55 żądanych** korzeni, bez resetu. Nowa granica:
**`006E86D0` po8439 RNG**. Nie zwiększono liczby pełnych obiegów.

## Nowe połączenie

`006C54A0 → 006DF460 → 006E86D0`: oryginalna ocena nastawienia odczytuje
ratingi obu klubów, sprawdza match+8EA5 i szuka pierwszego aktywnego zawodnika.
Port odtwarza te odczyty i pięć rzeczywistych argumentów kolejnego helpera:
trener, staff zawodnika, klub, mode2 i signed WORD -1. Osiągnięte ratingi obu
klubów to10000. Nie dostarczono wyniku żadnego helpera jako wejścia.

Dane wymagane do tego początku były już w zrzucie: club+80 w130 B wycinku
rekordu read-only211 B oraz identyfikatory obu trenerów. Opcjonalny layout
`RST1` przyFF120 reprezentuje te jawnie typowane zależności. Odcinki team+12,
+1B,+2F,+33 są relokowane. Zewnętrzne rekordy zachowują aliasy. Stare
scenariusze zachowują swój historyczny layout i granicę `006DF460`.

Surowe siedem obserwacji ABI/WORD pozostaje w `identity.raw_dispatch_hex`.
`prepare_loop_entry_replay.py` oblicza z nich tożsamości wskaźników według
mapowania surowych rekordów i odtwarza plik dispatch. Żadna odpowiedź helpera
ani wynik ratingu nie trafiają do wejściowej areny jako rozwiązanie.
Brak descriptoru pozostaje granicą; zmiana jego sygnatury jest wykrywana.

[Raport oryginał/Odin](experiments/loop-commentary-paused-v3-20261027-direction-null-restart-rating-entry-calls55-result.json):
0 różnic w całej arenie1 MiB, uporządkowanym RNG i zainicjalizowanym ABI.
Powtórzenie i przebieg z obserwatorem identyczne. Wejście pozostaje
kontrolowanym syntetycznym wariantem V3, bez nowego pomiaru live.

```sh
PYTHONDONTWRITEBYTECODE=1 python3 tools/runtime_probe/replay_loop_graph.py \
  loop-commentary-paused-v3-20261027-direction-null --restart-rating-entry --calls 55
```

## Weryfikacja

- [159/159 scenariuszy pętli PASS](experiments/regression-phase4-loop-batch-2026-10-28.json).
- [17/17 celowych przekłamań wykrytych](experiments/loop-commentary-paused-v3-20261027-direction-null-restart-rating-entry-calls55-guards.json),
  w tym wszystkie argumenty, ratingi klubów, PRNG, budżet i brak grafuRST1.
- Archiwum komentarzy: **654 pliki/83 etykiety**; manifest audytu300 pozycji.
- [Czyste odtworzenie pięciu archiwów](experiments/loop-phase4-clean-restore-20261028.json):
  **1161 surowych/575 pochodnych identycznych**. Odmowa nadpisania różnego
  lokalnego pliku również potwierdzona.

## Zależności kolejnego helpera i kolektor

Ghidra8089, program `/older/cm0102.exe`, potwierdza:

- `006E86D0`: staff ID + seed `00DD7120`, relacja `005407E0`, dane zawodnika
  staff+61, opcjonalny trener+69 i istniejący port `00544410`.
- `005407E0`: kategoria `005408C0` wybiera właściwe WORDy9/11/13 z danych
  zawodnika; mieszane kategorie dzielą każdy składnik oddzielnie przez2.
- `005408C0`: klub, kraj klubu, narodowość, zgodność narodowości `0053D980`
  i warunkowe porównanie ratingu. Nie można podstawić zapamiętanej kategorii
  jako odpowiedzi tego grafu.
- `0053D980`: bezpośrednie narodowości i grupy krajów, a warunkowo dalszy
  lookup oraz zależności daty. Ten ostatni odcinek pozostaje poza kolektorem.

Nowy `capture_restart_context.py` zbiera surowy seed, próg staff i stałe krajów,
rekordy trenerów/klubów z ograniczonym przejściem po właścicielach, dane graczy,
dane menedżera i identyfikatory narodowości. Obsługuje aliasy i cykle; całość
rereaduje przed przyjęciem. Przekroczenie rozmiaru/głębokości odrzuca odczyt.
Nie deklaruje pełnego grafu warunkowego lookupu międzynarodowego ani późnych
tabel rozgrywek. Został podłączony przez `--restart-context` do kolektora
zatrzymanego wejścia i do osobnego zrzutu pauzy. Nowe wejście może od razu
zebrać również `--direction-context`.

[Kontrolowane sprawdzenie kolektora](experiments/restart-context-collector-check-20261028.json)
potwierdza cykl właściciela klubu, współdzielone rekordy, powtarzalność i
odrzucenie zmienionego seedu na końcowym rereadzie. To sprawdzenie kolektora,
nie pomiar meczu. Silnik breakpointów przeszedł self-test16 trafień i czyste
odpięcie po zmianie źródeł. Izolowana gra początkowo nie miała obiektu
meczu: skan60 299 656 B, zero kandydatów i błędów odczytu. Następnie uzyskano [nowe wejście live](LOOP-LIVE-ACTION11-2026-10-28.md).
Nie użyto danych ekranu wiadomości do uzupełnieniaV3.

## Samodzielny port ratingu zawodnika

`src/sim/records/player_rating.odin` odtwarza pełną arytmetykę `006E86D0` dla
jawnej domeny relacji: brak partnera, ten sam klub, kraj obu klubów lub ta sama
podstawowa narodowość. Wartość relacji jest obliczana z tożsamości i WORDów
surowych rekordów9/11/13. Dalsze międzynarodowe sprawdzenie narodowości jest
odrzucone, zamiast podstawiania odpowiedzi `005407E0`.

Zachowano 32-bitowe zawijanie seed+ID, signed reszty z dzielenia, signed byte
korekty wieku, dosłowny double0.01, zapis float32 przed dalszą arytmetyką,
wywołania istniejącego `working_staff_score` z polami17/18, wcześniejszy zwrot
current ability i końcowe signed WORD. Górne niezainicjalizowane bity rejestru
wyniku x86 nie są porównywane; caller używa AX.

[63 360 przypadków /0 różnic](experiments/player-rating-result.json): trzy
precyzje24/53/64, sześć grafów partnera, cztery tryby, osiem argumentów
ratingu, dziesięć profili pól i jedenaście seedów, w tym zawinięcia znaku.
Oracle wykonuje całą oryginalną funkcję i rzeczywiste helpery relacji/trenera.
Przebieg bez obserwatora i z obserwatorem jest identyczny. Cały korpus
powtórzono dwukrotnie. Rekordy i control word pozostają niezmienione; liczba
wywołań trenera23220 i relacji15840 jest niezależnie porównana. Wykryto6/6
przekłamań, w tym surową potential ability, seed i tożsamość narodowości.

Korpus znajduje się w [osobnym archiwum](fixtures/player-rating-2026-10-28.json).
`restore_loop_scenarios.py` odtwarza teraz również tę szóstą paczkę. Zarejestrowano
check `player_rating`; manifest ma301 pozycji. [Regresja159/159 pętli](experiments/regression-rating-loop-batch-2026-10-28.json)
pozostaje zielona po dodaniu portu. [Czyste odtworzenie sześciu archiwów](experiments/loop-rating-clean-restore-20261028.json):
1162 surowe/575 pochodnych identycznych; różny plik lokalny zachowany.

**Ten helper jest zweryfikowany osobno. Nie został jeszcze podłączony do
ciągłego scenariusza**, ponieważ V3 nie zawiera seedu i pełnych rekordów
trenerów wymaganych na tej ścieżce. Granica pętli pozostaje `006E86D0`,
11 pełnych korzeni. Przygotowanie nowego meczu w izolowanej kopii trwa.
