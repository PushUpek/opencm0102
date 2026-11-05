# Pełny kierunek odbioru i selektor fazy 4 — 2026-10-28

Punkty 3–4 i G2/G3 nadal otwarte. Nie zwiększono liczby pełnych korzeni:
**7 ukończonych / 8 podjętych / 55 żądanych**. Nowe jawne warianty syntetyczne
przechodzą od brakującego kontekstu do **`006FAF21` po 6108 RNG**. Arena 1 MiB,
uporządkowane losowania i zainicjalizowane argumenty zgodne z prywatnym oryginałem.

## Nowe połączenia

- Pełny `006CFC60 → 006E9820` wykorzystuje istniejący port helpera, w tym tabelę
  taktyk, argument rodzica -1 i surowy graf kontekstu `005C6710`.
- Zapis grafu w arenie jest jawny (`DIR1` przy `FF100`): kontekst jest obecny
  albo jawnie NULL, liczba klubów jest dostarczona. Brak opisu zachowuje wcześniejszą
  granicę; nie jest interpretowany jako zmierzony NULL.
- Osiągnięty powrót AL=0 przechodzi przez odbiór i kolejne wywołanie dispatchera.
- Gałąź dispatchera `007134D8` dochodzi do callera `007137A7` selektora.
- Selektor fazy 4 dla osiągniętej domeny: side1, y<6, x2..6, kąt181..220,
  p10B!=0, variant0. Komenda92, cztery RNG(2), cel i korekta midpoint są obliczane
  ze stanu. Busy i siedem argumentów zgodne, potem wspólna ocena do `006FAF21`.
- Checkpoint tej gałęzi ma osobny zakres w bit27 nagłówka korpusu. Nie zatrzymuje
  wcześniejszych akcji9. Test usunięcia tego zakresu wykrywa błędne zatrzymanie.

## Pochodzenie wejść

Archiwalne V3 nie zawierało `00AE2C74` ani `00AE2378`. Nowe wejścia są osobnymi,
**kontrolowanymi rozszerzeniami syntetycznymi**, nie uzupełnionym pomiarem V3.
Cały stan meczu i PRNG pozostaje V3. Global kontekstu jest jawnie konstruowany:
NULL lub rekord wskazujący fixture club. Liczba klubów579 jest jawnym parametrem
konstrukcji. Bajty fixture club pochodzą ze wcześniej przechwyconych rekordów.
Źródło, metoda i zmienione zależności są zapisane w `input_provenance` każdego raportu.

Generator: `tools/runtime_probe/prepare_loop_direction_variants.py`.
Przykład: `python3 tools/runtime_probe/prepare_loop_direction_variants.py
loop-commentary-paused-v3-20261027 null --club-count 579`, następnie
`python3 tools/runtime_probe/replay_loop_graph.py
loop-commentary-paused-v3-20261027-direction-null --selection-phase4-score --calls 55`.
Generator odmawia nadpisania istniejącego wejścia.

| Wariant i etap | RNG | Granica | Pełne / podjęte |
| --- | ---: | --- | --- |
| null, receive-direction-complete | 6031 | `006F7974` | 7 / 8 |
| same-club, receive-direction-complete | 6031 | `006F7974` | 7 / 8 |
| null, receive-direction-return | 6100 | `006FA490` | 7 / 8 |
| null, selection-phase4 | 6104 | `006FAB59` | 7 / 8 |
| null, selection-phase4-score | 6108 | `006FAF21` | 7 / 8 |

Raporty mają prefiks `research/experiments/loop-commentary-paused-v3-20261027-direction-`.
Wynik0 i wyjścia1/2 helpera kierunku są porównane. Wyjście0 jest obserwowane
wyłącznie przy niezerowym wyniku: na osiągniętej gałęzi AL=0 pozostaje niezapisanym
lokalnym bajtem rodzica. Nie jest używane jako odpowiedź wejściowa.

## Rzeczywisty proces gry

Uruchomiono jedną izolowaną kopię z `build/runtime-game`, załadowano roboczy
`test-loop-temp27.sav`. Brak płyty rozwiązano przez zamontowanie istniejącego
`/Users/pushupek/Documents/cm-01-02/CM0102.iso` tylko do odczytu. Gra potwierdziła
płytę i zakończyła ładowanie zapisu. Nie zapisywano gry.

[Odczyt grafu procesu](experiments/direction-context-process-20261028.json):
niezerowy global kontekstu, rekord kontekstu8 B i liczba klubów579, dwukrotnie
identyczne. **To ekran wiadomości załadowanego zapisu, nie wejście pętli meczu.**
Tych rekordów nie podstawiono do starego V3. Brak nowego pomiaru root/live.
Nowy kolektor `capture_direction_context.py` jest podłączony opcjonalnie do
`capture_paused_loop.py --direction-context`; `--match` pozwala użyć adresu
nowego meczu zweryfikowanego skanerem zamiast starego adresu z referencji.

## Weryfikacja i dalsza praca

- [145/145 scenariuszy pętli PASS](experiments/regression-selection-loop-batch-2026-10-28.json),
  jeden świeży checker, hashe wszystkich wejść i źródeł. Nie jest to nowy pełny
  przebieg całego profilu core.
- Guards: score23/23, target16/16, return8/8, nonnull-complete11/11.
  Obejmują PRNG, arenę, ABI, zakres fazy4 i obecność opisu kontekstu.
- Piąte archiwum: **542 pliki / 69 etykiet**, w tym źródła kontrolowanych wariantów.
  [Czyste odtworzenie pięciu archiwów](experiments/loop-selection-clean-restore-20261028.json):
  **1049 surowych / 519 pochodnych identycznych**; różniący się lokalny plik zachowany.
- Następny blok: ranking komendy92 od `006FAF21`, następnie jej rzeczywiste skutki
  i powrót do callera `007137A7`. Osobno pozostaje nowy kompletny zrzut na wejściu
  meczu z grafem kontekstu. Obecny odczyt ekranu wiadomości go nie zastępuje.
- Nadal brak55 ukończonych jednostek i dowodu20 akcji jednej klasy bez resetu.
