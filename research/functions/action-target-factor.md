# Seria1–6: współczynnik dostępnego kandydata i32 pomiary live — 2026-10-24

## Granica akcji i integracja

`geometry.action_target_factor` odtwarza pierwszy współczynnik dostępnego
kandydata w006C87E0, do006C8B3C. Obejmuje odległość od bramki, flagi taktyki,
relacje do źródła, signed-byte atrybuty, dwa losowania006C8A66/006C8A7C,
bezpośrednią rolę, bajt kontekstu i ograniczenie do0.05. Źródło musi istnieć.

Numeric rozróżnia FSTS od FSTP: zapisf32 nie zawsze usuwa rozszerzoną wartość
ze stosu x87. Dopiero wskazane instrukcje ponownie ładują zapisanyfloat.
Każda operacja zaokrągla się wPC24/53/64. Wartości pośrednie mogą przekroczyć
zewnętrzny zakres atrybutów; mają osobny loader normalnychf32.

Oryginalny006C87E0 i rzeczywiste7163C0/5B5270/717410/6C38C0 wykonano
w prywatnym mapowaniu EXE.12288/0, po4096 na każdą precyzję,16200 RNG,
6138 ujemnych i60 zerowych granic;4041 losowań przekracza koniec kursora.
9021 wyników ograniczono do minimum.471 z4096 rodzin różni się między PC
(wyliczone z trójek korpusu), więc precyzja ma mierzalny wpływ na wynik.

Porównano factor/distance bitowo, końcowy RNG, kolejność dwóch miejsc RNG,
liczbę helperów flag, cały net write footprint areny, CW iTOP. Obserwowany
oryginał jest identyczny z bazowym; powtórzenie identyczne;62 mutacje wykryte.
23 relokacje sprawdzono względem pełnych operandów objdump, a nie dowolnych
4-bajtowych fragmentów instrukcji.

`decision_execution_factor` łączy istniejący dispatcher, akcję i nowy fragment:
52/0,15 wywołań współczynnika,4743 RNG,42 mutacje. Wybrany do testu kandydat
pochodzi z rzeczywistego40-elementowego składu i korzysta ze zmian stanu
wcześniejszego przebiegu.52 perturbacje scratch, powtórzenia i bazowy oryginał
zgodne; brakujące metadane odrzucane.

**Granica:** po006C8B3C harness tylko odtwarza stos przez epilog pustego wyniku,
a po0070ED8E zatrzymuje rodzica. NULL z tego odwinięcia nie jest wynikiem
prawdziwego wyboru. Port nie wybiera zwycięzcy i nie wykonuje006CFE10.
Następny blok to selektor akcji od006C8B3C i jego gałąź dla rodzaju16.

Domena korpusu: obecne źródło, poprawne współrzędne0..8/0..11, sloty0..15,
pełne signed-byte atrybuty, signedword źródła, zera i skończone pola
|v|=2^-16..32768. Wartości flag/roli są wejściowymi bajtami wybranych wpisów
pamięci, nie przechwyconymi wynikami punktacji. Nie porównano całego statusu
x87 ani dowolnych stanów NaN/denormal/overflow.

## Nowy pomiar live

Kolektor ma siedem breakpointów. Globalne RNG i lookup flag są uzbrajane
wyłącznie w środku badanej punktacji, co ogranicza zbędne trafienia.
Kontrolowany self-test na oryginalnym kodzie:32/0 i normalne zakończenie
procesu po odłączeniu. To osobny test, nie dowód z meczu.

W rzeczywistej grze cm-analysis przechwycono32 oceny dostępnych kandydatów,
13 różnych źródeł,64 RNG i39 wywołań lookupu flag. Wszystkie wPC53;
match+8EA9:18 stanów0,8 stanów1,6 stanów3. Dwa wyniki trafiły na minimum.
Brak ujemnych/zerowych granic w tej próbce; ich pokrycie pochodzi z orakla.

Replay32/0, dwa identyczne przebiegi,44 mutacje wykryte. Dynamiczne wskaźniki
źródła i relacji zachowano w korpusie, bez zastępowania ich zmyślonymi danymi.
Siedem instrukcji przywróconych, debugger odłączony,error0. Zdarzenia debug
zatrzymują proces; nie jest to dowód atomowości pomiędzy zdarzeniami ani
replay całego helpera, wyboru celu lub meczu.

## Wszystkie obecne angielskie szablony3013

Dodano17 kluczy zweryfikowanych bajtowo przeciw oryginalnemu PE. Formatter
obsługuje do3 argumentów tekstowych, puste znaczniki gramatyczne i dopełniacz
`s`, wykorzystując wcześniej sprawdzoną6701F0. Native wykonuje rzeczywisty
66F4E0→6701F0 iCRT. Metadane gramatyczne poprzedzają argumenty string;
dla tej domenyEnglish/default mają wartości100/100.

272/0:17 szablonów,8 zestawów nazw iEnglish/default,48 mutacji. Nazwy ASCII,
niepuste, do63 bajtów; sprawdzono apostrof, procent, końcoweS/s, podwójne
oraz początkowe spacje. Wskazany literalny prefiks szablonu zmienia zwracany
wskaźnik; spacje wewnątrz podstawionej nazwy go nie zmieniają.

Oryginał najpierw wykonuje sprintf z niepustymi znacznikami, potem przepisuje
gramatykę w miejscu. Po końcowymNUL pozostają bajty pierwszego przebiegu.
Port porównuje pełny1024-bajtowy bufor, długość i przesunięcie zwróconego
wskaźnika, a nie jedynie widoczny tekst.

Ciągły419C60→66F4E0→6701F0:8192/0 dla obsługiwanych rodzajów0/1/2/4,
35 mutacji. Porównano klucz, plan odsyłaczy oraz widoczny tekst+NUL kopiowany
na granicy GUI do buforaA5. Bajty formattera zaNUL nie należą do tego
widocznego tekstu. Name resolver dostarczaPlayer/Club/Nation; identyczna
nazwaClub dla różnych klubów nie dowodzi tożsamości pierwszego/drugiego
klubu w prawdziwej karierze. GUI i resolver pozostają adapterami.

Pełna gramatyka innych języków, nazwy z diakrytyką, dowolne puste nazwy,
nieobsługiwane rodzaje ze starym buforem i konstrukcja GUI pozostają otwarte.

## Stare partycje po odzyskaniu bufora

128 sekwencji po12 wysyłek:1536/0,102 mutacje, identyczne powtórzenia.
Po późnym błędzie i świeżym odzyskaniu następują cztery dalsze wysyłki do
starych oraz nowych partycji. Stare indeksy trafiają do nowej, odpowiednio
większej alokacji; nie jest to dereferencja uwolnionego wskaźnika.

Porównano pełny payload, wszystkie partycje/liczniki/hashe i journal alokacji.
Native sprawdza także hash i własność poprzedniej utraconej alokacji oraz
końcową liczbę żywych bloków. Nowy bufor jest jawnie inicjalizowanyA5,
a poprzedni owner nadal żyje do końca prywatnego testu. Dowolna nieustalona
zawartość świeżej pamięci, aliasy wskaźnikowe, pełny rodzic i pełny model pul
Odin pozostają poza tą domeną.

Pięć świeżych regresji bez różnic:gramatyka216, tłumaczenia432, ciągły
renderer tłumaczeń162, starsza kolejka1024 kroki i ścieżki braku celu12288.
`numeric`, `geometry` i `records` przechodzą `odin check`.

## Aktywna81

Ponowny odczyt tego samego procesu316/managera52680312 po pomiarze:
671 aktywnych rekordów,15893 personelu,0 kandydatów81. GlobalAD9C6C
nadal niezerowy. Nie ma nowego dowodu live81; nie modyfikowano kariery
w celu utworzenia takiego zdarzenia.

## Odtworzenie i raporty

- [Współczynnik](../experiments/action-target-factor-result.json): `python3 tools/penalty_oracle/run_action_target_factor.py`
- [Integracja](../experiments/decision-execution-factor-result.json): `python3 tools/penalty_oracle/run_decision_execution_factor.py`
- [Self-test kolektora](../experiments/target-factor-tracer-self-test.json): `python3 tools/runtime_probe/run_target_factor_self_test.py`
- [Rzeczywisty replay](../experiments/target-factor-live-result.json): `python3 tools/runtime_probe/audit_target_factor_live.py`
- [Tekst i kolejka](../experiments/target-factor-followup-result.json): `python3 tools/penalty_oracle/run_target_factor_followup.py`
- [Warunek81](../experiments/reaction81-factor-prerequisite.json).

To dalszy postęp w zakresach1–5, nie zamknięcie całych sześciu domen ani stage-5.
