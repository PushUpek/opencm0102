# Odbicie, powrót do pętli i odzyskanie piłki — 2026-10-28

Punkty 3–4 oraz G2/G3 pozostają otwarte. Ten sam proces oryginału i jeden
`Match_State` dochodzą w piątym wywołaniu `006B98C0` do **`006FAB59` po 3869
uporządkowanych RNG**. Kończą się nadal cztery wywołania, piąte jest częściowe,
przy żądaniu 55. Porównanie obejmuje całą arenę 1 MiB i końcowy stan PRNG.

Wejście V3 pochodzi ze stabilnego zrzutu zatrzymanej gry. Są to syntetyczne
wywołania korzenia w prywatnej kopii kodu oryginału, bez nowego pomiaru live.
Wcześniejsza obserwacja live obejmuje 394 RNG. Nie jest to odbiór G2/G3,
55 ukończonych jednostek ani 20 akcji jednej klasy.

## Nowe niezależne porównania

Prefiks etykiety: `loop-commentary-paused-v3-20261027-`.
Wszystkie poniższe próby żądają 55 wywołań; wykonują 4 pełne i 5. częściowe.

| Sufiks | RNG | Pierwsza granica |
| --- | ---: | --- |
| `intercept-event-calls55` | 3671 | `006F605B`: wynik helpera zdarzenia |
| `intercept-message-calls55` | 3671 | `006F6ACC`: przed komentarzem `213E` |
| `intercept-placement-calls55` | 3682 | `006CDA13`: po ustawieniu piłki, przed follow-up |
| `deflection-complete-calls55` | 3720 | `006F40D9`: przed komentarzem `1F46` |
| `loose-recovery-calls55` | 3866 | `006FA490`: selektor akcji |
| `selection-target-calls55` | 3869 | `006FAB59`: przed wywołaniem akcji 9 |

Każda próba powtarza oryginał identycznie i sprawdza, że wyłączenie obserwatorów
nie zmienia stanu ani losowań. Osiągnięte i zainicjalizowane wartości ABI są
porównywane na checkpointach; końcowy stary strażnik `006FA490` nie eksportuje
ABI. Tam porównanie obejmuje pełną arenę i RNG, a tabela diagnostyczna jest pusta.

Próby uszkadzania oczekiwań: placement **114/114**, deflection **15/15**,
recovery **7/7**, selection-target **14/14** wykrytych zmian. Raporty `*-guards.json` zachowują szczegóły.

## Połączone moduły

- Wspólny adapter `006CFCA0 -> 006E9540` z rzeczywistym rekordem sędziego,
  aktualizacją `F5BA` i jednym stanem RNG, używany przez odbiór i przechwyt.
- Przyjęty przechwyt: brak zdarzenia, próg zależny od odległości i intensywności,
  liczniki zawodnika, komentarz `213E`, zmniejszenie `4782` o 300.
- `006CD770`: zwolnienie posiadacza, rozrzut piłki, tablica kierunków z centrum
  203, faza, liczniki stron i pętla zawodników. Następnie rzeczywisty in-bounds
  `006CD490`, busy przechwytującego i zapis jego komendy 36.
- Powrót zaakceptowanego przechwytu przerywa skan, czyści `1A5/1A6` i kończy
  pierwotną akcję wynikiem false. Nie uruchamia ścieżki oczekującego odbioru.
- Późniejszy ruch zawodnika na swobodną piłkę: obrót, rzeczywista kolejka `1F46`,
  `006F0630`, premia +4 i powrót do wspólnej pętli.

Skorygowano starszy blok `action_result`: oryginał `006CD92B..006CD994` przechodzi
raz przez dwie drużyny, zamiast dwóch przejść przez obie; `006CD7BB SETE` wybiera
stronę 1 przy losowaniu 0. Uaktualnione ręczne przypadki odzwierciedlają te
instrukcje; nie są dodatkowym pomiarem oryginału. Istniejące trzy checkery
result/follow/chain przeszły ponownie (8/9/5 przypadków).

## Poprawka niezależnego narzędzia

Obserwator kolejki pozostawiał aktywną zgodę po powrocie z uprzednio obsłużonego
komunikatu. Nowa próba pokazała, że pozwalało to oryginałowi przejść przez jeszcze
niepodłączony `1F46`, podczas gdy port prawidłowo zatrzymywał się wcześniej.
`leave_commentary` zeruje zgodę przy powrocie z pojedynczego wywołania. Po tej
poprawce oryginał i port zatrzymały się przy tym samym RNG 3720 i rzeczywistym
callerze `006F40D9`; dopiero osobny profil `loose-recovery` wykonał tę kolejkę.
Sześć profili rare/event/message/placement/deflection/recovery i siedem
wcześniejszych profili carrier/action7 powtórzono na poprawionym narzędziu.

## Osiągnięta gałąź selektora i następna praca

Wywołanie selektora pochodzi z `00711F2E` (adres powrotu `00711F33`),
aktor po normalizacji `20006FA8` (zawodnik 23), parametry `(0, 0)`.
Dane odczytano w oryginale i zapisano jako `selection_entry` w raporcie
`loose-recovery-calls55`. Zawodnik strony 1 stoi na (4,11), kierunek 194.
Osiągnięta gałąź wylicza cel przez RNG(5), RNG(3), RNG(3), bez korekty środka,
zwiększa busy i przekazuje siedem rzeczywistych argumentów do akcji 9.
Wszystkie argumenty porównano niezależnie przy `006FAB59` po 3869 RNG.
Pozostałe rodziny kierunku/pozycji nadal zatrzymują się przy `006FA490`.

Następna granica to wywołanie `006FAD40` dla komendy 9 przy `006FAB59`.
Należy podłączyć tę rodzinę oceny/wykonania oraz powrót do `006FA490`, a następnie
powtórzyć scenariusz bez resetowania. Dekompilację selektora odczytano z
GhidraMCP 7.0.0 na 8089 i zachowano w `build/selection-action-ghidra.json`. Gałęzie bramkarza, zdarzenie
true oraz wyjście odbitej piłki poza boisko nadal mają jawne granice.

## Odtwarzalność i regresje

Piąte archiwum zawiera **396 surowych plików / 50 etykiet**.
Czyste odtworzenie wszystkich pięciu archiwów: **903 surowe pliki i 449 replay
identyczne**, zmienione lokalnie pliki zachowane. Dowód:
`experiments/loop-deflection-clean-restore-20261028.json`.
Pliki EXE źródłowy i izolowany nadal mają SHA-256
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`,
a `build/runtime-game/test.sav` pozostał bez zmian.

Raport zbiorczy core: **267 unikalnych sprawdzeń PASS**,
`experiments/regression-deflection-core-2026-10-28.json`.
Wszystkie **128 scenariuszy pętli** przeszły jednym świeżo skompilowanym checkerem
`-o:speed`, z hashami aktualnych źródeł, każdego wejścia i pełnymi wynikami:
`experiments/regression-deflection-loop-batch-2026-10-28.json`.
Pozostałe 138 checkerów ukończyło wcześniejszy przebieg sekwencyjny (log zachowany),
a końcowy `dispatch_phase_cost` odbudowano osobno i przeszedł 1536 wierszy.
Przebieg sekwencyjny przerwano, aby uniknąć ponownej kompilacji tego samego
checkera dla każdego korpusu; zbiorczy raport jawnie wskazuje te trzy źródła.
Nie jest to raport jednego zakończonego wywołania standardowego runnera.
Dodatkowy raport najnowszego selektora i poprzedniej granicy:
`experiments/regression-selection-target-2026-10-28.json`.
