# Pełny wybór z rzeczywistego meczu — 2026-10-20

Oryginalny EXE: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Mecz: Arsenal–Barnsley, 21 lipca 2001, Highbury. Pomiar od pauzy w 3. minucie;
po odłączeniu tracera gra zatrzymana w 5. minucie, 0:0.

## Wynik

Sześć rzeczywistych wywołań `006C6A30`: cztery wybory zwycięzcy, dziesięć
propozycji i 107 zdarzeń RNG. Samodzielny Odin odtwarza wynik, cztery bajty
wyjściowe, tożsamość kandydata, stare/nowe oceny propozycji, punkty wejścia
kandydatów `006C6EF0`, zapis `match+8EB2`, wszystkie losowania w kolejności
(z miejscem, kandydatem, zagnieżdżeniem, granicą, wynikiem i stanami PRNG)
i końcowy stan PRNG. Zero różnic, dwa identyczne powtórzenia Odin.
13 rodzajów celowych uszkodzeń wyniku/śladu wykrytych.

Wejścia pochodzą z surowych rekordów, tabel i relacji odczytanych przy
wstrzymanym zdarzeniu debuggera na wejściu funkcji. Nie dostarczamy portowi
wyników helperów ani przechwyconych ocen. Kolektor ponownie odczytuje cały
zestaw zależności, aby sprawdzić jego stabilność. Tracer odłącza się po limicie;
wszystkie 20 obserwowanych bajtów instrukcji porównane przed i po pomiarze.

Kontrolowany test tracera: sześć wywołań oryginalnego kodu, 85 zdarzeń RNG,
dwie propozycje, zero różnic z Odin; bazowe i obserwowane wykonanie mają
identyczne wyniki, pełną arenę i PRNG. Nie jest to dodatkowy pomiar live.

Rzeczywiste pole `+4D` wynosiło około 8–10 tys., przekraczając wcześniejszą
sztuczną granicę 5000. Dekoder dokładnej liczby f32 na skali `2^-64`
obsługuje teraz moduł do 32768; wzór i rundowania pozostały te same.
Osobny oracle początkowych ocen został rozszerzony o te wartości.

## Uruchomienie i artefakty

```
python3 tools/runtime_probe/run_choice_capture.py --self-test
python3 tools/runtime_probe/run_choice_capture.py --label NOWA-ETYKIETA --calls 6
# Przy zweryfikowanym ekranie meczu: utwórz build/NOWA-ETYKIETA.arm i wznów mecz.
python3 tools/runtime_probe/check_choice_capture.py choice-live-20261020
```

- `research/experiments/choice-live-20261020-result.json`: wynik, mutacje, hashe portu i wejść.
- `research/experiments/choice-live-20261020-capture-result.json`: tożsamość akwizycji i tracera.
- `research/experiments/choice-live-tracer-self-test.json`: kontrolowany test tracera.
- `build/choice-live-20261020.*`: ślad, tożsamość procesu i potwierdzenie przywrócenia instrukcji.
- `build/choice-live-20261020-K.{snapshot,input,odin,repeat}.json` oraz `.table.bin`: wejścia i replay.

Dowód obejmuje zmierzone pełne wywołania wyboru, nie cały dispatcher ani cały
mecz. Integracja dispatchera do `00711442` ma osobny syntetyczny oracle.
Zapisy meczu porównujemy jako stan netto; nie jest to ślad każdej instrukcji zapisu.
