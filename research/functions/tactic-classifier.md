# Klasyfikator pozycji z siatek taktyki — 2026-10-15

Badany EXE: SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Port Odin: `src/legacy/tactics/classify.odin`, punkty wzorcowe w `reference.odin`. Potwierdzono wykonaniem oryginalnych instrukcji funkcje `0x005B3560`, `0x005B59A0`, `0x005B5A60`, `0x005B73A0`, `0x005B7E60`. Zakres: poprawne indeksy, punkty i siatki z lokalnych PCT oraz kontrolowanych kopii. Pełny loader i interfejs gry pozostają poza tym portem.

## Kolejność wyboru

1. `set_grid_point` zapisuje punkt dla slotu 0..10, stanu 0..1 i komórki 3×4. Punkt ma x 0..26, y 0..35. Pozostałe punkty muszą już spełniać te same zakresy (zapewnia to częściowy dekoder PCT).
2. Każdy stan jest porównywany z 31 wzorcami w kolejności tabeli `0x009CC368`. Dla 12 komórek sumowane są `abs(actual.x*9/27-reference.x*9/27)` i `abs(actual.y*12/36-reference.y*12/36)`. Dzielenie jest całkowite. Kandydat z bitem roli 2 ma dwukrotny koszt. Zachowywane są wszystkie minima, w kolejności tabeli.
3. Początkowo wygrywa stan o niższym minimalnym koszcie; przy równych kosztach stan 0. Następnie wyszukiwana jest obecna pierwsza maska w obu listach minimów. Jej znalezienie zachowuje tę maskę, nawet jeżeli drugi stan ma niższy koszt. Jeżeli występuje w obu listach, ostatni przeglądany stan 1 zostaje kotwicą.
4. Zmiana pierwszej maski ustawia marker tego slotu na 1. Markery pozostałych slotów mających dokładnie taką samą pierwszą maskę są zerowane. Przy braku zmiany markery pozostają bez zmian.
5. Druga maska pochodzi z listy minimów przeciwnego stanu. Pierwszeństwo ma maska identyczna z pierwszą, następnie pierwszy kandydat z tą samą stroną. Jeżeli żadna reguła nie pasuje, lista inna niż dwuelementowa oddaje pierwszego kandydata. Dla dokładnie dwóch kandydatów uśredniane są indeksy ról i stron, z zaokrągleniem w dół.

Wybór pierwszej/drugiej maski nie jest stałym przypisaniem do stanów 0/1. `Classification_Trace` udostępnia koszty, listy remisów, kotwicę i wybraną regułę, co pomaga badać nietypowe przypadki.

## Nietypowy remis z bramkarzem

Zwykłe rozdzielanie maski `0x0001` daje rolę GK i stronę centrum. Oryginalna gałąź uśredniania skanuje jednak surowe bity stron. Przy pierwszym kandydacie GK, bez bitów strony, zachowuje wcześniejszy indeks remisu kotwicy. Port odwzorowuje również to zachowanie.

Przykład odtworzony przez deterministyczny generator: globalny przypadek 3504 (licząc od zera), slot 9. Pierwsza maska zostaje `0x0408`, z kosztem stanu 0 równym 63. Lista minimów stanu 1 ma koszt 65 i kandydatów `[0x0001, 0x0104]`. Oryginał daje drugą maskę `0x0082`, a nie `0x0102`, które otrzymalibyśmy po zastosowaniu zwykłego domyślnego centrum GK. Zestaw porównań obejmuje ten przypadek.

Podsumowanie formacji także zachowuje oryginalne odstępstwo: `0x0802` i `0x0804` są mapowane na ten sam bit `0x400`. `formation_summary` sumuje bity przez OR i stosuje specjalne zamiany sygnatur z `0x005B59A0`.

## Weryfikacja

- [Punkty wzorcowe](../experiments/tactic-reference-result.json): 192 048 porównań, wszystkie poprawne maski poniżej 8192, oba stany i 12 komórek; zero różnic.
- [Klasyfikacja taktyk](../experiments/tactic-classifier-result.json): 6363 przypadki, każdy normalizuje 11 slotów. Porównano obie tablice masek, 11 markerów i podsumowanie formacji, łącznie 59 bajtów na przypadek; zero różnic. Zestaw obejmuje 40 oryginalnych PCT, 440 zmian drugiej maski, 2883 kombinacje wzorców oraz 3000 mieszanych/losowych siatek. Wystąpiły wszystkie cztery reguły wyboru drugiej maski, w tym 354 uśrednienia.
- [Sekwencje edycji](../experiments/tactic-actions-result.json): 101 sekwencji, 5320 operacji, zero różnic. Po każdej operacji porównano również wszystkie 1056 bajtów siatek, czyli 1115 bajtów łącznie. Test obejmuje każdy slot, stan i komórkę z czterema narożnikami i punktem środkowym, a także kolejne losowe edycje. Odnotowano 543 zmiany pierwszej maski, 87 zmian markerów innych slotów i 48 uśrednień.

Uruchomienie:

```bash
python3 tools/penalty_oracle/run_classifier.py
python3 tools/penalty_oracle/run_tactic_actions.py
```

Oba programy wykorzystują oryginalny kod x86 w prywatnej pamięci Wine/CrossOver. Nie uruchamiają entrypointu gry i nie zmieniają plików oryginału. Wyjątek, brak potwierdzenia zakończenia lub rozbieżność przerywają test; raport powstaje tylko po sukcesie. Parametry losowania, sumy wejść, wyjść i źródeł są zapisane w raportach.

## Granice zgodności

Oryginał zeruje też pole runtime `T+0x187F`. Harness asercją potwierdza to po każdej edycji, lecz częściowy model `Partial_Tactic` nie zawiera tego pola. W porcie podsumowanie formacji jest osobną funkcją obliczaną z pierwszych masek, a nie polem cache aktualizowanym w obiekcie.

Zestaw geometrii i sekwencji jest skończony. Nie stanowi dowodu dla wszystkich możliwych siatek ani dla niepoprawnych wejść oryginału. Nie potwierdzono nazw WIB/WOB, kółka/strzałki w działającym UI, końcowych pól PCT ani importu TCT. Port klasyfikatora nie oznacza jeszcze zgodności całego meczu.
