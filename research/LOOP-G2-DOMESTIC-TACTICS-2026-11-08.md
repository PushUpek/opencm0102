# G2 — krajowe wznowienie przy wyniku 0:3 (2026-11-08)

Nagrano nowy rzeczywisty odcinek Everton–Man Utd, `g2-live-20261108d`:
**60 pełnych obiegów**, zegar **496→568**, okres 990, wynik 0:3,
**46 202 losowania**, **120 pełnych próbek 40×446 bajtów**.
Oba końce mają zatrzymane, dwukrotne odczyty i kompletne rekordy ligi:
64-bajtowy obiekt oraz 107-bajtowy rekord rozgrywek. Przywrócono 6/6
instrukcji breakpointów i odłączono debugger. Surowy zapis nie zawiera
losowań renderera ani pomiarów szerokości; replay nie dopisuje fontów.
[Audyt próbek](experiments/g2-live-20261108d-full-players.json),
[audyt zależności ligi](experiments/g2-live-20261108d-domestic-input-audit.json).

## Sprawdzony fragment

Port wykonuje **35 pełnych obiegów**, zegar **496→538**, **27 030 RNG**.
Dalszy fragment obejmuje **27 039 RNG** i **71/71 próbek** kolejki oraz pól
fizycznych. Granica **0084B8B0** występuje w kolejnym obiegu, po dojściu
zegara do 539; następne natywne losowanie to **006C63E2**.
[Replay](experiments/g2-live-20261108d-gate-check.json),
[pełny fragment](experiments/g2-live-20261108d-prefix35-window.json),
[fragment do granicy](experiments/g2-live-20261108d-partial27039-window.json).

Osobny checker, skopiowany z niezmienionymi źródłami symulatora, porównał
wszystkie **17 840 bajtów każdej z 71 próbek**: pierwsza różnica `null`.
[Pełne rekordy](experiments/g2-live-20261108d-templates113-full-player-comparison.json).
[Mutacja](experiments/g2-live-20261108d-templates113-full-player-mutation.json)
wykrywa jeden zmieniony bit w próbce 1, graczu 0, polu +35; pochodny pakiet
przywrócono. Nie zmieniano surowego nagrania.

## Przeniesione ścieżki

- Odrzucony wybór bramkarza przechodzi do rzeczywistego przypadku 1
  dispatchera, z poleceniem 9 i istniejącym wywołaniem akcji.
- Przyjęcie podania na końcowej linii używa obu flag ról, ustawienia taktyki
  i portu `00600A50(club,0,1,0,0)` na rzeczywistym grafie i kalendarzu.
  Pola zawodników +F9 są typowanymi wskaźnikami; nie odgaduje się ich z bajtów.
- Tabela komunikatów odbioru obejmuje osiągnięte przypadki 19/33 i 41 oraz
  rzeczywisty skok bez komunikatu dla pozostałych poleceń. Przypadek 1 nadal
  zatrzymuje się przed nieprzeniesionym helperem.
- `006DF460` oblicza wpływ niezerowego wyniku i posortowanej tabeli ligi,
  serię zwycięstw/porażek z surowych dat, korekty reputacji, minuty i trenera.
  Osiągnięte pozycje obu klubów wynoszą co najmniej 5; gałąź potęgi rankingu
  pozostaje granicą. Nowa ścieżka jest ograniczona do PC53, zerowych flag
  dwumeczu oraz równych aktywnych składów. Nie przyjmuje wyniku helpera
  z nagrania jako wejścia.
- Opóźnienie wznowienia skaluje energię przeciwnej drużyny przez rzeczywisty
  `player+69`, z zachowaniem rozszerzonego iloczynu, progu i limitu 100.
  Oracle wykrył utratę znaku ujemnego zera; port zachowuje go teraz jawnie.

[Oracle trenera](experiments/restart-manager-2026-11-08.json): **81 920**
przypadków, oryginalne instrukcje i oryginalny CRT `pow`, pola 1..20, PC53,
równość końcowych bitów f64. [Oracle energii](experiments/restart-delay-energy-2026-11-08.json):
**491 520** przypadków, wszystkie podpisane bajty pola, opóźnienia 0..9,
64 wartości energii, PC24/53/64, równość f32 i pełny zakres zapisów gracza.
Oba sprawdzają CW/TOP, identyczne powtórzenie i odrzucenie mutacji jednego bitu.
To dowody osobnych bloków, nie dodatkowe obiegi żywego meczu.

Przygotowanie wejścia przydziela capability **113** wyłącznie zapisom
z kompletnym grafem ligi. Wskaźniki do fikstury, ligi, statystyk i osobnych
wierszy są normalizowane; katalog DOM1 nie zakłada ciągłości syntetycznych
adresów wierszy. Historyczne zapisy A/B/refresh zachowują capability 111;
[18 artefaktów przygotowania pozostaje identycznych](experiments/g2-domestic-prepare-compatibility-2026-11-08.json).
Starsze wejścia D w wariancie 112 zachowano osobno wraz z haszami.

## Pozostała granica i kolejne nagranie

`0084B8B0` formatuje nazwę trenera przez `0053DBA0` i porównuje ją dosłownie
z **Ruud Gullit**. W D są rekordy trenerów, lecz brak bajtów ciągów pod
wskaźnikami +4/+8/+C. Nie zastąpiono tego porównania identyfikatorem klubu,
znaną nazwą ani stałym fałszem. Dalszy replay zatrzymuje się jawnie.

Dodano opcję rejestratora `--restart-names`: surowe ciągi obu trenerów,
korzeń sesji, bieżącego człowieka i jego tabelę aliasów, z limitami oraz
powtórnym odczytem. Silnik breakpointów przeszedł self-test; próbne odczyty
na ekranie końca meczu nie zastępują zatrzymanego wejścia. Tych późniejszych
danych nie dołącza się do D. Kolejne rzeczywiste nagranie musi sprawdzić
kompletny odczyt nazw na obu zatrzymanych końcach.

Próba `g2-live-20261108c` przekroczyła pierwotny 180-sekundowy limit bramki
wejścia i nie zawiera zaakceptowanych obiegów. [Osobny raport odrzucenia](experiments/g2-live-20261108c-failed-acquisition.json)
sprawdza przywrócone instrukcje. D nagrano po zwiększeniu limitu serii do
600 sekund; C nigdy nie służy jako korpus replayu. Oryginalne źródła obu
rejestratorów zachowano oddzielnie, według ich zapisanych haszy.

**G2 pozostaje otwarta.** Nie porównano końcowej areny 60 obiegów ani nie
zamknięto złożenia ze skutkami okresów. Nie sumować 35 obiegów D z 50 A,
10 B lub 76 starszego nagrania. Osobne pomiary pełnych zawodników i brak
rozbieżności RNG nie zastępują tych kryteriów.

## Regresja

**492/492 core PASS**, **9/9 pakietów `make check` PASS**.
Pierwszy pełny build miał 490/492: oba nowe okna D wykryły różnicę kolejki
od wejścia obiegu 28. Pomiędzy obiegami caller zużywa separator `***`,
bez pomiaru szerokości i RNG; pomijanie całej obsługi wyświetlania z powodu
braku pomiarów pozostawiało błędny kursor i flagę oczekiwania.

Przygotowanie ma teraz jawny wariant `--templates-only`: teksty lokalnego,
haszowanego CFG, **zero glifów i zero metryk fontu**. Osiągnięty później
pomiar szerokości musi zostać odrzucony. Istniejący port obsługi kolejki
odtwarza cztery zapisane przejścia callera (po obiegach 28, 36, 40, 55);
każde zgadza się we wszystkich 216 bajtach. Nie przypisuje się niezmierzonym
tekstem natywnej weryfikacji fontu ani bajtów tekstu; dowodem są zapisane
przejścia kolejki, używające jawnych danych CFG.

Przebudowano **334/334** testy tego checkera i uruchomiono cały profil na
sprawdzonych kompilacjach. [Pełny profil](experiments/regression-g2-domestic-tactics-core-2026-11-08.json),
[pierwszy build z wykrytą różnicą](experiments/regression-g2-domestic-tactics-before-display-2026-11-08.json),
[przebudowa checkera](experiments/regression-g2-domestic-tactics-display-rebuild-2026-11-08.json),
[pochodzenie kompilacji](experiments/g2-domestic-tactics-build-provenance-2026-11-08.json).

## Utrwalenie

[Archiwum źródeł i danych](fixtures/loop-g2-domestic-tactics-2026-11-08.zip)
oraz [manifest SHA-256](experiments/loop-g2-domestic-tactics-archive-2026-11-08.json)
zachowują surowy D, odrzucony C, źródła ich rzeczywistego rejestratora,
warianty przygotowania i diagnostyki, korpusy nowych oracle i regresję.
Poprzednich dziewięciu archiwów nie nadpisuje się. Bez prywatnego EXE,
pliku zapisu gry ani bazy Ghidry.
