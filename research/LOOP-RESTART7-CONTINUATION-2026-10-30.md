# Powrót stanu7 i przygotowanie wznowienia — 2026-10-30

**21 pełnych /22 podjęte /55 żądanych** wywołań roota bez resetu.
Jeden proces oryginału i jeden stan portu. Cała arena1 MiB oraz **15847
uporządkowanych RNG bez różnic**. Dwudziesty drugi call zatrzymuje się
**przed zegarem, energią i kondycją**, podczas przygotowania wznowienia.
Poprzedni odbiór kończył się przed zerowaniemF582, po20 pełnych obiegach.
**Punkty3–4 i G2/G3 pozostają otwarte.**

## Domknięty powrót006FA250

Po komentarzu1F78 i istniejących skutkach stanu7 wykonano ostatni zapis
F582=0, rzeczywisty powrót do callera oraz zwolnienie listy pressure.
Domyślne zachowanie boundary_state7_apply zerujeF582; tylko wcześniejszy
punkt kontrolny006FA482 nadal odracza ten zapis. Dwudziesty pierwszy root
kończy się bez resetu stanu.

Dalszy natywny przebieg wcześniej trafiał na nieprzeniesiony odczyt
006CF257: indexed FLD tablicy00A15E44. Uzupełniono dokładny brakujący zakres
instrukcji **006CED5B..006CF5A5** w przygotowaniu prywatnego obrazu.
Dowód instrukcji każdego nowego scenariusza zawiera operand **006CF25A →
00A15E44**. Instrukcje i adresy źródłowe są sprawdzane wobec oryginalnego
EXE; nie zmieniono tablicy odległości ani jej wartości. Nie podstawiono
wyniku obliczenia.

## Właściwa gałąź bramki wznowienia

W kolejnym call, przed zegarem, osiągnięto cztery już obliczane losowania
bramki score/commentary:006C63E2,006C6410,006C6650,006C667E.
Niezerowy ostatni draw kieruje bezpośrednio na006C68D6. Wcześniejszy adapter
zatrzymywał tę drogę jako006C4290. Połączono rzeczywisty skok i dispatch po
aktualnym stanie: dla stanu7 jest to **006C4820**, a nie przygotowanie autu
006C4290. Nie dodano kolejnych losowań do tej ścieżki.

Stare przygotowanie autu zachowuje stan2. Niepołączone rodziny wznowień
zachowują granice. Na006C68D6 i006C4820 cała arena oraz15847 RNG są zgodne,
a checker wymaga zerowych energy/condition calls i braku przesunięcia czasu
w tym częściowym, przedzegarowym wywołaniu.

## Ustawienie zawodników przed selektorem stanu7

Rzeczywisty kontekst: strona0, piłka(4,2), stan7, F582=NULL. Podłączono
własny koniec boiska w006C4820:

- zwiększenieF5C6+side*36 i zapis strony255;
- odczyt surowego punktu layoutu z griduF56E/F572, indeks slot*216+162;
- rzeczywistą kolejność obu drużyn i20 slotów;
- odsunięcie przeciwnika, gdy jego punkt layoutu pokrywa się z piłką;
- istniejące grid_move, przeliczenie granic linii po każdym ruchu i właściwy
  warunkowy step_vertical(use_grid=true) własnej drużyny;
- zerowanie busy przez semantykę007160E0.

Po całym ustawieniu porównano wszystkie pozycje, liczniki i wskaźniki siatki,
granice linii oraz pozostałe bajty areny. Dalej oryginał wywołuje
**006CEB90(side0, kind7, NULL)** na006C49DF. Trzy rzeczywiste argumenty są
osobnymi porównywanymi metadanymi; wynik selektora nie jest wejściem portu.
To następna granica do usunięcia. Nie użyto uproszczonego selektora mode2
z przygotowania autu.

Weryfikacja dynamiczna dotyczy osiągniętego layoutu strony0 przy(4,2).
Lustrzane ramię własnego końca opiera się na kontrakcie statycznym i nie
jest dodatkowym pokryciem live. Pozostałe położenia oraz call zwolnienia
istniejącego posiadacza zachowują jawne granice.

| Wariant | Pełne/podjęte | RNG | Granica |
|---|---|---|---|
| parent-return |21/22|15847|006C68D6|
| restart7-select |21/22|15847|006C4820|
| restart7-prepare |21/22|15847|006C49DF|

Każdy wariant wykonano ponownie na końcowych źródłach. Powtórzenie i kontrola
neutralności obserwatora są identyczne. Nowe próby przekłamań obejmują cofnięcie
domen poszczególnych adapterów oraz zmianę surowej komórki gridu layoutu przy
jednoczesnej zmianie jej oczekiwanego końcowego bajtu; różnica musi wynikać
z obliczonych ruchów, nie z samego zmienionego wejścia.

**244/244 regresji pętli PASS**. Przekłamania **56/57/62 wykryte**;
po dwa nieaktywne deskryptory są wykazane osobno. Archiwum pętli:
**1353 surowe pliki /171 etykiet**, rejestr387 kontroli. Czyste odtworzenie
siedmiu archiwów: **1862 pliki surowe /923 pochodne**, zgodne SHA256;
różniące się lokalne pliki są chronione przed nadpisaniem.

Dokładne wyniki regresji, przekłamań i czystego odtworzenia:
[raport integracji](experiments/restart7-continuation-integration-20261030.json),
[regresja](experiments/regression-restart7-loop-batch-2026-10-30.json),
[czyste odtworzenie](experiments/loop-restart7-clean-restore-20261030.json).

Źródło to ten sam jawny wariant złożony: wcześniejsze zatrzymane wejście
roota plus osobno zachowane odczyty kalendarza/klubów/story. Bez nowych
pomiarów live i bez zmian EXE, runtime EXE, test.sav, tablicy RNG i wejścia.
21 rootów nie jest dowodem20 akcji tej samej klasy wymaganych przez G3.
