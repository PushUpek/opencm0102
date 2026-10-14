# Diagnostyka indeksu CM 01/02

```bash
/opt/homebrew/bin/odin run tools/inspect_db -- game/Data
```

Program tylko czyta pliki. Wypisuje CSV z 22 sekcjami, sprawdza zakresy i rozmiary. Obsługuje obecny indeks długości 1482 bajtów; odrzuca inne warianty zamiast zgadywać ich układ. Nie dekoduje jeszcze obiektów świata. Podstawa rozmiaru jest podana w kolumnie `basis`.

Opis dowodów: `research/functions/database-readers.md`.
