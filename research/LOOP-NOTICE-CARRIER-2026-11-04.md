# Powrót posiadacza po komentarzu — 2026-11-04

Kontynuacja [przyjęcia piłki](LOOP-RECEIVE-SKIP-2026-11-04.md).
**29 pełnych /30 podjętych /55 żądanych** wywołań roota bez resetu.
Pełna arena1 MiB i **22861 uporządkowanych wywołań RNG bez różnic**
na006F0E5D. Poprzedni zweryfikowany stan obejmował28 pełnych obiegów.
Trzydziesty obieg pozostaje częściowy. **Punkty3–4 i G2/G3 otwarte.**

## Kontynuacja po1F44

Po komentarzu i bonusie25 na00713AD2 oryginał wybiera akcję17, ponieważ
poprzedni stan zawodnika nie wynosi17 ani18. Na00713B82 osobno porównano
rzeczywiste argumenty: **źródło200053C8, cel4/8, akcja17, argument4=0, tryb=0**.
Punkt jest ograniczony do zawodnika wykonującego uprzednio komentarz1F44;
wcześniejsze wywołania tego samego adresu nadal przechodzą.

Port korzysta ze wspólnych modułów ruchu i oceny posiadacza. Na006F0E2D
po22185 RNG stan i obliczony wynik zgadzają się. Ta pierwsza akcja17 nie
wybiera przeciwnika: istniejąca ścieżka bez przeciwnika i końcówka ruchu
pozwalają dokończyć29. obieg. Nie dostarczono wyniku wyboru jako wejścia.

## Naprawa powrotu do007103E0

Oryginał po powrocie dispatchera007109F0 wykonuje00710659/0071065F i zeruje
**match+1A7**, zanim sprawdzi bieżącego posiadacza. Adapter oddawał wynik
dispatchera bez tego zapisu. W nowo osiągniętym obiegu pozostawała flaga
przyjęcia, przez co komentarz i bonus były wykonywane ponownie. Dalsza
sekwencja ujawniła różnicę także w zakresie losowania zmęczenia posiadacza.

Port zeruje flagę po poprawnym powrocie dispatchera, kiedy nie ma już
nierozwiązanej granicy. Zatrzymania wewnątrz dispatchera zachowują stan sprzed
powrotu. Po poprawce sekwencja jest zgodna również w kolejnym obiegu.
Nie usunięto losowań z zerowym zakresem ani nie osłabiono porównania.

## Akcja18 i rzeczywisty wybór przeciwnika

Kolejny osiągnięty caller wybiera akcję18. Ocena posiadacza korzysta z signed
WORD **player+13E**, podczas gdy akcja17 używa13C, a15 używa138. Zachowano
oryginalne losowanie zmęczenia, w tym aktualne wywołanie z zakresem0.

Adapter wyboru przechodzi po rzeczywistej kolejności zawodników w komórce
piłki i korzysta z istniejących modułów czynnika, pokrycia, flag, oceny,
klasyfikacji, końcowej oceny i redukcji. Dla18 baza bramki wynosi8 lub4 przy
stanie z bitem100; dla źródła o roli1 wynosi3. Wariant losowany4 wybiera
komendę z42/45/43/46; bonus ma komendę44, a komenda zapasowa wynosi19.
Końcowy moduł zachowuje odmienny bonus dla kontekstu17/18 oraz efekt energii
na faktycznie wybranym przeciwniku.

Nowo osiągnięte porównanie relacji dotyczy zawodników przeciwnych klubów
oraz różnych narodowości. Poprzedni adapter reprezentował tylko bezpośrednie
klasy wspólnego klubu/narodowości. Dodany adapter przekazuje surowe pola
rekordów do istniejącego, niezależnie sprawdzonego **player_rating_relation**:
kluby i ich kraje, narodowości i identyfikatory grup, drugi kraj oraz limit
rekordów. Żaden wynik005407E0 nie jest dostarczany jako oczekiwana odpowiedź.
Nieobsługiwane zależności nadal powodują jawne zatrzymanie.

Na006F0E5D obliczono i niezależnie porównano:

| Pole | Wynik |
|---|---|
| Posiadacz |200053C8|
| Wynik posiadacza / akcja |44 /18|
| Wybrany przeciwnik |20007324|
| Wynik przeciwnika / komenda |110 /19|
| Flaga / wyjście1 / wyjście2 |0 /2 /2|

To wynik wykonania na stanie źródłowym. Wartości diagnostyczne służą
porównaniu i próbom przekłamań, nie sterują obliczeniami portu.

## Weryfikacja i odtwarzanie

| Profil | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| notice-carrier-entry |28/29|22181|00713B82|
| notice-carrier-score |28/29|22185|006F0E2D|
| notice-carrier-full |29/30|22861|006F0E5D|

Trzy scenariusze uruchomione na końcowych źródłach mają identyczne
powtórzenia oryginału i neutralny obserwator. Świeżo zbudowany checker:
**269/269 regresji pętli PASS**. Próby przekłamań **94/92/101 wykryte**;
deskryptory nieaktywne **2/2/2** wydzielone. Oprócz wszystkich
obserwowanych pól i domen sprawdzono surową umiejętność13E, rzeczywisty
zakres komentarza1F44 oraz zachowanie wywołania RNG0 przy ocenie18.
Parametr komentarza2024 nie ma skutku na tych profilach; nowa próba używa
faktycznie osiągniętego1F44 i musi zakończyć porównanie błędem.

Archiwum komentarza zawiera **1553 surowych plików /196 etykiet**;
rejestr zawiera **412 kontroli**. Odtworzenie siedmiu archiwów w czystym
katalogu dało identyczne SHA dla **2062 surowych /1023 pochodnych** plików.
Ochrona przed nadpisaniem różniącej się lokalnej tablicy RNG przeszła kontrolę.

Scenariusze można odtworzyć przez restore_loop_scenarios.py. Profile replay
należy wykonywać sekwencyjnie, ponieważ korzystają ze wspólnego programu
oryginału oraz plików build. Źródło pozostaje:
`loop-restart-live-20261028c-calendar-later-20261029-club-later-story-later`. Dla każdego profilu powyżej replay_loop_graph.py otrzymuje
nazwę źródła, flagę o nazwie profilu oraz `--calls 55`. Następnie
check_loop_continuation_guards.py otrzymuje etykietę wynikową oraz
`--commentary --audit-unused-scope`.

Raport zbiorczy: [notice-carrier-integration-20261104.json](experiments/notice-carrier-integration-20261104.json).
Regresje: [świeży checker](experiments/regression-notice-carrier-loop-batch-2026-11-04.json).
Odtworzenie: [porównanie SHA](experiments/loop-notice-carrier-clean-restore-20261104.json).
Raport zbiorczy potwierdza aktualne hashe źródeł, binariów, wejść,
dowodów instrukcji, skryptu prób przekłamań i archiwum.

## Następny osiągnięty krok

**006F0E5D**, przed wywołaniem006CFE10 na006F0E75. Wybrany przeciwnik
uruchamia starcie/ryzyko z argumentami wynikającymi z akcji18 i komendy19;
następnie trzeba wrócić do tego samego callera i obsłużyć jego dalszy wynik.
Dotychczasowa ścieżka bez przeciwnika nie reprezentuje tej gałęzi.

Nie zmieniano chronionego EXE gry, zapisu, tablicy RNG ani źródła scenariusza.
To **prywatna kontynuacja jawnego composite**, nie nowy odczyt działającej gry.
Wynik29 pełnych obiegów nie spełnia budżetu55 dlaG2, a obiegi roota nie są
serią co najmniej20 akcji tej samej klasy dlaG3. Dalsze podłączenie modułów,
usuwanie kolejnych granic i odbiór live pozostają do wykonania.
