# G2 — pełne nagranie publikacji i kontuzja, 2026-11-18

**G2 pozostaje otwarta.** Starszy17a nadal ma zaakceptowane787 pełnych
kroków. Nowy pomiar `g2-publication-20261118a` obejmuje cały oryginalny
mecz, lecz zgodny fragment własnego portu kończy się po152 krokach.
Nie wolno łączyć liczby kroków dwóch spotkań ani przenosić ich wejść.

## Nowe dane oryginału

Z izolowanego `cm-analysis`, PID Windows204, nagrano Friendly1.FC Köln–
Manchester United0:3 od widocznego Kick Off przez HT do terminalnego
powrotu. Zrzut FT był czarny i nie jest dowodem wizualnym; koniec i wynik
potwierdzają surowy powrót i metadata spotkania.

- 739 powrotów:737 zwykłych,status4 w366,status2 w738;
- zegar0→1027, HT495/period990, FTperiod0;
- 575609 losowań wewnętrznych i80 losowań wywołującego;
- 1478 próbek40×446B, zgodne z osobnymi zrzutami wejścia i wyjścia;
- brak zmian zawodników między końcem kroku a następnym wejściem;
- brak niezarejestrowanych zmian stanu RNG po uwzględnieniu wywołującego;
- sześć przywróconych punktów przerwania, niezmienione EXE i trzy zapisy gry.

`experiments/g2-publication-20261118a-native-integrity.json` przypina SHA
surowych plików oraz źródeł kolektorów. B67DC8 jest niezerowym wskaźnikiem;
lista z match+478E ma surowy pusty nagłówek14B zarówno na wejściu, jak
na wyjściu. Fixture ma ID72,etap1,40=1. Każdy pakiet publikacji jest
przypięty do konkretnego zatrzymanego wejścia/wyjścia, przeczytany ponownie
i połączony SHA z głównym pakietem. To nowe dane, bez uzupełniania17a.

Teksty482 wariantów i70 metryk glifów odczytano dwukrotnie w tym samym
procesie po nagraniu. Są to niezmienne zasoby renderera; nie podają decyzji
silnika, wyników pomocników ani mutowalnego stanu do odtworzenia.

## Zgodny fragment portu

Capability135 zatrzymuje nowy mecz w kroku34 na00713769. Capability136
zachowuje identyczny graf wejściowy i dodaje trzy rzeczywiste kontynuacje:

1. 00713741 wymusza przypadek3 po poprzedniej akcji3B. Przekierowanie
 trafia do istniejącego00700BD0/00702050, z zachowaniem checkpointu.
2. 006D0B60 publikuje komunikat o poważnej kontuzji, usuwa zawodnika
 z siatki, zachowuje poprzedni slot w1A, zapisuje19=FE i minutę22.
 Wymiana buforowanego kapitana/bramkarza pozostaje jawną granicą.
3. 006E114A dla slotuFE odczytuje rolę z zachowanego1A, zeruje rolę
 wtórną i używa tego slotu dla opcji taktycznych. Przebudowa składu AI
 korzysta z własnego wyboru, przypisania, zmiany i odświeżenia drużyny.

`prepare_injury_follow_context.py` zmienia wyłącznie capability135→136
oraz hash początkowej areny. Nie przyjmuje natywnego wyboru strzału,
kontuzjowanego gracza, przypisania składu ani wyniku RNG.

Zaakceptowane okno152: zegar0→187,120034 uporządkowanych losowań,
304 próbki kolejki i stanu fizycznego. Osobny checker porównuje wszystkie
40×446B w każdej z304 próbek: zero różnic,exit0. Obejmuje kontuzję Helbiga
oraz wynikającą z niej przebudowę składu AI.

Cały dalszy przebieg jest diagnostyczny. Pierwsza różnica RNG występuje
w kroku152 przy indeksie120456: bound20 zamiast60; kolejka zawiera inny
komunikat. Później port zatrzymuje się na006FAC41. Dopasowanie samych
rekordów zawodników dalej nie uprawnia do zaakceptowania tych kroków.

Regresja bieżących źródeł: **558 PASS /7 KNOWN-RED /0 FAIL**,9 pakietów
Odin PASS. Raporty `g2-publication138-core-regressions-2026-11-18.json`
i `g2-publication138-packages-2026-11-18.json` utrwalają wynik i źródła.
Archiwum31 zachowuje surowy nowy mecz, przygotowane wejścia, źródła
checkera pełnych rekordów i poprzednie30 archiwów.

## Co pozostaje

Najpierw odtworzyć komunikat w kroku152 i kolejne osiągalne gałęzie.
Następnie podłączyć surową publikację, własne00896290/006D1CC0 oraz
zweryfikowane modele zawodników/menedżerów/klubów do ostatniego kroku.
Dwa warunki tworzenia dodatkowych powiadomień są fałszywe dla31 surowych
rekordów personelu tego nagrania. Nie jest to dowód braku wcześniejszych
losowań w gałęzi skargi po zmianie zawodnika.

Roboczy port publikacji w `build/g2-publication138-development/port/`
nie stanowi zaakceptowanej implementacji. Nie został podłączony do źródeł
produkcyjnych ani użyty do zastąpienia danych oryginału. G2 wymaga własnego
końcowego statusu, pełnych rekordów/kolejki/RNG i końcowej areny.
