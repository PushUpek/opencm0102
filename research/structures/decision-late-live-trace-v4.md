# Tracer ciągłego dispatchera — rozszerzenie v4

Granica: wejście `007110BB`, wyjście przed `00711A87` albo przed
`007139CB` z PUSH 1. Format dotyczy JSONL rejestratora
`run_decision_full_capture.py --late-gate`; binarny oracle DCP2 pozostaje
osobnym formatem.

Rekordy decision_entry/decision_exit zachowują match_hex, frame_hex, listę,
CW/status x87, stan PRNG i pełny strumień RNG po wyjściu. Nowe pola:

| Pole | Znaczenie |
| --- | --- |
| trace_version | 4 |
| frame_esp | Wejściowe ESP, pod którym odczytano logiczną ramkę |
| esp | Rzeczywiste ESP przy breakpointcie |
| exit_address | `00711A87` albo `007139CB` na wyjściu |
| stack_delta | 0 albo −4 względem wejścia |
| pushed_argument | 0 albo 1; dla wcześniejszej krawędzi odczyt z rzeczywistego stosu |
| ebx | Obserwacja pełnego rejestru |
| ebx_known_mask | `FF` albo `FFFFFFFF`, zależnie od losowania zegara |
| fixture_calls | Liczba powrotów z nowego `006D42A0` |
| context_calls | Liczba powrotów z nowego `006CE310(mode=1)` |

Dla wcześniejszego wyjścia ramkę odczytuje się spod frame_esp, a nie ESP−4.
PUSH 1 nie przesuwa więc sztucznie jej pól. Port wyznacza maskę EBX z własnego
przebiegu; nie używa obserwowanej maski jako wejścia.

Nowe miejsca RNG: `00711921`, `007119B5`, `007119BE`. Punkty helperów są
**po CALL**, w `007119DD` i `00711A0F`. Rejestrator wymaga w nich powrotu
ESP do wejściowej wartości. W kontrolowanej próbie breakpoint bezpośrednio
na CALL zaburzał sprzątanie stosu; wariant po powrocie usuwa tę rozbieżność.
Nie interpretujemy błędnego przebiegu obserwatora jako zachowania gry.

87 miejsc instrukcji jest tymczasowo uzbrajanych w izolowanym procesie.
Przy zakończeniu następuje odłączenie, a osobny Reader porównuje wszystkie
bajty sprzed i po rejestracji. Nie modyfikuje się pliku EXE ani rekordów meczu.

Kolektor wejścia rozszerza surowy graf zależności `00600A50`: dostępność i
właściciel także dla początkowego rekordu, skończone przejścia do rodziców,
dwordy kalendarza `+9ACE/+9A01` oraz source record `+5C`. Każdy odczyt ma
adres/rozmiar i trafia do snapshotu; plan jest fizycznie odczytany ponownie,
gdy wejście pozostaje zatrzymane. Bufor z poprzedniego wywołania służy
wyłącznie jako plan adresów, nigdy jako źródło poprzednich wartości.

`--require-late` jest odczytowym filtrem: wybiera wejściowy tryb 0 i zegar
co najmniej 880. Nie gwarantuje przejścia dalszych strażników ani aktywnego
helpera; pokrycie mierzy się z rzeczywistych zdarzeń i metryk wyjścia.
Nie nadpisuje zegara, taktyki, wyniku, atrybutów ani PRNG.

Samodzielny replay Odin wylicza cały odcinek od wejścia i porównuje ramkę,
netto stan meczu/zawodników/cache, listy, EBP/BL/znane bity EBX, oba wyjścia,
rzeczywisty stos i wszystkie uporządkowane RNG. Starsze tryby rejestratora
pozostają osobnymi opcjami. Pokrycie kontrolowane i live raportuje się osobno.
