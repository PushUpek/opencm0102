# Losowość — strumień tabelowy i stan CRT

Badany EXE: SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Port: `src/sim/random/stream.odin`. Raport porównań: [random-result.json](../experiments/random-result.json). Implementacja jest deterministyczna dla jawnego stanu, tabeli, wejść i precyzji; nie odtwarza jeszcze kolejności losowań całej gry.

## Dwie współdzielone warstwy

| Adres | Nazwa w Ghidrze | Znaczenie |
| --- | --- | --- |
| 0x009469FA | cm_crt_lcg_seed | zapis 32-bitowego stanu CRT |
| 0x00946A04 | cm_crt_lcg_next | `state = state*214013+2531011` modulo 2^32; wynik `(state>>16)&32767` |
| 0x0090D0A0 | cm_random_seed | inicjalizacja kursora i przesunięcia tabeli przez dwa wyniki CRT |
| 0x0090CFC0 | cm_random_bounded | losowanie z ograniczeniem, używające tabeli, przesunięcia i CRT przy zawinięciu |

Stan CRT jest pod 0x00AD6C30, przesunięcie pod 0x00DE1F5C, bieżący wskaźnik tabeli pod 0x00DE1F60, a wskaźnik ostatniego elementu pod 0x00DE2798. W modelu Odin wskaźnik zastępuje indeks 0..50999.

Tabela zajmuje 51 000 wartości int32 od 0x00AA2454 do 0x00AD4130 włącznie, razem 204 000 bajtów. W tym EXE jej wartości mieszczą się w 0..65334. SHA-256 surowych bajtów: `e5e9bb21dfc27395f936a62d5dc2f3977b83f764a4d399fd8bbe0c8547a9e7c0`. Odczytywana lokalnie z sekcji PE na potrzeby porównań; oryginalna tabela nie jest dodawana do repozytorium.

## Inicjalizacja i losowanie

Inicjalizacja z niezerowym seedem zapisuje go do CRT, losuje indeks `crt_next()%51000`, następnie przesunięcie `crt_next()%65535`. W obu przypadkach wynik CRT jest najwyżej 32767, więc początkowy indeks należy do pierwszych 32768 miejsc. `seed_explicit` w Odin przyjmuje już rozstrzygnięty seed; nie odczytuje zegara.

Losowanie z bound=0 zwraca 0 bez jakiejkolwiek zmiany stanu. Inne wywołanie najpierw zwiększa indeks. Po przejściu poza ostatni element wraca do indeksu 0 i odświeża przesunięcie wynikiem CRT.

Dla bound od -65535 do 65535 włącznie, poza zerem, oblicza resztę `(przesunięcie+tabela[indeks])%bound`. Dla ujemnego bound neguje wynik reszty; zwracana liczba może więc być ujemna. Są to reguły oryginału, nie standardowy interfejs losowania 0..abs(bound)-1.

Większe bezwzględne granice używają ścieżki x87: reszta sumy modulo 65535 jest mnożona przez bound i binarną stałą `1/65535`. Oryginalna kolejność to najpierw mnożenie bound przez stałą, następnie przez resztę; każde mnożenie respektuje precyzję x87. Dokładna stała z 0x00970A70 ma postać `281479271743489 / 2^64`. Wynik jest obcinany przez `__ftol`, pobierane są dolne 32 bity, dodawana jest korekta z rekurencyjnego losowania i stosowane ograniczenie do bound-1. Mnożenie bound*10 przy wyznaczaniu granicy rekurencji oraz bound-1 mają oryginalną semantykę przepełnienia 32-bitowego. Ten wariant zwykle zużywa dwa elementy tabeli; liczba wywołań z bound=0 nie jest równa liczbie zużytych elementów.

Port używa dokładnych liczb dwójkowych i jawnie wybranego PC24/53/64. Nie polega na domyślnym f64 hosta. Tryb rzeczywistego meczu wciąż wymaga pomiaru.

## Seed z linii poleceń i zegary

Statycznie potwierdzono w 0x0081B890 wyszukiwanie tekstu `-seed` (stała 0x00A801D4), parsowanie kolejnej liczby formatem `%d` i przekazanie jej do inicjalizacji generatora. Jawny seed trafia też do globalnego pola 0x00DD7120. Jest to punkt zaczepienia do przyszłego uruchomienia kontrolowanego, a nie potwierdzona jeszcze sesja GUI.

Sprawdzenie wywołujących 2026-10-15: Ghidra wskazuje jedno bezpośrednie wywołanie wejścia 0x0081B890, pod 0x005CD0BD w 0x005CCCD0. Funkcja wywołująca najpierw obsługuje obrazy `logo.rgn`, `eidos.rgn` / `savechip.rgn` i `kio.rgn`, opcjonalne `intro1.wav` / `intro2.wav` oraz pętle komunikatów. Następnie przechodzi do parsowania seeda. Już przed tym wywołuje `cm_random_bounded(20)` przy wyborze obrazu. Zatem losowanie podczas intro może poprzedzać zastosowanie jawnego seeda; sam odczyt stanu procesu po jego uruchomieniu nie dowodzi, że parser został osiągnięty. Jedno bezpośrednie odwołanie nie wyklucza wywołań pośrednich. Nadal potrzebny jest ślad wykonania, aby przypisać konkretny snapshot do fazy przed/po inicjalizacji.

Bez poprawnie odczytanego argumentu wywoływana jest inicjalizacja z zerem. Wtedy 0x0090D0A0 korzysta z funkcji 0x00946EBB odczytującej czas lokalny/systemowy i strefę czasową. Przed parsowaniem `-seed` pole 0x00DD7120 dostaje dodatkowo wynik funkcji 0x00947299 opartej na `GetSystemTimeAsFileTime`. Ustawienie samego zegara jednej funkcji może więc nie wystarczyć do odtworzenia wszystkich źródeł zmienności.

## Współdzielenie i mapa wywołań

Ghidra wskazuje 3772 statyczne odwołania do `cm_random_bounded`. W umownym przedziale silnika meczu 0x006B2D60–0x0072B200 jest 1285 miejsc w 86 funkcjach: [mapa](../structures/random-match-callers.json). Zakres pochodzi z wcześniejszej wskazówki społeczności; samo położenie funkcji nie dowodzi jej roli. Nie są to liczby rzeczywistych wywołań podczas meczu.

Kod wywołuje CRT również bezpośrednio. Przykład 0x00686A70: pobiera `cm_random_bounded(30000)`, zapisuje nowy seed CRT zależny od pól obiektu i 0x00DD7120, wykonuje losowania CRT podczas przestawiania rekordów, a następnie ponownie ustawia CRT na wcześniej wylosowaną wartość+1. Podobne reseedowanie występuje w 0x0090DAE0. To nie jest przywrócenie starego 32-bitowego stanu. Porty tych procedur muszą zachować ich wpływ na CRT; wynik jest widoczny w strumieniu tabelowym najpóźniej przy kolejnym zawinięciu.

Inicjalizacja obiektu meczu 0x006B7F20 także ma wiele losowań warunkowych, zanim zacznie się właściwy przebieg spotkania. Zgodny seed i sam generator nie zapewniają zgodnego meczu bez takiej samej kolejności odczytów i zmian stanu.

## Wyniki porównań

`python3 tools/penalty_oracle/run_random.py`:

- 219 312 sekwencji;
- 3 800 031 wywołań generatora;
- 4 019 343 porównania pełnego stanu i wyniku, zero różnic;
- wszystkie niezerowe seedy 16-bitowe oraz każdy indeks tabeli;
- granice 0, ±1, ±65535, ±65536, INT32_MIN i INT32_MAX;
- deterministyczne seedy/granice 32-bitowe i długie przebiegi;
- trzy tryby precyzji x87, 57 zaobserwowanych zawinięć indeksu.

Oracle wykonuje oryginalne instrukcje, relokując wyłącznie opisane odwołania do danych w prywatnej pamięci. Pominięto wywołanie diagnostycznego formatowania tekstu seeda pod 0x0090D0C8; stos oraz algorytm pozostają zachowane. Nie wykonywano ścieżki seed=0 czytającej zegar. Nie uruchamiano entrypointu gry w tym eksperymencie. Raport zawiera sumy źródeł, wejść i wyników.

## Co pozostaje

Przechwycenie stanu i kolejności losowań podczas meczu, zidentyfikowanie wpływu komentarza/prezentacji, odtwarzanie reseedowań spoza strumienia, kontrola dodatkowych zegarów, zbadanie zapisu/odczytu stanu oraz zintegrowanie generatora z kolejnymi portami. Cały PRNG jako mechanizm arytmetyczny jest porównany; deterministyczny przebieg całego meczu pozostaje osobną bramką.
