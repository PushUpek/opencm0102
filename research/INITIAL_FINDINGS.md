# Pierwsze ustalenia — 2026-10-14

Badany EXE: SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Adresy poniżej to adresy wirtualne przy bazie 0x00400000.
Metoda: odczyt przez MCP Ghidry oraz bezpośrednia inspekcja lokalnych danych. Bez uruchamiania gry.

## Materiał bazowy

- Manifest `manifest.json`: 812 plików, rozmiary i SHA-256; zawiera metadane, bez zawartości gry.
- Ghidra jest podłączona do właściwego EXE; hash zgadza się z plikiem na dysku.
- Ciąg `3.9.68` znajduje się pod 0x00AD4394. Potwierdza deklarację wersji w pliku, ale nie wyklucza patchy.
- `cm0102_GDI.exe` ma inną sumę i rozmiar: 7188480 zamiast 7192576 bajtów. Zgodność silników nie została sprawdzona.
- Nie wykonano kopii otwartego projektu Ghidry ani eksportu konfiguracji analizatorów.

## Ścieżka wczytywania bazy — potwierdzenie statyczne

- Tekst `index.dat`: 0x009B5C48. 26 odwołań w dwóch funkcjach: 0x00528540 i 0x0052DAD0.
- Funkcja 0x00528540 wyświetla `Loading database`, otwiera indeks, czyta dwa pola po 4 bajty, następnie 22 rekordy po 67 bajtów do 0x00AE1A80. Znaczenie pierwszych dwóch pól pozostaje nieustalone.
- Funkcja 0x0054D580 buduje ścieżkę i otwiera plik w trybie `rb` (tekst pod 0x0098F928). Dekompilator nadał jej typ zwrotny void; użycie przez wywołujących wskazuje na zwracany uchwyt. Sygnatura wymaga korekty po sprawdzeniu asemblera.
- Funkcja 0x00945BFE zachowuje się jak fread: bufor, rozmiar elementu, liczba elementów, strumień; zwraca liczbę odczytanych elementów.
- Funkcja 0x00528540 przechodzi po rekordach indeksu krokiem 0x43, wybiera rodzaj tabeli z pola +0x33 i ustawia pozycję pliku na podstawie +0x3B.
- Dla tabeli typu 0 (club.dat) wywołuje 0x0054DB50. To następny punkt analizy czytnika klubów.

## Szkic index.dat

Plik lokalny ma 1482 bajty: 8 + 22 × 67. Brak dodatkowej części; loader próbuje odczytać kolejny bajt do zmiennej zainicjalizowanej zerem. Zachowanie przy EOF wymaga uwzględnienia przy implementacji.

| Offset w rekordzie | Rozmiar | Znaczenie i pewność |
| --- | --- | --- |
| +0x00 | zmienny tekst zakończony NUL | nazwa pliku, potwierdzona użyciem jako ścieżka |
| przed +0x33, po nazwie | nieustalony | nie interpretować jako padding ani stabilne dane |
| +0x33 | 4 | typ tabeli, potwierdzony instrukcją switch |
| +0x37 | 4 | liczba rekordów, potwierdzona użyciem w alokacji |
| +0x3B | 4 | offset sekcji w pliku, potwierdzony użyciem przy seek |
| +0x3F | 4 | wariant formatu; wartości 1/2, dokładna semantyka do ustalenia |

Przykłady z lokalnych plików:

| Plik / typ | Liczba | Offset sekcji | Obserwacja |
| --- | ---: | ---: | --- |
| club.dat / 0 | 13214 | 0 | 7677334 bajtów = 13214 × 581 |
| staff.dat / 6 | 169342 | 0 | następna sekcja zaczyna się przy 26586694 = 169342 × 157 |
| staff.dat / 8 | 0 | 26586694 | sekcja pusta |
| staff.dat / 9 | 30865 | 26586694 | do następnej sekcji: 30865 × 68 bajtów |
| staff.dat / 10 | 139769 | 28685514 | do końca pliku: 139769 × 70 bajtów |

Ważna różnica: dla staff typu 6 loader alokuje obiekty po 110 bajtów i posiada osobną ścieżkę bufora po 157 bajtów. Nie wolno utożsamiać rozmiaru rekordu na dysku z obiektem runtime. Pełne mapowanie pól wymaga dalszej analizy.

## Forum

Źródła zaplanowane w PLAN.md pozostają punktami startowymi. Próby pobrania 2026-10-14:

- https://champman0102.co.uk/viewtopic.php?start=750&t=1540 — HTTP 403.
- https://champman0102.co.uk/viewtopic.php?t=10790 — HTTP 403.
- https://champman0102.co.uk/viewtopic.php?p=62437 — cache miss.

W tej sesji nie potwierdzono żadnej formuły ani adresu na podstawie treści forum. Nie przeniesiono hipotetycznych nazw do Ghidry.

## Kolejne kroki

1. Sprawdzić asembler odczytu indeksu i sygnatury funkcji I/O.
2. Zbadać 0x0054DB50 oraz odpowiednie gałęzie typu 6/9/10 w 0x00528540.
3. Zapisać reprodukowalny dekoder indeksu i raport sekcji; potem importer diagnostyczny Odin.
4. Ponowić dostęp do forum inną dostępną metodą i porównać konkretne ustalenia z EXE.
