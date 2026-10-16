# Aliasy i graf rodziców klubów

Porty: `src/legacy/match/club_alias.odin` i `club_graph.odin`.
Badany plik: cm0102.exe, SHA-256 zgodny z dotychczasowymi raportami.
Nowe API nie zmienia starego uproszczonego `Source_Club`; przyjmuje graf
jawnych rekordów i osobne tożsamości wskaźników staff.

## 00540A50 —82 pary aliasów

Tabela `research/structures/club-alias-table.json` zawiera82 uporządkowane
pary adresów globalnych. Ich wartości to runtime ID, a nie nazwy klubów.
Wychodząc od dekompilacji sprawdzono, że odwrotny łańcuch ma dokładnie
odwrócone te same82 pary w tej samej kolejności. Instrukcje dostarczyły
497 operandów pamięci relokowanych i sprawdzanych przez oracle.

Dla niepustego klubu funkcja zwraca brak aliasu, jeśli nie ma rekordu kraju,
gdy wymagany+244 jest zerowy, albo gdy ID kraju nie pasuje do żadnego
z trzech globalnych ID. Nie nazywamy tych krajów bez danych runtime.

Najpierw sprawdzane są wszystkie źródła, następnie wszystkie cele;
pierwsze trafienie w każdej kolejności wygrywa. Przy źródle parametr
wyjściowy direction otrzymuje1; przy celu0. Bez trafienia lub przy wczesnym
wyjściu poprzednia wartość pozostaje. Przekazanie null direction nie zmienia
wyniku. Przy błędnym celu funkcja zeruje klub+244.

Warunki błędu są asymetryczne: w kierunku source→target tylko target=-1
odrzuca wynik, a target=-2 nadal uczestniczy w arytmetyce wskaźnika.
W kierunku target→source każdy ujemny signed source jest odrzucany.
Port zachowuje to zachowanie; zwrócony index jest surowym składnikiem
arytmetyki `base+index*581`, bez obietnicy poprawnego indeksu tablicy.
Dla wszystkich testowanych indeksów adres wyniku jest niezerowy;
przypadek specjalnie dobranego indeksu powodującego zawinięcie adresu do0
nie jest objęty API i korpusem.

Test wszystkich par, obu kierunków, braku trafienia, kolizji i wspólnych ID,
zerowych ID, sentinelów-1/-2, kraju, flag0/1/128/255 i opcjonalnego direction:
39840 przypadków /159360 porównań /zero różnic. Porównywane są obecność
wyniku, indeks, nowy+244 oraz direction. Nie wywołujemy diagnostyki null klubu.

## 005409B0 i0053B3D0 — wybór rodzica

Klasyfikacja afiliacji używa signed `club.id >= clubs-extra_clubs`.
Dla niepustego rekordu kraju i zainicjalizowanych baz oryginał wybiera
rekord klubu o fizycznym indeksie `country.id+clubs-2*extra_clubs`, stride581.
To obliczenie z ID rekordu kraju, nie odczyt jawnego wskaźnika parent w klubie.

4608 przypadków /9216 porównań /zero różnic. Rozmiary baz10/100/200,
extra0/1/5,32 ID kraju oraz16 ID klubu obejmujących signed krańce i progi.
Oryginał tylko liczy adres; fixture nie dereferencjonuje wynikowego wskaźnika.

## 00600A50 — kontekst podczas przechodzenia po rodzicach

Tokeny klubu oznaczają fizyczny index+1, a tokeny human odrębne wskaźniki.
Zerowy kontekst human jest uzupełniany z bieżącego club+CF. Raz wybrany
niezerowy kontekst pozostaje przy przejściu do rodzica. Samo takie samo
staff ID w innym obiekcie nie spełnia porównania wskaźników.

Managed staff zaczyna się od `staff_limit-16`. Parametr skip_exclusions
pomija dwie bramki, które w innym przypadku czytają session+9ACE i+9A01.
Dla kwalifikującego się staff force albo niezerowy immediate zwraca true.
Po przejściu do rodzica immediate zawsze zostaje wyzerowany; pozostałe
parametry są zachowane.

Przy immediate=0 zwykły klub czyta session byte+9A05. Klub spełniający
`id>=clubs-2*extra_clubs` czyta+9A06, ale wcześniej odrzuca human mającego
własny club+24 z country+88<400. Oryginalne helpery005FD480/005FD6B0
wykonują się w testach bez stubów.

Jeżeli sterowanie nie zostało potwierdzone, tylko klub z klasy afiliacji
może przejść do rodzica. Port odrzuca puste lub niepoprawne referencje,
błędny indeks sesji i cykle. Nie twierdzimy, że odtwarza oryginalną
nieskończoną pętlę przy cyklu ani jego logowanie błędów.

## Połączenie z008982B0 i00897590

`source_row_index_graph` wywołuje resolver z oryginalnymi stałymi
skip_exclusions=true, immediate=1, context=null, force=false.
Przy wyniku true i alternate=true afiliacja zwraca-1. Inny sterowany klub
wybiera wiersz `staff_limit-own_human_id-1+clubs` z dodatkowym16 dla klasy
`id>=clubs-2*extra_clubs`. W pozostałych przypadkach wierszem jest club.id.
Właścicielem źródłowego human pozostaje klub pierwotny, nie rodzic.

`select_source_slot_graph` zachowuje skan20 pozycji, pomijanie index=-1,
pierwszy zgodny staff ID i oba warianty fallbacku. Row=-1 od razu daje slot0,
niezależnie od fallbacku.

49152 przypadki /147456 porównań /zero różnic: sterowanie, wiersz i slot.
132 fizyczne rekordy, sześć progowych ID klubu,32 profile flag,256 układów
human. Korpus obejmuje do dwóch przejść do rodzica, dwa różne wskaźniki
z tym samym staff ID, null i niedopasowany kontekst, statusy sesji0/1/128/255,
399/400/401 przy country+88, trafienia źródła i fallback0/-1.

## Powtórzenie i dalsza integracja

- `python3 tools/penalty_oracle/run_club_alias.py`
- `python3 tools/penalty_oracle/run_club_parent.py`
- `python3 tools/penalty_oracle/run_club_graph.py`

Raporty w `research/experiments/club-*-result.json` zawierają hashe źródeł
i wyników. `club-graph-static.json` wskazuje40 sprawdzanych operandów
w funkcjach resolvera i selekcji. Testy modyfikują tylko prywatny obraz PE
w CrossOver; hash pliku gry jest weryfikowany przed i po wykonaniu.

Zamknięto trzy bramki; łącznie316032 porównania bez różnic.
To port aliasów i grafu oraz kompozycja resolver→row→slot, nie nowy dowód
pełnego odświeżania float/int16 na wejściach z aliasami i rodzicami.
Następny etap: połączyć00540A50 z fallbackiem004CF5F0/0053CE90 i włączyć
nowe API grafu w wywołania całego odświeżania. Stare API z Source_Club nadal
jawnie ogranicza rodziców; nie ma wystarczających danych na odtworzenie grafu.
Runtime ID i flagi, null-diagnostics oraz ślad rzeczywistego meczu zachowują
swoje odrębne ograniczenia.

## Integracja lookupu i pełnego przebiegu

`club_link.odin` odtwarza lookup004CF5F0 i korektę0053CE90. Bezpośrednie
trafienie pierwszego rekordu ma priorytet przed drugim, następnie badany
jest alias odwrotny. Port zachowuje skutki uboczne aliasu także bez trafienia.
Test:65536 przypadków,262144 porównania,zero różnic.

`refresh_graph.odin` podpina graf do selektora i sprawdzeń kontroli klubu.
Brak grafu zachowuje poprzednie API. Dwa korpusy integracyjne sprawdzają
aliasy oraz graf rodziców w pełnym odświeżaniu i63 wejściach/wyjściach int16:
każdy98304 przypadki i40108032 porównania,zero różnic (PC24/53/64).
Wariant afiliowany95 ma pusty zapamiętany link i pomija korekty zależne
od niego, włącznie z losowaniami. Migawka006EE2CD pozwala porównać tę
ścieżkę mimo pominięcia późniejszych punktów pomiarowych.

Dowód obejmuje syntetyczny graf z jednym przejściem do rodzica oraz
cztery poprawne trasy lookupu. Błędy lookupu i dwa poziomy rodziców
pozostają pokryte osobnymi testami. Kara nadal jest jawnym wejściem;
pominięte etapy callera i rzeczywisty mecz pozostają otwarte.
