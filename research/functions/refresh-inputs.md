# Wejścia odświeżania atrybutów

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Analiza i porównanie wykonaniem: 2026-10-15.

## Korekta całkowita przed wspólnym polem

Port: `src/sim/penalty/refresh_adjustment.odin`, `refresh_adjustment`.
Oryginał: 0x006EC3F0..0x006EC4CC wewnątrz 0x006EC010.
Fragment otrzymuje AX=obiekt+0x33 oraz flagi po CMP AX,10.
ESI wskazuje obiekt zawodnika, ECX kontekst meczu lub NULL.
Wynikiem jest signed bajt BL, używany dalej przez odświeżanie.

Wejścia zachowują nazwy offsetów: signed int16 obiekt+0x33 i +0x31,
signed bajty staff+0x58, +0x5A i +0x5B (staff wskazywany przez obiekt+0x69).
Nazwy sportowe tych pól nie są jeszcze potwierdzone.

Niech S=max(staff58,staff5A), X=field33, Y=field31.
Dzielenie poniżej obcina w stronę zera.

- Pierwszy składnik: X>10 → trunc(X/4), inaczej trunc((10-X)*(S-10)/10).
- Drugi składnik: Y<0 → trunc(-(S-10)*Y/10), inaczej
  min(trunc((staff5B-10)*Y/10),10).
- Suma zawija się modulo 256 i jest interpretowana jako signed int8.
- Gdy istnieje kontekst meczu i oryginalny czytnik pierwszej maski zwraca
  dokładnie 1, wynik ogranicza się do [-5,15]. W pozostałych przypadkach
  do [-10,10]. Test obecności bitu 1 byłby błędnym portem.

Zawijanie jest przed ograniczeniem. Nie wolno zastępować tego jednym
clampem szerokiej sumy ani dzieleniem zaokrąglającym w dół.

## Dowód wykonania

`python3 tools/penalty_oracle/run_refresh_adjustment.py`

[Raport](../experiments/refresh-adjustment-result.json): 8 388 608 porównań,
zero różnic. Wszystkie 65536 wartości każdego z dwóch int16 wyczerpano
osobno przy 16 profilach pozostałych wejść, dla NULL meczu oraz masek
0,1,0x101. Profile obejmują signed bajty staff, oba side i różne sloty.
Nie wyczerpano 2^32 par int16 ani wszystkich trójek bajtów staff.

Oracle wykonuje oryginalne instrukcje bez zastępowania czytnika maski;
jedynie kontynuację 0x006EC4CD zastępuje RET w prywatnej kopii obrazu.
Wrapper ustawia AX i flagi wejściowe. Fragment jest całkowitoliczbowy,
nie ma zależności od precyzji x87. Pliki game/ pozostają niezmienione.

## Zależności nadal otwarte

To nie jest pełne obliczenie int16 +0x3B ani float modyfikatora:

- Wcześniejsza część 0x006EC010 zbiera wpływy z kontekstu meczu,
  innych obiektów zawodników i rekordów staff/player.
- 0x006EC3B7..0x006EC3EF skaluje wcześniejszy float ze stosu +0x18
  według signed pola kontekstu +0x1CE+side*2; nie należy mylić go
  z docelowym modyfikatorem lokalnym +0x14.
- Od 0x006EC4CD kod korzysta m.in. z signed bajtu meczu +0x1AD+side,
  typu rekordu pod M+0x4792, staff+0x5B i player+0x2C; ustala kolejny
  lokalny float na stosie +0x1C.
- Od 0x006EC647 tworzy i wielokrotnie aktualizuje +0x3B, m.in. z
  wartości player oraz wywołań 0x0053CE90 i dalszych warunków.
- Dalszy kod tworzy lokalny float +0x14. Tego wejścia używa gotowy
  port Decisions/Handling opisany w derived-attributes.md.

Kolejny zakres to float z 0x006EC4CD oraz dalsze zapisy +0x3B;
przed portem trzeba potwierdzić stałe, wszystkie ścieżki i konwersje.
Nie nadano polom nazw na podstawie samego kształtu wzorów.

## Kontekstowy float od 0x006EC4CD — port zakończony

Port `src/sim/penalty/refresh_float.odin`, `refresh_context_float`;
oryginał 0x006EC4CD..0x006EC646. Wynik: lokalny float32 stos+0x1C,
a nie finalny modyfikator stos+0x14. Wcześniejszy float stos+0x18
jest wejściem API; nie odtworzono tu jego generatora.

Wejścia: signed bajt M+0x1AD+side (C), staff+0x5B (S), player+0x2C (P),
typ rekordu (R) pod M+0x4792+0x3A, bajt M+0, signed int16 spod
rekord+0x14 → +0x69 (L), wcześniejszy float (E), pierwsza maska.
Model wymaga poprawnych wskaźników kontekstu, strony i slotu; nie
odtwarza zachowania odczytów spoza obiektów.

Dla C=0 oryginał omija fragment i pozostawia wcześniejsze zero w lokalnym
slocie. Port zwraca wtedy 0. Dla C!=0 matematyczny skrót jest następujący
(każda operacja nadal ma osobne zaokrąglenie):

- Z=(C+10)*F32(0x3FA66666)+K
  -(S-10)*F64(0x3FC5555555555555)-(P-10)*0.25-E*0.5.
- R=8 lub R=10: K=3.5, bez dzielenia.
- Pozostałe R: K=2.5; Z dzieli się przez D.
  Domyślnie D=F32(0x3FACCCCD). Przy M[0]=0 i L>12:
  D=(L-10)*F32(0x3D2AAAAB)+F32(0x3FACCCCD).
- V=F32(2*(trunc(C/2)+2.5+Z)); dzielenie C/2 obcina w stronę zera.
- Tylko pierwsza maska równa dokładnie 1:
  V=F32(V*F32(0x3F06BCA2)).
- Jeśli V<1, wynik to 1.

Stałe zweryfikowano odczytem pamięci Ghidry: 0x009688B0 (10),
0x0096D490 (0x3FA66666), 0x00968E38 (3.5),
0x0096A7A8 (0x3FC5555555555555), 0x009689E0 (0.25),
0x00968968 (0.5), 0x0096D6F4 (0x3FACCCCD),
0x0096D6F0 (0x3D2AAAAB), 0x00968E18 (2.5),
0x0096D6EC (0x3F06BCA2), 0x00967890 (1).
Nie zastępuje się tych liczb zaokrąglonymi stałymi dziesiętnymi.

Małe operacje `rf_*` reprezentują liczby jako signed int128 razy
potęga dwójki. Dodawanie, mnożenie i dzielenie zaokrąglają wynik
zgodnie z wybraną precyzją x87; dzielenie korzysta z dokładnej reszty
przy rozstrzyganiu połowy, nearest-even. Zapis float32 jest osobnym
zaokrągleniem do 24 bitów. Pomocnicze funkcje mają domenę tego portu,
nie są ogólną implementacją IEEE dla NaN/Inf/subnormalnych.
API przyjmuje E=0 albo skończone wartości o 2^-32<=|E|<=65536;
inny zakres odrzuca. Domenę rozszerzono przy łączeniu z generatorem +0x18.
Nie jest to deklaracja pełnej domeny oryginału.

### Porównanie wykonaniem

`python3 tools/penalty_oracle/run_refresh_float.py`

[Raport](../experiments/refresh-float-result.json): **221 184 porównań,
zero różnic w bitach float32**. Precyzje 24/53/64, wszystkie signed
bajty C, 16 profili S/P/E, sześć konfiguracji gałęzi i trzy maski 0/1/0x101.
Gałęzie obejmują oba specjalne typy, dzielnik domyślny, próg L=12/13
oraz L=32767. Korpus nie wyczerpuje wszystkich kombinacji wejść.

Oracle wykonuje oryginalny przedział i czytnik maski w syntetycznym
kontekście. Relokuje 18 operandów stałych i zastępuje kontynuację RET
w prywatnym obrazie EXE. Wrapper ustawia wcześniejszy float i zeruje
slot wyniku tak jak początek pełnej funkcji. Sprawdza niezmienność
control word. Pliki game/ pozostają bez zmian; nie jest to ślad meczu.

Następny otwarty zakres zaczyna się przy 0x006EC647: tworzenie i dalsze
zapisy +0x3B oraz późniejsze przejście do modyfikatora stos+0x14.

## Arytmetyka zapisów +0x3B — trzy bloki zakończone

2026-10-15. Port `src/sim/penalty/refresh_common.odin` obejmuje:

1. Inicjalizację od 0x006EC647 do pierwszego zapisu:
   0x006EC696 (ścieżka ID staff >= próg) lub 0x006EC789 (ID poniżej progu).
2. Korektę 0x006EC890..0x006EC8C3.
3. Końcowe ograniczenia i przeskalowanie 0x006EC9C6..0x006ECA83.

Port nie łączy tych bloków w pełną funkcję odświeżania. Pomiędzy nimi
oryginał wywołuje helpery i ustala modyfikator; nie są zastępowane atrapami
ani deklarowane jako odtworzone. Trzy API przyjmują już dostępne wejścia.

### Inicjalizacja

`refresh_common_initial`:

- Podstawowa wartość x87: signed player+0x05 + 1.75*earlier_float
  - context_float. Operacje zaokrąglają się osobno.
- Dla ID staff poniżej globalnego progu dodaje jeszcze
  -unsigned_byte + trunc(signed object+0x100 / 2).
- unsigned_byte pochodzi z tablicy globalnej 0x00AE2D0C,
  rekord staff_id*79, offset +0x0A.
- Wynik przechodzi przez oryginalny __ftol (obcięcie w stronę zera),
  następnie do +0x3B trafia dolne 16 bitów, bez saturacji.

Oryginalny wybór ścieżki porównuje signed staff ID z globalnym progiem
0x00AE2364. API otrzymuje wynik klasyfikacji jako `modern_record`;
nie przypisuje temu progu potwierdzonej nazwy sportowej.
Oracle wykonuje również oryginalne porównanie ID z progiem (próg testowy
1000), a nie wybiera fragmentu wyłącznie po oczekiwanym wyniku.
Wcześniejsze float32 pochodzą z lokalnych stos+0x18 i stos+0x1C.

Domena portu float: skończone wartości o |x|<=65536, przy x!=0 także
|x|>=2^-32. W odróżnieniu od poprzedniego API nie wymaga wielokrotności
2^-16, więc przyjmuje wyniki kontekstowego float w tym zakresie.
Pozostałe wartości odrzuca jawnie. To nie jest pełna domena oryginału.

### Korekta

`refresh_common_adjust` dodaje do signed +0x3B iloczyn
(signed object+0x17 - 10) * signed object+0x118 * C.
C to binary64 pod 0x00969020, bity 0x3FA1111111111111
(przybliżenie 1/30). Mnożenie i dodawanie mają osobne zaokrąglenia x87,
po czym następują __ftol i zapis dolnego słowa.

### Końcowe ograniczenia

`refresh_common_finish` zachowuje kolejność:

- Tylko przy istniejącym meczu i pierwszej masce równej dokładnie 1:
  podnieś +0x3B do co najmniej trunc(0.75*player05), interpretowanego
  jako int16; dla ID staff poniżej progu dodatkowo do co najmniej 8.
- Ogranicz od góry signed wartością player+0x07; przy tej samej specjalnej
  masce dodaj do limitu 10 z zawinięciem 16 bitów przed porównaniem.
- Oblicz 0.5*value+80, zastosuj __ftol i zapisz dolne 16 bitów.

Górny limit jest stosowany po dolnych i może je nadpisać. Jedno ogólne
clamp(min,max) nie odwzorowuje wszystkich wejść, szczególnie limitów,
które się zawijają. Stałe potwierdzone odczytem Ghidry:
0x00968F98=1.75, 0x00969040=0.75, 0x00968968=0.5,
0x0096D6E0=80, 0x00969020 jak wyżej.

### Porównanie z oryginałem

`python3 tools/penalty_oracle/run_refresh_common.py`

[Raport](../experiments/refresh-common-result.json):

| Blok | Porównania int16 | Różnice |
| --- | ---: | ---: |
| Obie inicjalizacje | 6 291 456 | 0 |
| Korekta | 3 145 728 | 0 |
| Końcowe ograniczenia i skalowanie | 12 582 912 | 0 |
| Razem | 22 020 096 | 0 |

Każdy blok wyczerpuje wszystkie wartości głównego wejścia int16 przy
16 profilach pozostałych danych i trzech precyzjach x87. Finał obejmuje
NULL meczu, maski 0/1/0x101, obie strony i różne sloty, oba zakresy ID
oraz zawijanie limitu player07+10. Nie wyczerpuje wszystkich kombinacji.

Oracle wykonuje trzy oddzielne oryginalne bloki i oryginalny __ftol.
Relokuje odwołania do stałych oraz globalnego progu i tablicy rekordów,
ustawia syntetyczne dane, zamienia kontynuacje bloków na RET w prywatnej
pamięci. Nie uruchamia helperów pomiędzy blokami ani całego meczu.
Control word jest sprawdzany po każdym wywołaniu. Pliki game/ bez zmian.

Następny punkt: helper 0x0053CE90 i tworzenie lokalnego modyfikatora
+0x14 w ścieżkach pomiędzy pierwszym zapisem +0x3B a jego korektą,
a następnie połączenie bloków i pozostałych zmian modyfikatora.

## Helper powiązania i pierwsze utworzenie modyfikatora — 2026-10-15

Port: `src/sim/penalty/refresh_modifier.odin`.
`refresh_link_adjustment` odwzorowuje dolny signed bajt 0x0053CE90
oraz wybór wpisu przez 0x004CF5F0. Zwracane górne bajty EAX bywają
niezdefiniowane; wywołujący używa MOVSX EAX,AL, więc nie portujemy
przypadkowej zawartości wyższych bitów.

### Wyszukiwanie wpisu

0x0053CE90 zwraca dolny bajt 0, jeżeli klub jest NULL, ID klubu nie jest
mniejsze niż global 0x00AE235C - 2*global 0x00AE2350 albo ID staff nie
jest mniejsze od 0x00AE2364. Przy spełnieniu warunków używa globalnego
managera 0x00AE1050 do wyszukania wpisu:

- Rekord staff ma 79 bajtów w tabeli globalnej 0x00AE2D0C. Dwa pierwsze
  int32 są indeksami 80-bajtowych wpisów. Pierwszy indeks <0 kończy
  wyszukiwanie bez sprawdzania drugiego.
- Najpierw porównywany jest identyfikator klubu spod wpis+4 pierwszego
  indeksu, potem drugiego (jeśli >=0).
- Dopiero brak obu dopasowań uruchamia 0x00540A50 i porównanie z klubem
  wynikowym. Gdy club+0x53 jest NULL, ta funkcja zwraca NULL i porównania
  pozostają przy pierwotnym klubie. Ogólny resolver ma dalsze zależności.
- Z odnalezionego wpisu odczytywany jest unsigned bajt +0x4F:
  wynik=(bajt&15)-10. Górne cztery bity nie zmieniają wyniku.

API portu otrzymuje dwa indeksy i widok wpisów. Przy fallbacku wymaga
jawnego `alias_known` i zidentyfikowanego resolved_club_id; jeśli resolver
nie jest dostępny, zwraca ok=false zamiast zgadywanego zera. Sam generator
aliasów nie jest przeniesiony. Nie są obsługiwane odczyty spoza buforów.

### Połączenie inicjalizacji z modyfikatorem

`refresh_initial_modifier` łączy gotową inicjalizację +0x3B z dalszymi
obliczeniami kończącymi się przy 0x006EC858. Helper jest osobnym wejściem
modelu, porównanym w tym samym korpusie z rzeczywistym wykonaniem.

Dla ścieżki ID staff >= próg:
score=(signed player21 - context_float)+trunc(helper/2).
Modyfikator powstaje wyłącznie gdy signed object118 < score.

Dla ścieżki poniżej progu:
head=trunc(helper/2)+trunc(signed object17/2)-5;
score=(signed player21-context_float)+head+signed_correction+signed object100.
Modyfikator powstaje wyłącznie gdy score < signed object118.
Kolejność dodawania i zaokrągleń x87 jest częścią portu.

Jeżeli warunek jest spełniony:
modifier=F32(max(signed common,30)*signed object119*C),
gdzie C to binary32 0x3B5A740E spod 0x0096D6E8. Przy niespełnieniu
warunku pozostaje początkowe zero. Minimum 30 pochodzi z binary64
pod 0x00968DD8. To pierwszy zapis lokalnego stos+0x14, nie wszystkie
późniejsze zmiany tego modyfikatora.

### Porównanie wykonaniem

`python3 tools/penalty_oracle/run_refresh_modifier.py`

[Raport](../experiments/refresh-modifier-result.json): 98 304 scenariusze,
294 912 porównań pól, zero różnic. Dla każdego przypadku porównano
signed bajt helpera, signed int16 +0x3B i dokładne bity modyfikatora float32.
Trzy precyzje x87, 16 profili, osiem konfiguracji lookupu i wszystkie
256 wartości packed byte. Konfiguracje obejmują oba bezpośrednie trafienia,
ujemny pierwszy indeks, brak drugiego, niedopasowane wpisy, NULL klubu,
próg ID klubu i próg ID staff. W fallbackach club+0x53 jest NULL.

Oracle wykonuje nieprzerwany przedział 0x006EC647..0x006EC858, w tym
oryginalne wywołania 0x0053CE90 → 0x004CF5F0 → 0x00540A50 dla
odpowiednich przypadków i oryginalny __ftol. Nie zastępuje helperów
atrapami. Jedyna zmiana sterowania to RET na kontynuacji 0x006EC859;
relokowane są używane stałe i globale. Dane są syntetyczne, wejściowe
floaty oraz korekta są dostarczone przez harness. To nie jest pełny
0x006EC010 ani ślad meczu. Pliki game/ pozostają bez zmian.

Następny zakres: zmiany modyfikatora od 0x006EC859, w tym warunki
0x0053B900 i blok od 0x006EC8C4 do 0x006EC9C5; potem połączenie
ze sprawdzonymi końcowymi ograniczeniami +0x3B. Osobno pozostaje
ogólne rozwiązywanie aliasów klubu w 0x00540A50.

## Późniejsze zmiany i cały przedział wspólnej wartości — zakończone

2026-10-15. Port `src/sim/penalty/refresh_section.odin`:
`refresh_late_modifier` oraz `refresh_common_section`.
Pierwsza procedura odtwarza 0x006EC859..0x006EC9C5 wraz z korektą
+0x3B, druga łączy inicjalizację, oba etapy modyfikatora i końcowe
ograniczenia +0x3B do odpowiednika 0x006EC647..0x006ECA83.

### Zmiany lokalnego stos+0x14

- 0x0053B900 klasyfikuje rekord spod obiekt+0xF9 według signed ID >=
  global 0x00AE235C - 2*global 0x00AE2350. Dla poprawnego niepustego
  wskaźnika i wyniku true, jeśli pierwsza maska nie jest dokładnie 1,
  do modyfikatora dodawane jest float32 5 (0x00968990).
  Test nie wywołuje diagnostycznej ścieżki NULL tego helpera.
- Następuje wcześniej zweryfikowana korekta +0x3B.
- Dalsza zmiana wymaga rekordu M+0x4792, wskaźnika rekord+0x14,
  typu rekordu innego niż 6, niezerowego signed int16 competition+0x69,
  ID staff poniżej progu i signed wieku staff+0x18 <24.
- target=wrap_i16(competition_value*500).
  strength=wrap_i16(staff5A*150+bonus). Bonus jest zerowy dla player0F=20;
  poza tym wynosi 750 przy wieku>21 lub 250 przy wieku>18.
- gap=int(target)-int(strength). Jeśli gap>4500 i signed player0D<gap,
  residual=int(player0D)-int(target)+int(strength) wybiera dodatek.
  Instrukcje nominalnie mają progi 1250 i 2500, kwoty 2.5/5/7.5 i osobny
  wybór dla maski równej 1. Jednak po opisanych signed warunkach
  residual=player0D-gap<0. W tym wejściu zawsze osiągalny jest dodatek 2.5
  (float32 pod 0x0096B008), a dodatnie progi są nieosiągalne.
  Port zachowuje literalne gałęzie; nie deklarujemy pokrycia martwych
  wariantów 5/7.5 przez ten przedział.

Float32 7.5 pod 0x00969078 i 5 pod 0x00968990 również odczytano
z oryginalnej pamięci. Każde dodawanie ma zaokrąglenie x87 i osobny
zapis float32. Zawijanie target/strength zachodzi przed signed porównaniami.
Końcowe przetwarzanie +0x3B korzysta z `refresh_common_finish`.

### Zintegrowane porównanie

`python3 tools/penalty_oracle/run_refresh_section.py`

[Raport](../experiments/refresh-section-result.json): **1 179 648
scenariuszy / 3 538 944 porównania pól, zero różnic**. Porównano końcowe
+0x3B, bity końcowego modyfikatora oraz signed bajt helpera powiązania.
Korpus wcześniejszego etapu rozszerzono o 12 konfiguracji późniejszych
warunków, poprawny wskaźnik obiekt+0xF9 po obu stronach progu ID,
maski 0/1/0x101, granice wieku 18/19/21/22/23/24, signed wiek -128,
typ 6, brak competition, jego zero i wartości zawijające się, a także
zawinięcie górnego limitu player07+10. Trzy precyzje x87 24/53/64.
Nie jest to wyczerpanie wszystkich kombinacji wejść.

Oracle wykonuje **nieprzerwany oryginalny przedział
0x006EC647..0x006ECA83**, z rzeczywistymi 0x0053CE90, 0x004CF5F0,
0x00540A50 w ścieżce bez aliasu, 0x0053B900, 0x006C38C0 i __ftol.
Zastępuje RET dopiero kontynuację 0x006ECA84 i relokuje odwołania
używane w badanym zakresie. Control word jest sprawdzany po każdym
wywołaniu; wrapper zachowuje także EBP, który ten przedział zmienia.
Nie ma atrap ani przerw pomiędzy kolejnymi blokami odświeżania.

Zakres: wejściowe floaty stos+0x18/+0x1C i korekta bajtowa są dostarczane
przez harness, a nie generowane przez wcześniejszy kod 0x006EC010.
Alias resolver obejmuje tylko brak aliasu; jego pełne reguły nadal otwarte.
Pełna funkcja odświeżania i ślad meczu nie są zweryfikowane. API przyjmuje
poprawne obiekty i zakresy liczbowe opisane dla składowych portów.
Pliki game/ pozostają bez zmian.
