# Wznowienie zdarzenia 6 w 33. obiegu (2026-11-05)

[Poprzedni etap](LOOP-CARRIER-PHASE-2026-11-04.md) zatrzymywał pętlę
przy `006C6297`. Teraz 33. obieg przechodzi przez przygotowanie wznowienia
i dochodzi do pierwszej akcji w kolejce zawodników. Na `00710AAF`
obie wersje mają zgodną arenę 1 MiB i **25 253 losowania w tej samej
kolejności**. Wykonano **32 pełne obiegi z 33 podjętych przy budżecie 55**.
W ostatnim obiegu wykonano aktualizacje energii i kondycji 22 zawodników.

## Wznowienie i korekty

Piłka jest na (5, 4) po stronie atakującej 1. Odległość od bramki jest
mniejsza niż 5, więc `006C68D6` kieruje zdarzenie 6 do `006C4820`.
Osiągnięta gałąź strony 1 na `006C4AD4` ustawia zawodników z surowych
tablic taktycznych i uwzględnia warianty rozmieszczenia z osobnymi
losowaniami. Wykonuje 30 losowań przed selektorem.

Na `006C49DF` selektor otrzymuje argumenty (1, 6, 0).
Wynik `20007BDA` na `006C49E4` pochodzi z obliczenia oceny
A1 minus kwadrat odległości dla aktywnych kandydatów. Wybrany wykonawca
przejmuje piłkę, ustawia kierunek ku (4, 1) i dostaje wartość 200 w polu
`019C`. Osiągnięty kierunek na wejściu do dispatchera wynosi 177.

Porównanie po wznowieniu wykryło dwie rozbieżności w arenie przy już
zgodnym RNG. Kierunek strony 1 korzystał z błędnej współrzędnej
docelowej. Zegar pętli korzystał z wartości sprzed dopisanej przez
przygotowanie zwłoki. Po korekcie pętla pobiera zegar z areny po
przygotowaniu. Na wejściu do dispatchera ma wartość 48.

## Weryfikacja

| Profil restart6 | Zgodne losowania | Punkt zatrzymania |
|---|---:|---|
| dispatch | 24 780 | `006C68D6` |
| layout | 24 810 | `006C49DF` |
| taker | 24 810 | `006C49E4` |
| resume | 25 253 | `00710AAF` |

Cztery porównania dały identyczne powtórzenia oryginału i potwierdziły
neutralność obserwatora. W kolejności tabeli wykryto odpowiednio
118/122/121/122 celowych przekłamań. Liczby nieaktywnych deskryptorów
wyniosły 2/2/2/2. Pełna partia regresji pętli przeszła **293/293**.
Czyste odtworzenie zweryfikowało 2254 plików
surowych i 1119 pochodnych oraz ochronę
lokalnego pliku o innej zawartości. Archiwum komentarza zawiera
1745 plików i 220 etykiet, a wspólny
rejestr zawiera 436 kontroli.

## Następna gałąź

Wpis tablicy stanu 6 prowadzi do `00710E14`. Przy aktualnej odległości
od bramki oryginał przechodzi do wyboru z selektorem 55 na `00710F21`.
Kolejne porównanie powinno objąć wynik `006C6A30`, próg oceny 2000
i przekazanie argumentów komendy 55 do `006FA250` na `00710F81`.
Trasę sprawdzono w Ghidrze dla `cm0102.exe` oraz w śladzie oryginału
za punktem `00710AAF`.

Scenariusz wykorzystuje wcześniej zapisane wejście z dołączonym
kontekstem kalendarza, klubów i historii. Ten wynik potwierdza
kontynuację w izolowanym replayu. Odbiór live punktów 3–4 i bramek G2/G3
pozostaje otwarty. Licznik obiegów nie mierzy liczby akcji klasy G3.

[Wyniki, skróty i pochodzenie wejścia](experiments/restart6-integration-20261105.json)
