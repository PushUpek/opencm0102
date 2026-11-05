# Helper klubu i powrót do wznowienia — 2026-10-29

Osiągnięty przebieg `0069EB50` jest połączony z callerem wznowienia i zgodny
z oryginałem do powrotu **006C66A3 po 3005 RNG**. Nadal **4 pełne / 5 podjętych /
55 żądanych** wywołań roota. Punkty 3–4 i bramki G2/G3 pozostają otwarte.

## Surowe dane i zakres

[Odczyt izolowanego procesu](experiments/restart-club-live-20261029-raw.json)
zachowuje18 rekordów: oba pełne kluby581 B, kraje288 B, ID lig i właściwe
sloty tablicy lig, limity klubów, rooty i obiekty świata/finansów oraz osobne
surowe pola ocen i sald. Wszystkie rekordy ponownie odczytano; stan RNG się nie
zmienił. Prefiksy obu klubów są identyczne ze starszym wejściem. Kolektor ma
limit indeksów i odrzuca zmianę danych podczas odczytu; jego odtworzenie
na zachowanych danych oraz odrzucenie zmienionego reread potwierdza
[osobna kontrola](experiments/restart-club-collector-check-20261029.json).

`prepare_loop_club_variant.py` nie zmienia starego wejścia. Tworzy
`loop-restart-live-20261028c-calendar-later-20261029-club-later`, jawnie opisany
jako złożenie wcześniejszego roota z późniejszymi odczytami. Sprawdza wszystkie
nakładające się surowe bajty nowych i wcześniejszych rekordów. Wejście zachowuje
pochodzenie i hashe obu późniejszych odczytów. To nie jest jednoczesny capture
ani nowy wynik live. Przedłużenie bazuje nadal na rzeczywistym starym wejściu,
którego zmierzony prefix live ma394 losowania; dalsza praca zachodzi prywatnie.

Descriptor WLD1 relokuje jawne tożsamości i wskazuje surowe sloty, ocenę i saldo.
Nie zawiera gotowego wyniku helpera. Brak wymaganych danych przerywa port.
Domena aliasu z flagą klubu244 inną niż0 pozostaje jawną granicą00540AF6,
przed czytaniem nieprzechwyconych globali aliasów. Dotyczy to także obecnego
klubu gospodarzy, gdyby taka ścieżka została wybrana; tego nie zaliczono.

## Osiągnięty przebieg oryginału

| Odczyt / etap | Wartość / zachowanie |
|---|---|
| Klub wybrany z fixture+20 |ID2491, Manchester United|
| Limity klubów |extra213, total4278; klub w dolnej partycji|
| Flaga klubu+244 |0: oba wywołania00540A50 kończą się wcześnie|
| Slot ligi ID7 |niezerowy|
| Flaga kraju+11C |2:00544820 zwraca AL1|
|0053B900 |0: klub w dolnej partycji|
|005A0590 |wylicza adres rekordu finansów dla tego klubu|
| Signed WORD oceny klubu |6769: warunek `<3000` fałszywy|
| Wynik0069EB50 |AL0; saldo nie jest dereferencjonowane|
| Powrót do callera |006C66A3;3005 RNG|

Oryginalne funkcje wykonują się bez dostarczania gotowych odpowiedzi. Dodano
relokacje ich rzeczywistych operandów absolutnych. Stop następuje po powrocie
całego helpera, a obserwacja sprawdza jego AL jako DWORD0/1. Port zachowuje
kolejność krótkiego spięcia; nie wymaga odczytu salda po odrzuceniu oceny.

## Weryfikacja i odtwarzanie

[Raport integracji](experiments/restart-club-integration-20261029.json): pełna
arena, uporządkowany RNG i zwrócone AL zgodne; ponowny oryginał identyczny,
przebieg bez obserwatorów identyczny. EXE gry, kopia runtime, zapis i tablica RNG
zachowują chronione hashe; pierwotne wejście pozostaje niezmienione.

[Testy przekłamań](experiments/loop-restart-live-20261028c-calendar-later-20261029-club-later-restart-club-return-calls55-guards.json):
**20/20 aktywnych mutacji wykrytych**, jeden nieaktywny odziedziczony zakres
wyłączony osobno. Dodatkowe próby obejmują brak WLD1, włączenie aliasu, brak
wymaganej oceny, brak salda po zmianie oceny na2999 oraz zmianę surowej oceny
i signed wysokiego DWORD salda, która powinna zmienić wynik helpera.
Obie areny zmieniane są razem, więc nie wystarcza porównanie oczekiwanych
bajtów. Te mutacje sprawdzają czułość portu; nie są dodatkowymi zmierzonymi
przebiegami oryginału ani pokryciem pozostałych gałęzi.

[Świeży wspólny checker](experiments/regression-club-composite-loop-batch-2026-10-29.json):
**187/187 PASS**. Archiwum pętli:890 surowych plików /113 etykiet. Rejestr audytu
ma330 wpisów; wszystkich330 nie uruchomiono w tym kroku.
[Czyste odtworzenie siedmiu archiwów](experiments/loop-club-composite-clean-restore-20261029.json):
1399 surowych i692 pochodnych plików identycznych, odmienne lokalne dane chronione.

## Co dalej

Kontynuować caller od006C66A3: warunki kraju i dodatkowe losowania wybierające
komentarz. Brakuje surowych globali ID klubów009D0230/34/38/3C/40/44 oraz
009D0268. Należy je przechwycić przy wejściu lub jawnie sklasyfikować następny
wariant kontrolowany; nie korzystać z zer niepełnego prywatnego obrazu.
Potem połączyć wybrany komentarz, wznowienie006C4290 i powrót do ciągłej pętli.
Ten krok usuwa granicę006C668E w opisanej domenie, bez zwiększenia liczby
pełnych obiegów. Odbiór G2 nadal wymaga55 pełnych jednostek, G3 co najmniej20
akcji tej samej klasy bez resetowania stanu.
