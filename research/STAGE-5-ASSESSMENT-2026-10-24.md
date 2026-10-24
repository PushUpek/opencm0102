# Szacunek postępu stage-5 — 2026-10-24

## Wniosek

Około **30%**, przy orientacyjnym zakresie **20–40%**. To szacunek inżynierski zakresu prac, a nie zmierzone pokrycie instrukcji, prawdopodobieństwo sukcesu ani procent pozostałego czasu. Zastosowany model wag daje29,25%; wynik celowo zaokrąglamy, bo samych wag i ocen nie znamy z taką dokładnością.

Punktem odniesienia jest punkt5 w[PLAN.md](PLAN.md): własny silnik meczu bez GUI i dokładne porównanie pełnych przebiegów z oryginałem. Zgodnie zM10 w[STAGE-5-TODO.md](STAGE-5-TODO.md) minimalnym odbiorem są dwa jawnie wybrane pełne mecze. Nie podnosimy procentu za liczbę plików, przypadków testowych ani kolejnych podpunktów tej samej funkcji.

## Metoda

Każdy kamień otrzymuje wagę w całym etapie i szacunkowy stopień wykonania. Wagi odzwierciedlają znaczenie zakresu dla działającego i zgodnego meczu, nie liczbę checkboxów. Wybór akcji, ich wyniki i przepisy mają razem45% wagi. Integracja i odbiór mają osobne punkty, żeby poprawność pojedynczych helperów nie oznaczała automatycznie gotowego silnika.

| Kamień | Zakres | Waga | Szacunkowo wykonane |
|---|---|---:|---:|
| M1 | Scenariusze i ślad | 10% | 70% |
| M2 | Stan wejściowy i inicjalizacja | 10% | 35% |
| M3 | Zegar i przejścia okresów | 10% | 20% |
| M4 | Decyzje, pozycje i posiadanie | 20% | 45% |
| M5 | Podania, pojedynki, strzały i bramki | 15% | 15% |
| M6 | Przepisy i zdarzenia szczególne | 10% | 10% |
| M7 | Stan zawodników w trakcie meczu | 10% | 40% |
| M8 | Zakończenie i przekazanie wyniku | 5% | 5% |
| M9 | Zintegrowany silnik bez GUI | 5% | 5% |
| M10 | Dwa pełne porównania zgodności | 5% | 0% |

Ocena ważona: `Σ(waga × stopień wykonania) = 29,25% ≈ 30%`. Zakres20–40% wynika z niepełnego rozpoznania dalszego grafu, nierównych kosztów integracji i ograniczonego pokrycia live. Nie jest to statystyczny przedział ufności.

## Uzasadnienie poszczególnych ocen

- **M1:** Powtarzalne oracle, tracery, replay i mutacje dla ograniczonych granic. Brak pełnego śladu meczu.
- **M2:** Rozbudowane porty atrybutów, taktyk i adapterów migawek. Brak zintegrowanego tworzenia stanu przed pierwszą akcją.
- **M3:** Pomiary zegara, pauzy i dwóch granic okresów. Pełny scheduler i kolejność aktualizacji pozostają otwarte.
- **M4:** Geometria, cache, pełny caller wyboru006C6A30 i coraz dłuższy dispatcher. Nowy selektor celu i wykonanie kolejnej akcji nadal nie są kompletne.
- **M5:** Sprawdzony helper oceny strzału i częściowe ścieżki akcji. Brak spójnych ciągów podań/pojedynków/bramek i ich wszystkich skutków.
- **M6:** Wybrane predykaty i fragmenty zdarzeń/rekordów. Brak kompletnego cyklu wznowień, fauli, kartek, spalonych i dodatkowych okresów.
- **M7:** Mocny port odświeżania atrybutów. Brak połączonych zmian, zmęczenia i ocen w działającej pętli meczu.
- **M8:** Pewne obserwacje oryginału i pomocnicze aktualizacje. Brak własnego pełnego zakończenia spotkania.
- **M9:** Kod symulacji wydzielony wsrc/sim i narzędzia konsolowe. Brak programu rozgrywającego pełny mecz; wpływ prezentacji na cały PRNG otwarty.
- **M10:** Nie ma dwóch pełnych meczów rozegranych przez port i zgodnych zdarzenie po zdarzeniu z oryginałem.

## Co mamy mocne

- PRNG i arytmetykę zgodną z x87 dla badanych domen. Sam generator porównano na3 800 031 wywołaniach, ale nie zamyka to kolejności losowań całego meczu. [Kontrakt](functions/random-stream.md).
- Pełny caller odświeżania atrybutów i jego zależności, potwierdzone oracle/replay oraz rzeczywistymi wejściami w udokumentowanych granicach. [Historia i bieżący zakres](PROGRESS.md).
- Wybór006C6A30, geometrię, cache i wiele elementów dispatchera. W najnowszym ciągłym eksperymencie52 przypadki/4809 RNG są zgodne, w tym6 wybranych celów; dalszy006CFE10 nie jest jeszcze wykonywany przez ten port. [Raport](experiments/decision-execution-tail-result.json).
- Normalne ścieżki helpera oceny strzału00700BD0, a nie cały cykl bramki/wznowienia. [Kontrakt](functions/shot-score-port.md).
- Nową klasyfikację i końcową punktację celu: osobne korpusy po24576 przypadków oraz ciągły tail24576/0 z148791 RNG. Klasyfikacja live32/0 z65 RNG i czystym odłączeniem. [Kontrakt](functions/action-target-tail.md),[raport live](experiments/target-classify-live-result.json).

To są wartościowe, wielokrotnie używalne fundamenty. Nie są atrapami wyników helperów. Ich ograniczenia dotyczą domeny, połączenia w całość i niepokrytych ścieżek.

## Co najbardziej ogranicza procent

1. Brak kompletnej, własnej pętli tworzącej i rozgrywającej cały mecz.
2. Brak pełnego połączenia decyzja→wykonanie→zmiana stanu→następna decyzja dla głównych rodzajów akcji.
3. Niepełne skutki rozgrywki: posiadanie, bramki, wznowienia, przepisy i stan zawodników.
4. Brak pełnego startu/końca oraz scenariuszy odbiorczych porównywanych przez cały mecz.

Żaden zM1–M10 nie ma jeszcze zamkniętej całej bramki odbiorczej. Nie oznacza to0% wykonanej pracy; te kamienie mają częściowe, niekiedy silnie zwalidowane zależności. Liczba zamkniętych bramek jest inną miarą niż powyższa ocena zakresu.

Sparingi Bayern–Man Utd iHSV–Man Utd przebiegły w oryginalnym CM sterowanym przez nasze narzędzia. Nie są dwoma meczami rozegranymi przez silnik Odin i nie zaliczająM10. [Obserwacja autonomiczna](experiments/autonomous-selector-series-result.json).

## Zakresy, których nie należy nadmiernie wliczać

- Warsztat badawczy, automatyzacja okna gry i diagnostyka CrossOver przyspieszają pracę, lecz same nie implementują meczu.
- Raylib/GUI i pełna lokalizacja nie są warunkiem odbioru stage-5 wedługPLAN.md. Losowania lub efekty prezentacji liczą się tylko wtedy, gdy wpływają na zgodność symulacji.
- Aktualizacja dnia, pełne leczenie/trening i sezon należą zasadniczo do stage-6. Wybrane funkcje kolejki/zdarzeń mogą być potrzebne w zależnościach meczu; liczymy tylko wykazane powiązanie z tym celem.
- Brak rzeczywistego zdarzenia81 jest konkretną luką walidacji, a nie dowodem braku całej obsługi kontuzji ani miernikiem pozostałej części etapu.
- Tysiąc nowych kombinacji testowych istniejącego helpera zwiększa pewność jego poprawności, ale nie musi zwiększać zakresu funkcjonalnego stage-5.

## Co najbardziej podniesie gotowość

Największy kolejny przyrost da złożenie spójnej sekwencji akcji z trwałymi skutkami i następnym krokiem, a potem pionowego przebiegu od inicjalizacji do końca meczu. Dalsze warianty formatterów i rzadkich ścieżek CRT warto wybierać wtedy, gdy blokują ten przebieg. Nie zmieniono automatycznie kolejności istniejącego TODO; to rekomendacja wynikająca z audytu.

Ponownie ocenić procent po pierwszym własnym przebiegu meczu i po pierwszym pełnym porównaniu. Dopiero wtedy będzie znany praktyczny koszt integrowania dotychczasowych portów i skala pozostałych rozbieżności. Na podstawie samego30% nie wyznaczamy terminu zakończenia.
