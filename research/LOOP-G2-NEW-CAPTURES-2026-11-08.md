# G2: ponowne użycie zrzutów G4

Okno `g4-live-20261108n` przechodzi teraz **14 pełnych obiegów zamiast 10**:
zegar **932 → 946**, **10 508 uporządkowanych losowań**, **28/28 próbek
pierścienia** i **28/28 próbek dodatkowych pól stanu**. Te ostatnie obejmują
40 bajtów `player+10A` i 216 liczników komórek, nie całe rekordy zawodników.
[Pochodzenie okna](experiments/g4-live-20261108n-prefix14-window.json),
[test](experiments/g4-live-20261108n-prefix14-check.json).

Dłuższy replay przechodzi jeszcze część obiegu 14: **11 038 RNG**, 29/29
próbek pierścienia i dodatkowych pól, 12 zgodnych zdarzeń akcji. Zatrzymuje
się na **`006D0980`**, przy rejestracji zdarzenia. Zrzut nie zawiera
rejestru zdarzeń na wejściu; nie podstawiono pustej listy.
[Pełny raport](experiments/g4-live-20261108n-gate-check.json).

To dodatkowe okno końcówki meczu. Nie łączyć jego obiegów z innymi meczami
w jeden ciągły przebieg. Krótsze okno zachowuje początkową arenę, ale nie
ma własnej końcowej areny ani rejestru; checker podaje `full_arena=false`.
**G2 pozostaje otwarta.**

## Zmiana w porcie

`loop_accept_defender` wymagał grafu kierunku jeszcze przed wykonaniem
prefiksu `006E9820`. Tymczasem prefiks może zwrócić AL=0 bez odczytu
tego grafu. Dalej `005C6710` tylko odczytuje dane: nie zmienia pamięci
i nie losuje. Wynik może jedynie zmniejszyć korektę o 1. Nieudana akcja
albo komenda bez tej korekty daje ten sam widoczny wynik dla obu odpowiedzi.

Adapter dopuszcza teraz brak grafu dla tego wywołania. Model wykonuje
niezależne obliczenia i zatrzymuje się, jeśli sukces rzeczywiście wymaga
nieznanej korekty. Nie zgaduje wartości globali ani odpowiedzi helpera.
Dotychczasowy tryb zatrzymania przed kontekstem pozostaje obsługiwany.
Przy odroczonym wymaganiu `006E9B8A` oznacza brakującą zależność: prefiks
RNG może już obejmować późniejsze, niezależne losowania. Nie jest to
porównanie ramki na oryginalnym PC `006E9B8A`.

Rozszerzony checker nadal zgadza się z oryginalnym x86 w **98 304
przypadkach / 218 094 losowaniach**. Dodatkowo każdy przypadek sprawdza
oba możliwe wyniki warunku: **95 130** kończy się bez potrzeby grafu,
**3 174** zachowuje granicę. Porównanie obejmuje rekordy graczy, wyniki,
zmiany prefiksu i uporządkowane RNG; sama wewnętrzna korekta nie jest
wynikiem wywołania `loop_accept_defender`.
[Raport](experiments/action-direction-context-lazy-2026-11-08.json).

## Korekta przechwytywania

`0xFF100` to obszar **syntetycznej areny replayu**, nie adres bloku
oryginalnego meczu. Usunięto dodany w sesji G4 odczyt `match+0xFF100`
i wstrzykiwanie jego bajtów do areny. Poprawna ścieżka już istnieje:
`capture_direction_context.py` czyta `0xAE2C74`, `0xAE2378`, opcjonalny
rekord kontekstu i klub fikstury; prepare buduje z nich token `0x31524944`.
Nowe zrzuty G4 nie zawierają tych rekordów, bo nie użyto właściwej flagi.
Nie da się uzyskać ich historycznych wartości z sąsiedniej pamięci meczu.

Próbki `p10a` i `cellcounts` są teraz sprawdzane także w zwykłych krótszych
seriach, gdy zapis je zawiera. Wcześniej checker wykorzystywał je tylko
w trybie pełnego meczu. Nie są wejściami obliczeń silnika.

## Pozostałe pomiary i granice

- `e`: nadal 1 pełny obieg / 1 635 RNG; `006D0980`.
- `i`: nadal 4 pełne obiegi / 3 993 RNG.
- `l`: 679 RNG w pierwszym obiegu; pełny obieg nieprzeszedł.
- `m`: nadal 2 pełne obiegi; prefiks RNG wzrósł z 2 424 do **2 428**,
  po czym model zatrzymuje się na potrzebnym kontekście `006E9B8A`.
- Dawny `full-regulation`: **176 obiegów / 139 199 RNG / 353/353 próbek**,
  nadal granica `006EECB0` bez pełnego kontekstu refreshu tego pomiaru.
- `gates-live-20261107-refresh`: nadal pierwsza różnica w obiegu 55,
  `00711EFC`, 5386 zamiast 5322. Oryginalny wybór na stanie wyeksportowanym
  z portu daje również 3386; skorygowano błędne założenie o podwojeniu
  wyniku do 1693 w [diagnostyce](LOOP-G2-00711EFC-2026-11-07.md).

Próba diagnostycznego odtwarzania pojedynczych obiegów w prywatnym x86
z podstawioną obsługą komentarzy nie daje ciągłego dowodu: część gałęzi
zatrzymują granice oracle lub niepełne relokacje. Nie jest liczona jako
walidacja live ani zwiększenie zgodnego prefiksu.

## Walidacja i odtwarzanie

`make check`: dziewięć pakietów. Pełny profil core: **459/459 PASS**.
Końcowy przebieg używał binarek zbudowanych w tej sesji; wszystkie testy
wykonano ponownie po korekcie listy wejść nowego testu.
[Regresja](experiments/regression-g2-new-captures-core-2026-11-08.json).
Self-test tracera: 16 trafień, poprawne odłączenie kontrolowanego procesu.
Odwrócenie jednego bitu pierwszej próbki `p10a` zostało wykryte kodem 3
przed pierwszym obiegiem ([test mutacji](experiments/g4-live-20261108n-prefix14-physical-mutation.json)).
Gra nie była wznawiana ani zmieniana; dalsza praca korzysta z zapisów,
zgodnie z wyborem użytkownika.

```sh
python3 -B tools/runtime_probe/check_loop_series_capture.py g4-live-20261108n
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py g4-live-20261108n 14
python3 -B tools/audit/run_checks.py --only loop_g4_live_20261108n_prefix14 --hash
python3 -B tools/runtime_probe/replay_loop_choice_state.py gates-live-20261107-refresh build/g2-root55-choice-94
```

Pierwsze polecenie ma oczekiwany kod 3: wykrywa granicę poza krótszym
oknem. Pozostałe kończą się kodem 0. Wejścia i raporty:
[archiwum](fixtures/loop-g2-new-captures-2026-11-08.zip),
[manifest SHA-256](experiments/loop-g2-new-captures-archive-2026-11-08.json).
