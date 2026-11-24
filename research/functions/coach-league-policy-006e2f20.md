# Liga: pozostała polityka9A0CB w006E2F20 (2026-11-19)

C kończy własny replay przed oceną w kroku159,clock205. Wywołujący
006E1090 po sprawdzeniu pierwszej kolejki ustawia bit10000 i przekazuje
9A0CB. Nie jest to polityka8A0CB z dodanym nieużywanym bitem.

Model148 z rekordem trenera AI ma osobny dowód49152 przypadków dla
8A0CB/8A1CB. W C nadal jawnie zatrzymuje9A0CB. Nie dostarcza oryginalnej
macierzy ocen ani późniejszych danych jako wejścia portu.

## Natywne zależności bitu10000

006E5Bxx..006E6007 korzysta z rzeczywistego powiązania80B zwracanego
przez004CF5F0. Nie jest to indeksowy rekord bazy79B. Używa pól+44,+45
oraz górnego półbajtu+4F;inne warianty warunkowo sięgają po+3E/+3F,
początkową kondycję i zegar meczu. C zawiera te surowe powiązania.

Dla stanów1/2/3 pojawia się dodatkowy odczyt008C7260. Przykładowe
wywołanie006E5C43/5C4A pobiera ECX z globalnego DE1F54 i przekazuje
rekord zawodnika. Oryginalny008C7260:

- zwracaNULL dla wygenerowanego staff_id>=AE2364;
- odczytuje8-bajtowy rekord flag spod object+86E + staff_id*8;
- gdy bit20 pierwszego bajtu jest zerowy, zwracaNULL;
- w przeciwnym razie przeszukuje uporządkowaną tablicę14-bajtowych
  rekordów spod object+93A,licznośćobject+93E,komparator008E55C0.

Dodatni wynik może prowadzić do008C7560 z kontrolą państwa klubu+76,
0053D740,powiązania+35 i tej samej tabeli. Pola wyniku+4/+6 zawierają
liczniki używane w proporcji. Potrzebna jest pełna walidacja tej gałęzi.

## Dalsza praca

Sprawdzenie surowych wejść C i D potwierdziło brak odczytu DE1F54.
Raport: [brak wejścia](../experiments/g4-coach-league-policy-input-gap-2026-11-19.json).
Dodać ograniczony kolektor
flag/tabeli i sprawdzić go na kontrolowanym czytniku. Zebrać kontekst na
zatrzymanym wejściu kolejnego meczu;nie uzupełniać C/D odczytem później
zmienionego stanu. Potem porównać pełny oryginał006E2F20 dla9A0CB i
wrócić do ciągłego replayu. Braków nie zastępować założeniemNULL.

Dokładne dekompilacje i ASM są w archiwizowanym katalogu
build/g4-league-20261118a-investigation oraz plikach
build/g4-league-20261119c-*.asm. Projekt Ghidra i plik EXE pozostają
niezmienione względem przypiętego SHA256 programu.

## Aktualizacja155

Kolektor jest włączony w pełne nagranie E;16 kontroli czytnika PASS,
pakiety wejścia/wyjścia SHA256 i powtórny odczyt. E ma32 rekordy flag
i111 rekordów tabeli14B,staff986 z dodatnim bitem20. Model152 obsługuje
wyłącznie udowodnione zerowe flagi lub staff wygenerowany. Osobny
pełny oryginał006E2F20:49152 przypadki9A0CB/9A1CB,PC24/53/64,
powtórka,CW/TOP,3 mutacje,0 różnic. E155 dochodzi123 pełnych kroków
(zegar184),następnie006E2F20. Nie jest to pełny dowód dodatniego
008C7260/008C7560. Dodatni odczyt może wymagać flagi narodowości+7F
dla0053D740;nie wolno traktować nieprzechwyconych bajtów jako zera.
Dalszy pomiar powinien zebrać również te surowe zależności na wejściu.

Diagnoza własnego stanu w chwili zatrzymania potwierdziła9A0CB,staff986,
stan powiązania2 i dodatni bit20. Rekord tabeli14B jest obecny;surowy
bajt narodowości+7F nie był przechwycony. Zera dopełnienia areny nie są
danymi gry. [Dowód braku wejścia](../experiments/g4-coach-season-positive-input-gap-2026-11-19.json).
