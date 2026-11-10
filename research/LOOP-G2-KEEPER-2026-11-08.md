# G2 — wynik strzału i 50 obiegów nowego nagrania (2026-11-08)

**G2 pozostaje otwarta.** Ten krok zwiększa zgodny ciąg z 16 do **50 pełnych
obiegów** Man Utd–Blackburn, zegar **1→56**. Porównanie obejmuje **39 026 RNG
obiegów**, cztery osobno odtworzone losowania renderera oraz 100 próbek kolejki
i pól fizycznych. Dalszy fragment ma **39 031 RNG / 101 próbek** i naturalną
granicę **006DF8A0**, przed zegarem obiegu o indeksie 50. Następne natywne
losowanie jest na **006C5717**. Liczby nie są sumowane z innymi meczami.

[Replay](experiments/g2-live-20261108a-gate-check.json),
[pełne okno](experiments/g2-live-20261108a-prefix50-window.json),
[fragment](experiments/g2-live-20261108a-partial39031-window.json).

## Rzeczywista poprawka stanu

Pełny zapis zawodników ujawnił błąd, którego wcześniejsze próbki `p10a` nie
obejmowały: na powrocie z obiegu 16 ocena zawodnika 9 wynosiła w porcie 6540,
a w grze 6284, przy wejściowym 6214. Różnił się bajt `+36`; całe słowo jest
pod `+35`. Nie było w tym miejscu rozbieżności RNG.

Oryginalne `00703CA8` maskuje **DL**, a `00703CC4` maskuje **AL**. Górne bity
wartości −1 pozostają ustawione: `FFFFFF4C + 400 = 220`. Port używał 476.
Dla wyników 14/15 bonus jest dzielony przez dwa (110); dla rzutu karnego
są to odpowiednio 400 i 200. Nowy kernel jest używany zarówno przez wspólny
prefiks, jak i starsze adaptery obrony/przechwycenia strzału.

Oryginalny fragment `00703C88..00703CE6`, z jego własnym FTOL, przeszedł
**196 608 przypadków**, PC24/53/64, z wszystkimi początkowymi słowami oceny,
rotacją wyników 1/14/15 i komend, przepełnieniem słowa/licznika oraz kontrolą
całego rekordu zawodnika. Powtórzenie identyczne, mutacja wyniku odrzucona,
CW/TOP zachowane. [Oracle bonusu](experiments/shot-target-bonus-2026-11-08.json).
To kontrolowane wejścia fragmentu, nie dodatkowe obiegi live.

## Drugi błąd: ocena bramkarza i starsza rozbieżność

`007008EF` zapisuje wynik losowania, gdy argument RNG nadal zajmuje stos.
Natywne `+2C` oznacza w tym miejscu pierwotne `+28`: wynik nadpisuje lokalną
wartość bazową. Prawdziwe `+2C` zachowuje początkowy atrybut wariancji. Port
używał umiejętności zamiast wyniku losowania, a następnie zastępował atrybut
wariancji tym wynikiem. Oba działania poprawiono.

Nowe kernele porównano z oryginalnymi `007008CF..00700919` oraz
`00700AB4..00700B88`: **196 608 przypadków**, wszystkie signed word umiejętności,
różna wariancja, poprawne skrajne i pośrednie wyniki kontrolowanego RNG,
PC24/53/64, oryginalny FTOL, identyczne powtórzenie i wykryta mutacja.
[Oracle oceny](experiments/shot-keeper-rating-2026-11-08.json).

W starszym `gates-live-20261107-refresh` znika rozbieżność `00711EFC`,
wcześniej na losowaniu 44 554. Zgadza się **76 pełnych obiegów**, zegar
**0→114**, **60 339 RNG obiegów**, dalej **61 076 RNG / 153 próbki**.
Pierwsza granica jest teraz **006FAF59**, następny natywny RNG **006FB495**.
W starym nagraniu nie ma pełnych rekordów zawodników ani końcowej areny;
nie przenosimy na nie dowodu 101 pełnych próbek z nowego meczu.
[Replay](experiments/gates-live-20261107-refresh-gate-check.json),
[76 obiegów](experiments/gates-live-20261107-refresh-prefix76-window.json),
[dłuższy fragment](experiments/gates-live-20261107-refresh-partial61076-window.json).

## Dodane kontynuacje

- `00706CBA`: iloraz wyniku strzału i oceny bramkarza, dwa zapisy f32 oraz
  premia +2 w trybie 2/8 przy ilorazie **≤68**. Osobno odtworzono rozłączne
  flagi bramkarza `>260` / `>375` z `0070241B`.
- Natywny oracle: **197 088 przypadków**, wszystkie signed word wyniku strzału,
  różne oceny/konteksty bramkarza i jawne pary progów, PC24/53/64, dwa identyczne
  przebiegi, mutacja, CW/TOP i brak zapisu do gracza/meczu. Uwzględniono
  szeroki zakres f32 i ujemne zero. [Oracle](experiments/shot-keeper-ratio-2026-11-08.json).
- Zapisana reakcja bramkarza `61 < ratio ≤ 71`: bonus, komentarz, zajętość,
  obliczone umieszczenie piłki i powrót dispatchera. Pozostałe gałęzie zachowują
  jawne granice; nie podano natywnego wyniku pomocniczego jako wejścia.
- Dozwolona bramka po bramkarzu kieruje do istniejącego portu wyboru celu
  z wariantem 1 (`00711E3F → 006FA490`).
- Komentarz ruchu `1F54` przy `006F36BD` korzysta z rzeczywistej geometrii.
- Opcjonalny komentarz `1F43` przy strzale bez obrońcy honoruje piąty argument
  i predykat `0070A8C0`; po komentarzu oryginał pomija dodatkowy RNG10.
- Tor poziomy na linii bramkowej przechodzi ten sam skan siatki co oryginał.
- Dla niecelnych wyników 5/6/7 dodano osiągnięte gałęzie komentarzy 201E/201F
  i wyjścia piłki, zachowując granice przed pozostałymi warunkami/losowaniami.

Archiwalny fragment 13099 zatrzymuje się nadal na swoim końcowym jawnym
punkcie `00706CBA`. Nie zmienia to wcześniejszych obiegów ani ciągłego replayu.

## Pełne rekordy zawodników i granice dowodu

[Diagnostyczny checker](experiments/g2-live-20261108a-keeper-validated-full-player-comparison.json)
porównał **101/101 próbek po 17 840 bajtów**: 40 kompletnych rekordów po
446 bajtów. **Pierwsza różnica: null**. Źródła symulatora są kopiowane bez
zmian do osobnej kompilacji; dodatkowe porównanie korzysta wyłącznie z jawnej
normalizacji pól wskaźnikowych manifestu wejścia. Kolejka i uporządkowane RNG
również zgadzają się do tej granicy.

[Kontrola mutacji](experiments/g2-live-20261108a-keeper-validated-full-player-mutation.json)
wykryła zmianę jednego bitu `sample=1 player=0 field=035`. Zmieniano wyłącznie
pochodny pakiet porównania i odtworzono jego oryginalny SHA; surowy zapis jest
nienaruszony. Starsza diagnostyka `keeper` zachowuje rzeczywistą różnicę oceny,
a `keeper-bonus`, `keeper-direction`, `keeper-announce` i `keeper-medium` kolejne
punkty postępu. Nie są osobnymi nagraniami.

Nie porównano jeszcze końcowej pełnej areny ani końcowego rejestru po 165
obiegach. Krótsze okna mają tylko początkowy, rzeczywiście zapisany rejestr;
nie wytworzono pośredniego końcowego stanu. Wartości całej areny nie są
uznawane za zgodne na podstawie samych rekordów graczy.

## Pozostała granica

`006DF8A0` to krajowa gałąź taktycznego przygotowania wznowienia (równe pola
klubów `+53`). Obecny port obsługuje wcześniej osiągniętą gałąź różnych krajów.
W surowym wejściu są rekord fikstury i podstawy grafu ligi, ale przygotowanie
nie typuje jeszcze `team+37`, a dalszy kod używa obiektu ligi i tabeli
statystyk klubów przez `004A4850`. Należy rozdzielić dane już zapisane od
niezarejestrowanych zależności, przed użyciem ich w ciągłym replayu.
Starsza rozbieżność wyboru `00711EFC` została usunięta w opisanym replayu;
pozostają dalsza kontynuacja starego okna oraz końcowa arena i skutki okresów.

## Odtwarzanie

```bash
python3 -B tools/runtime_probe/check_loop_series_capture.py g2-live-20261108a
python3 -B tools/runtime_probe/compare_full_player_capture.py g2-live-20261108a --revision keeper-validated --repeat
python3 -B tools/runtime_probe/check_full_player_mutation.py g2-live-20261108a --revision keeper-validated
python3 -B tools/audit/run_checks.py --only loop_g2_live_20261108a_prefix50 --only loop_g2_live_20261108a_partial39031 --only shot_keeper_ratio --only shot_target_bonus
```

Pełny replay kończy się kodem 3 na opisanej granicy; pochodne sprawdzenia
kończą się kodem 0. Kolejne uruchomienie mutacji zastąpi jej raport
i pochodny dump.

**486/486 core PASS**, bez błędów, brakujących korpusów lub pominięć;
**9/9 pakietów `make check` PASS**. Pełna kompilacja miała dwa odrzucenia
wiązania kontekstu refresh w nowych oknach starszego meczu. Przyczyną były
argumenty odziedziczone z historycznego okna wersji 110; nowe korpusy mają
wersję 111. Poprawiono wyłącznie te dwie ścieżki w manifeście, po czym
wykonano cały profil z hashami na tych samych kompilacjach. Pochodzenie
zapisanych fingerprintów, hashy binarnych i źródeł checkerów zweryfikowano.
[Regresja](experiments/regression-g2-keeper-core-2026-11-08.json),
[kompilacja przed poprawką argumentów](experiments/regression-g2-keeper-core-before-context-fix-2026-11-08.json),
[pochodzenie kompilacji](experiments/g2-keeper-build-provenance-2026-11-08.json).

Materiał jest utrwalony w `research/fixtures/loop-g2-keeper-2026-11-08.zip`;
[manifest archiwum](experiments/loop-g2-keeper-archive-2026-11-08.json).
Zawiera źródła symulatora, trzy korpusy natywnych fragmentów, dane nagrania,
pochodne okna i diagnostykę. Nie obejmuje prywatnego EXE ani wszystkich
historycznych danych całego profilu core. Poprzednie archiwa zachowano.
Oryginalne źródła akwizycji nowego meczu, sprzed rozszerzenia rejestratora,
dołączono osobno z ich pierwotnymi hashami.
