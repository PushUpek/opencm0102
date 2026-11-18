# G2 — własny wybór formacji, 2026-11-18

**G2 pozostaje otwarta.** Port przechodzi pierwszą rzeczywistą zmianę
zawodnika, wybór kapitana i nowej formacji w kroku495. Kończy521 pełnych
obiegów do clock664; następna jawna granica to00700ADF w częściowym521.
Nie ma jeszcze własnego FT ani porównania końcowej areny.

| Dowód17a | Wynik |
|---|---|
| Pełny replay134 do jawnej granicy |521 pełnych obiegów,402565 zgodnych RNG z częścią521|
| Pełne rekordy40×446B oraz kolejka |1043 próbki bez różnic, ostatnia to wejście521|
| Kompletne okno521 |402004 RNG,1042 próbki zawodników/kolejki,exit0|
| Własna przerwa |root380,status4,clock495,period990|
| Natywny zapis |788 pełnych obiegów,1576 próbek,0 luk RNG; niezmieniony|

## Implementacja

Adapter134 wiąże17 domyślnych i28 niestandardowych szablonów6371B,
45 wierszy statystyk40B oraz3 surowe wiersze źródłowe145B. Wszystkie
pochodzą z tego samego wstrzymanego wejścia17a. Indeksy źródłowe są danymi
początkowymi; wybraną formację oblicza port. Żaden wynik oceny, wybór
oryginału, późniejsza pozycja zawodnika ani wynik RNG nie jest wejściem.

006E0230 buduje macierz7×5 z dwiema najlepszymi ocenami i wybiera pierwszy
szablon o największej własnej ocenie. Korzysta z wcześniej niezależnie
sprawdzonych modeli oceny8C1/8800, równowagi i szablonu. Dla8C1 oryginał
przekazuje NULL jako argument live-player;8800 nadal otrzymuje gracza.
Wywołania obserwatora zachowują kolejność efektów oceny.

Po skopiowaniu szablonu6371B port wykonuje przechwyconą ścieżkę006DDAB0
bez menedżera, następnie własny przydział10 zawodników pola. Zapis slotu
i odświeżanie każdego zawodnika są przeplatane w kolejności składu.
Zewnętrzny stan tymczasowy trenera jest przywracany; ocena stylu działa
na osobnej kopii własnego stanu, bez zmian areny ani RNG.

Oryginał zeruje AL przed powrotem006E0C51; ta ścieżka nie emituje2007.
Przejście ze stylu3/4/5 na neutralny emituje natomiast2138 nawet przy NULL
menedżera. Przejście ze stylu1 z aktywną flagą emituje213A i aktualizuje
znacznik czasu. Dodatkowo006F936B podłącza istniejący model komentarza
po odbiorze głową; jawny checkpoint nadal zatrzymuje wykonanie.

## Raporty

- `experiments/g2-formation-20261117a-coach134-context.json`: pochodzenie i SHA256 wejść.
- `experiments/g2-formation-20261117a-coach134-gate-check.json`: kolejność RNG, akcje, komentarze i jawna granica.
- `experiments/g2-formation-20261117a-formation134-follow-full-player-comparison.json`:1043 pełne próbki,exit3 zgodnie z niezaimplementowaną granicą.
- `experiments/g2-formation-20261117a-coach134-prefix521-window.json`: kompletne okno źródłowe.
- `experiments/g2-formation-20261117a-formation134-prefix521-full-player-comparison.json`:1042 pełne próbki,exit0.
- `experiments/g2-formation134-core-regressions-2026-11-18.json` oraz `g2-formation134-packages-2026-11-18.json`: regresje i9 pakietów.

Regresja: **552 PASS /7 KNOWN-RED /0 FAIL**,9 pakietów PASS.
Archiwum27: `fixtures/loop-g2-formation-choice-2026-11-18.zip`; poprzednie26
pozostają niezmienione. Manifest zawiera SHA256 wejść, źródeł i członków.

## Dalej

00700ADF ustawia flagę ponownej reakcji bramkarza i wykonuje kolejne
losowania. Należy odtworzyć flagę oraz zachowanie wszystkich wywołujących,
a następnie ponownie sprawdzić pełne rekordy i kolejkę. Sam zgodny prefiks
nie zamyka G2. Starszy16a oraz archiwa1–26 pozostają odrębnymi dowodami;
nowych danych17a nie dopisujemy do wcześniejszych sesji.
