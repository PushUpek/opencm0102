# Plan analizy CM 01/02

## Cel i zakres

Odtworzyć zachowanie algorytmów CM 01/02 w Odin na podstawie analizy konkretnego pliku wykonywalnego, danych i eksperymentów z oryginałem. Docelowa zgodność obejmuje także zaokrąglenia, losowość i istotne błędy oryginału. Nie zakładamy, że dekompilacja odtwarza źródła ani że wszystkie systemy uda się wiernie odtworzyć.

Pierwszy cel: jeden niewielki algorytm odtworzony w Odin, z udokumentowaną zgodnością. Następnie pełny przebieg pojedynczego meczu, aktualizacja dnia i sezon. Interfejs oraz zgodność zapisów gry są osobnymi zakresami; nie blokują badania algorytmów.

## Technologia i architektura docelowa

- Język implementacji: Odin.
- Warstwa aplikacji: raylib — okno, rysowanie interfejsu, wejście, tekstury i dźwięk.
- Model świata, algorytmy, czas gry i PRNG pozostają niezależne od raylib. Symulacja działa również w programie konsolowym do testów różnicowych i wielosezonowych.
- Interfejs raylib odczytuje stan modelu i wysyła polecenia użytkownika. Odświeżanie ekranu, liczba klatek i czas rzeczywisty nie sterują wynikiem symulacji.
- Komentarz meczowy, animacje i dźwięki korzystają ze zdarzeń silnika; ewentualna losowość prezentacji ma osobny stan, chyba że analiza oryginału wykaże zależność wymaganą do zgodności.
- Ekrany przeglądarki bazy i późniejszej gry powstają w raylib. Szczegółowy wygląd i sposób budowy kontrolek ustalimy osobno.

## Zasady dowodowe

- Każde ustalenie ma źródło, wersję/SHA-256 EXE, adres funkcji lub lokalizację danych i poziom pewności.
- Statusy: hipoteza, potwierdzone statycznie, potwierdzone wykonaniem, zgodne z portem dla zapisanego zestawu przypadków.
- Nazwy z forum i nazwy nadane przez agenta nie są dowodem znaczenia funkcji.
- Rozróżniamy adres wirtualny, offset pliku, offset pola struktury i identyfikator rekordu.
- Rozróżniamy struktury dyskowe i struktury w pamięci; wskaźniki i identyfikatory nie są wymienne.
- Nie modyfikujemy plików w game/. Eksperymenty wykonujemy na kopiach, a zmiany w Ghidrze zapisujemy i eksportujemy w formie możliwej do odtworzenia.
- Nie deklarujemy pełnej zgodności na podstawie podobnych statystyk sezonu.

## 0. Zamrożenie materiału

Zadania: manifest plików i sum kontrolnych, identyfikacja wersji EXE oraz możliwych modyfikacji, zapis wersji Ghidry i analizatorów, kopia projektu po bazowej analizie. Osobno sprawdzić cm0102_GDI.exe; nie traktować go automatycznie jako identycznego silnika.

Znany SHA-256 cm0102.exe: 0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86.

Rezultat: manifest, opis środowiska i punkt odniesienia. Bramka: jednoznacznie wskazany badany build; każda późniejsza zmiana ma osobny manifest.

## 1. Zebranie i weryfikacja wiedzy społeczności

Zadania: zebrać indeks źródeł o strukturach, silniku, PRNG, treningu, transferach i zapisach. Sprawdzić dostępne publiczne nagłówki i narzędzia wymieniane na forum oraz warunki wykorzystania ich kodu. Zestawiać adresy i instrukcje z naszym EXE przed importem nazw lub typów. Zachować link do konkretnego wpisu i datę dostępu.

Punkty startowe:
- https://champman0102.co.uk/viewtopic.php?start=750&t=1540 — Offsets, m.in. struktury rozgrywek.
- https://champman0102.co.uk/viewtopic.php?t=10790 — analiza silnika meczu.
- https://champman0102.co.uk/viewtopic.php?p=62437 — kary pozycyjne.
- https://champman0102.co.uk/viewtopic.php?t=3473 — struktury w pamięci i zapisy.
- https://champman0102.co.uk/viewtopic.php?start=50&t=3323 — sugerowany obszar silnika 0x006B2D60–0x0072B200, do weryfikacji.

Rezultat: katalog źródeł i mapa zweryfikowanych punktów zaczepienia. Bramka: kilka niezależnych adresów/struktur rzeczywiście zgadza się z badanym buildem.

## 2. Struktury danych i przepływ inicjalizacji

Zadania: odszukać czytniki index.dat, staff.dat, club.dat i nazw; ustalić rozmiary rekordów, kodowanie tekstu, daty, wartości specjalne i relacje. Odtworzyć przejście z danych dyskowych do obiektów w pamięci. Mapować struktury staff, player, club, competition, match oraz robocze atrybuty zawodnika w meczu. Prześledzić inicjalizację nowej gry, w tym losowane i domyślne wartości.

Rezultat: słownik struktur i importer diagnostyczny Odin. Bramka: poprawne relacje i atrybuty wybranych rzeczywistych rekordów, kontrola granic i raport nierozpoznanych pól; brak zgadywanego wypełniania luk.

## 3. Środowisko eksperymentów i losowość

Zadania: sprawdzić uruchomienie oryginału w środowisku Windows/x86 zgodnym z grą oraz możliwość debugowania, zatrzymywania i eksportowania pamięci. Wybrać środowisko na podstawie działającego testu, nie założonej kompatybilności na Apple Silicon. Przygotować stałe dane, zapis i scenariusz. Zlokalizować PRNG, jego stan, seeding i wywołania; sprawdzić wpływ zegara i innych źródeł niedeterminizmu.

Rezultat: powtarzalny eksperyment i zapis śladu: wejścia, stan losowy, wynik i istotne zmiany pamięci. Bramka: powtórzenie daje ten sam ślad w kontrolowanym zakresie. Jeśli nie, udokumentować przyczynę i ograniczyć zakres testu.

## 4. Pilotaż jednego algorytmu

Kandydat: kara za grę poza pozycją, o ile ma możliwy do wydzielenia zestaw zależności. Alternatywa: mały przelicznik atrybutu lub funkcja daty. Wybrać po analizie, nie po samej nazwie.

Zadania: ustalić sygnaturę, konwencję wywołania, wszystkie odczyty i zapisy; sprawdzić asembler przy niejasnej dekompilacji; zebrać przypadki zwykłe i graniczne. Wywoływanie funkcji oryginału w izolacji jest opcją do sprawdzenia; jeśli zależy od zbyt wielu globali, przechwycić rzeczywiste wywołania w grze.

Rezultat: opis algorytmu, kod Odin i zestaw testów różnicowych. Bramka: zgodność wszystkich zapisanych przypadków i jawna lista niepokrytych warunków. Ten etap weryfikuje cały warsztat i pozwala dopiero oszacować dalszą pracę.

## 5. Odtwarzanie pojedynczego meczu

Kolejność: budowa stanu meczu → atrybuty robocze i modyfikatory → taktyka i pozycje → sterowanie czasem i zdarzeniami → posiadanie, podania, pojedynki, strzały i bramki → stałe fragmenty, faule, kartki i kontuzje → zmiany, zmęczenie i oceny → końcowe aktualizacje.

Oddzielić zdarzenia symulacji od komentarza, dźwięku i prezentacji. Nie zakładać, że każde losowanie służy symulacji; ustalić wpływ prezentacji na wspólny stan PRNG.

Rezultat: silnik meczu bez GUI i porównanie śladów z oryginałem. Bramka: zgodność wybranych pełnych meczów na poziomie zdarzeń i zmian stanu; każde pierwsze rozjechanie śladu wyjaśnione przed rozszerzaniem zakresu. Testy statystyczne są uzupełnieniem testów dokładnych.

Stan realizacji i konkretne warunki odbioru: [TODO zamknięcia etapu 5](STAGE-5-TODO.md).
Krótkie listy kolejnych serii i wyniki: [PROGRESS.md](PROGRESS.md).

## 6. Aktualizacja dnia i systemy sezonu

Mapować rzeczywistą kolejność aktualizacji. Odtwarzać systemy z jawnymi zależnościami: odpoczynek/kondycja, trening/rozwój, zdrowie, morale, wybór składu i taktyki AI, kalendarz i rozgrywki, kontrakty/transfery/finanse, starzenie/emerytury/generowanie zawodników. Kolejność implementacji dostosować do grafu zależności ujawnionego przez analizę.

Rezultat: kompletna doba, później jeden sezon jednej ligi, następnie szerszy świat gry. Bramka: zgodne porównania stanu po dniu i sezonie; dla brakującej dokładnej kontroli losowości jawnie oznaczyć walidację jako statystyczną.

## 7. Integracja i długie przebiegi

Zadania: własny wersjonowany zapis, wielosezonowe testy integralności świata, kontrola pamięci i wydajności, raport pokrycia funkcji oraz znanych rozbieżności. Import/eksport oryginalnych zapisów planować oddzielnie, jeśli okaże się wymagany. Interfejs budować na ustabilizowanym modelu i zdarzeniach symulacji.

Rezultat: reimplementacja z mierzalnym zakresem zgodności, bez ukrywania nieodtworzonych systemów.

## Organizacja materiałów

Docelowo:
- research/sources.md — indeks źródeł i weryfikacji.
- research/functions/ — adresy, sygnatury, zależności i opisy algorytmów.
- research/structures/ — osobno formaty dyskowe i obiekty runtime.
- research/experiments/ — procedury, manifesty i wyniki.
- research/scripts/ — eksporty i powtarzalne skrypty Ghidry.
- tools/ — importer, dekodery i porównywanie śladów.
- src/sim/ — model świata i algorytmy Odin, bez zależności od raylib.
- src/legacy/ — odczyt oryginalnych formatów i konwersja do modelu.
- src/app/ — aplikacja i interfejs raylib, prezentacja zdarzeń oraz obsługa wejścia.
- tests/fixtures/ — niewielkie, opisane przypadki porównawcze.

Duże zrzuty, binaria i projekt Ghidry trzymać poza zwykłymi zmianami źródłowymi; wersjonować manifesty i eksporty potrzebne do odtworzenia analizy.

## Pierwsza seria prac

1. Manifest i weryfikacja wersji EXE.
2. Sprawdzenie adresów z forum w Ghidrze, bez masowego nadawania nazw na podstawie hipotez.
3. Znalezienie czytników bazy oraz szkicu struktur staff/player/club.
4. Próba uruchomienia oryginału i kontrolowanego eksperymentu.
5. Wybór pilotażowej funkcji i odtworzenie jej w Odin.
6. Przegląd wyników, ograniczeń i kosztu przed analizą całego silnika meczu.

Nie szacować wiarygodnego terminu pełnej reimplementacji przed zakończeniem pilotażu.
