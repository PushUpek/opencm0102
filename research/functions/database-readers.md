# Czytniki bazy

Badanie statyczne 2026-10-14, EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Wspólny interfejs pięciu funkcji: uchwyt pliku, wybór ścieżki I/O, bufor docelowy, rekord indeksu. Zero oznacza błąd. Dla wyboru I/O = 0 używane są funkcje podobne do stdio; alternatywnej ścieżki nie nazwano jeszcze definitywnie.

| Adres | Nazwa w Ghidrze | Potwierdzone zachowanie |
| --- | --- | --- |
| 0x0054DB50 | cm_db_read_clubs | format 2: odczyt count × 581; format 1: delegacja do 0x0054DC90 |
| 0x0054E630 | cm_db_read_staff_v2 | wymaga formatu 2, odczyt count × 110 |
| 0x0054E780 | cm_db_read_staff_v1 | wymaga formatu 1, odczyt count × 157 |
| 0x0054E880 | cm_db_read_nonplayers | format 2: count × 68; format 1: 0x0054E9A0 |
| 0x0054F030 | cm_db_read_players | format 2: count × 70; format 1: 0x0054F150 |

Nazwy player/nonplayer wynikają z przepływu loadera i diagnostyki; znaczenie poszczególnych pól wymaga dalszego badania.

## Kluby

Obie tabele typów 0 i 1 używają 0x0054DB50. Po udanym odczycie formatu 2 funkcja zmienia 16-bitowe pole +0x80 z 0 na 1. Potwierdzenie asemblerem: 0x0054DC39–0x0054DC50. Znaczenie biznesowe pola nieustalone.

Format 1 jest czytany pole po polu. Między innymi bajt wejściowy jest rozszerzany do pola 16-bitowego +0x80, zero zmieniane na jeden, następnie mnożony przez 500. Nie wolno zastosować tej transformacji do formatu 2. Inne pola i rozmiar formatu 1 wymagają osobnej tabeli mapowania.

## Personel

Lokalny indeks wybiera format 1 (157 bajtów). Loader 0x00528540 używa bufora 0x00AE2404, następnie przenosi dane do tablicy rekordów 110-bajtowych 0x00AE23BC oraz tablicy 52-bajtowej 0x00AE23C8.

Przykładowe mapowanie widoczne w dekompilacji (znaczenie pól niepotwierdzone):

- dysk +0x91 → runtime +0x61 (4 bajty);
- numer iteracji → runtime +0x65;
- dysk +0x99 → runtime +0x69 (4 bajty);
- dysk +0x61, +0x65, …, +0x8D → osobny rekord +4, +8, …, +0x30;
- numer iteracji → osobny rekord +0.

Kopiowanie dat odbywa się przez 0x00417C10 i nie zostało jeszcze odtworzone.

## Diagnostyka Odin

Z katalogu repozytorium:

```bash
/opt/homebrew/bin/odin run tools/inspect_db -- game/Data
```

Wynik: `research/database_sections.csv` (same metadane). Czytnik potwierdził 22 wpisy i zgodność długości wszystkich niepustych sekcji. Rozmiary bez analizy czytnika oznacza jako `inferred_from_extent`.

Niezależna kontrola Pythonem porównała wszystkie nazwy i cztery pola uint32 każdego wpisu. Dodatkowo sprawdzono odrzucanie: uciętego indeksu, nieznanego formatu, offsetu poza plikiem, błędnej liczby rekordów i ścieżki wychodzącej poza katalog.

To jest czytnik indeksu i walidator zakresów; nie jest jeszcze importerem obiektów świata gry.

## Środowisko wykonania

Odin: dev-2026-10:84bc3fc21. Znaleziono CrossOver i istniejącą butelkę `cm01-02` (win64). Nie uruchamiano gry, nie zmieniano butelki i nie potwierdzono dostępności debuggera. Następny eksperyment powinien działać na kopii danych.
