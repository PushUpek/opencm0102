# G2 — nowe nagranie Man Utd–Blackburn i pełne rekordy zawodników

Na polecenie użytkownika nagrano nowy mecz w działającej izolowanej kopii
CM (`cm-analysis`, Windows PID 1208, `build/runtime-game/cm0102.exe`).
Przejście do następnego meczu odbyło się przez GUI; nagranie uzbrojono na
widocznym ekranie „Kick Off”, Man Utd–Blackburn, 4 września 2001.
Nie uzupełniano starszych zrzutów późniejszym stanem gry.

## Co rzeczywiście nagrano

`g2-live-20261108a` ma **165 pełnych zwykłych obiegów**, zegar **1→218**,
okres 495, **126 724 losowania wewnątrz pętli** i **22 losowania wywołującego**.
Pierwsze uchwycone wejście ma zegar 1. Tracer zakończył się bez błędu,
sprawdzono przywrócenie **6/6 stałych breakpointów**, a debugger odłączono.

Wszystkie **330 wejść/powrotów** zawierają teraz pełne **40×446 = 17 840
bajtów rekordów zawodników**, poza dotychczasowymi próbkami `p10a`, liczników
komórek i pierścienia komentarzy. Tracer zapisuje bufor, który już wcześniej
odczytywał do `p10a`; nie dodano breakpointu ani dodatkowego odczytu gry.
Długości, projekcja `p10a` i zgodność pierwszej/ostatniej próbki z dwukrotnie
odczytanymi zatrzymanymi migawkami są sprawdzone.
[Audyt pełnych rekordów](experiments/g2-live-20261108a-full-players.json).

Zebrano **315 rekordów wejściowych** i **3319 rekordów oznaczonych jako
read-only**, w tym odświeżanie, recovery/wybór, kierunek, restart z seedem
i trenerami, kalendarz, świat/kluby/aliasy/story oraz rzeczywisty rejestr
zdarzeń. Są to ograniczone grafy obsługiwane przez kolektory; nie oznacza to
pokrycia każdej możliwej zależności nieprzeportowanego kodu. Odczyty były
powtarzane w zatrzymanym korzeniu. Rejestr ma 30 wpisów początkowych.

Po nagraniu z tego samego procesu odczytano dwukrotnie niezmienne teksty
renderera i metryki fontu 5: **191 szablonów**, **78 glifów**. Odtworzone
**72 szerokości** oraz **22 tokeny RNG** renderera są zgodne z pomiarem.
Nie podstawiono zmierzonych szerokości jako wejść wyniku.
[Zasoby renderera](experiments/g2-live-20261108a-formatter-context.json).

## Co pokazał replay

To inny mecz niż starsze okno i z 26 pełnymi obiegami. Nowy replay ma:

- **16 pełnych obiegów**, zegar **1→17**, **12 515 RNG**, **32/32 próbek**;
- dalszy prefiks **13 099 RNG**, **33/33 próbek**, granica **00706CBA**
  w obiegu o indeksie 16, przed natywnym `00706D5F`;
- brak rozbieżności uporządkowanego RNG przed tą granicą.

**G2 pozostaje otwarta.** Osiągnięte zatrzymanie dotyczy niepodłączonej
ścieżki wyniku strzału (`value` 1/14/15 w `loop_shot_outcome_commentary`),
a nie braku wcześniej wskazanych danych wznowienia lub kierunku.
[Raport replayu](experiments/g2-live-20261108a-gate-check.json).

Osobna kopia diagnostyczna checkera, z niezmienionymi źródłami symulatora,
porównała **wszystkie bajty rekordów zawodników** w osiągniętych **33
próbkach**: **zero różnic**. Normalizacja obejmuje wyłącznie pola wskaźników
z istniejącego manifestu przygotowania; początkowy blok zgadza się z areną
replayu. Nie zgadywano adresów ani nie korygowano stanu.
[Pełne porównanie](experiments/g2-live-20261108a-full-player-comparison.json).

Celowa zmiana bitu przy `player 0 +35` w drugiej próbce pakietu porównania
została wykryta. Surowe nagranie pozostało nietknięte, a pakiet po teście
przywrócono i zweryfikowano hashem.
[Test mutacyjny](experiments/g2-live-20261108a-full-player-mutation.json).
Nie jest to porównanie całej areny ani pozostałych 149 obiegów portu.

Między każdym natywnym powrotem i następnym wejściem w tym nagraniu pełne
rekordy zawodników są identyczne. Zmiany tych rekordów w badanym oknie
następują wewnątrz obiegów. Nie wskazuje to jeszcze przyczyny historycznej
różnicy `00711EFC` w innym meczu i nie wyklucza zmian innych obiektów.

## Pochodne okna i regresja

Dodano sprawdzenia `loop_g2_live_20261108a_prefix16` oraz
`loop_g2_live_20261108a_partial13099`. Dla krótszego okna używany jest dokładny
początkowy pakiet rejestru, bez końcowego stanu listy z obiegu 165. Pośredni
końcowy rejestr nie był nagrany i nie jest porównywany.
[Pochodzenie pakietu rejestru](experiments/g2-live-20261108a-registry-prefix-input.json).

**479/479 core PASS**, bez błędów, brakujących danych lub pominięć.
Źródła symulatora oraz 477 poprzednich plików binarnych pozostają zgodne z
poprzednim manifestem kompilacji. Zbudowano nową parę sprawdzeń, a następnie
wykonano cały profil z hashami wejść na zweryfikowanych plikach binarnych.
[Regresja](experiments/regression-g2-fresh-capture-core-2026-11-08.json),
[nowe okna](experiments/g2-live-20261108a-windows-check.json).
Rejestrator przed podłączeniem przeszedł test 16 breakpointów na procesie
fixture. Faktyczny format pełnych rekordów zweryfikowano na nowym nagraniu.
Składnia narzędzi Python, hash oryginalnego EXE i `git diff --check` poprawne.

## Odtwarzanie

```bash
python3 -B tools/runtime_probe/audit_full_player_capture.py g2-live-20261108a
python3 -B tools/runtime_probe/check_loop_series_capture.py g2-live-20261108a
python3 -B tools/runtime_probe/prepare_loop_prefix_window.py g2-live-20261108a 16
python3 -B tools/runtime_probe/prepare_loop_partial_window.py g2-live-20261108a
python3 -B tools/runtime_probe/prepare_registry_prefix_input.py g2-live-20261108a
python3 -B tools/runtime_probe/compare_full_player_capture.py g2-live-20261108a --repeat
python3 -B tools/audit/run_checks.py --only loop_g2_live_20261108a_prefix16 --only loop_g2_live_20261108a_partial13099
```

Pierwsze uruchomienie porównania diagnostycznego wykonuje się bez `--repeat`;
ponowienie wymaga identycznej zachowanej kopii źródeł. Canonical i diagnostyczny
pełny replay kończą się kodem 3 na jawnej granicy strzału, a dwa pochodne
sprawdzenia kodem 0. Materiał i raporty są zapisane w pakiecie
`research/fixtures/loop-g2-fresh-capture-2026-11-08.zip`.
[Manifest archiwum](experiments/loop-g2-fresh-capture-archive-2026-11-08.json).
Pakiet zawiera źródłowe zrzuty, renderer, okna i narzędzia. Nie zawiera
prywatnego EXE gry ani wszystkich starych korpusów całego profilu core.
