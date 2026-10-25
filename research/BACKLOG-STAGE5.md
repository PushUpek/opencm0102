# Backlog etapu 5 — zamrożony do G3

Data zamrożenia: 2026-10-25. Warunek odmrożenia: **brama G3**
(pierwsza klasa akcji end-to-end + 5 minut ciągłego przebiegu).

Ten plik jest warstwą routingu, nie nową listą zadań. Wszystkie 96 otwartych
pozycji z [STAGE-5-TODO](STAGE-5-TODO.md) pozostaje w źródle; tutaj są
pogrupowane według powodu odroczenia. Nic nie zostało usunięte.

## Zasada powrotu

Pozycję można odblokować tylko wtedy, gdy:

1. konkretna bramka G1–G5 jest przez nią **zablokowana** (nie „byłoby lepiej”),
2. istnieje wpis w [CRITICAL-PATH](CRITICAL-PATH.md) z numerem C#,
3. wiadomo, które zadanie T# ją wykona i jaki test to potwierdzi.

Bez tych trzech punktów pozycja czeka — nawet jeśli jest łatwa.

## Grupy

### B1. Pamięć, CRT i pule 419840
Pełny alokator pul, błędy regionów, presja pamięci, późne błędy alokacji,
diagnostyczne formatowanie, warianty `malloc/realloc`, utrata i odzyskanie
bufora. Ważne dla wierności pamięci i przyszłych błędów, **nie dla pierwszego
poprawnego meczu**.
Przykłady: `STAGE-5-TODO.md` — sekcje „Nowa seria 1–5”, „Późniejsze błędy CRT”,
„Pełny 419840 po utracie bufora”.

### B2. Lokalizacja, gramatyka i GUI
3013, formattery tekstu, odmiana, tłumaczenia, resolver nazw, konstrukcja GUI,
renderer. Nie są warunkiem M10 według `PLAN.md`; losowania prezentacji wrócą
tylko wtedy, gdy wpływają na wspólny PRNG.
Przykłady: „Seria 1–6 — bramka kandydata…”, „Nowa seria 1–5 — renderer…”.

### B3. Aktywna reakcja 81 live
Brak kandydatów w setkach rekordów to luka **walidacji**, nie dowód braku
implementacji. Osobny scenariusz, po G3.
Przykłady: pozycje „6. Aktywna81 live” w seriach z 24.10.

### B4. Rzadkie aliasy i warianty pamięci
Nakładanie wskaźników, zmiany rozmiaru, duże przesunięcia od zerowej bazy,
niejednorodne bufory. Port ma jawną domenę; szersze aliasy wracają, gdy
scenariusz je osiągnie.
Przykłady: „dowolne aliasy”, „duże przesunięcia”, „niejednorodne bufory”.

### B5. Historyczne serie i pomiary, które nie blokują śladu
Starsze wpisy „Najbliższa seria wykonawcza”, pojedyncze pomiary live bez
pełnego śladu, wcześniejsze warianty tego samego helpera. Zostają jako
historia; nie są liczone do postępu.
Przykłady: `STAGE-5-TODO.md` — sekcje z 21.10 i wcześniejsze.

### B6. Etap 6/7
Dzień, sezon, trening, transfery, finanse, zapis/odczyt, raylib, długie
przebiegi. Poza zakresem etapu 5.

## Czego nie odkładamy

- C0–C15 z [CRITICAL-PATH](CRITICAL-PATH.md),
- naprawy czerwonej regresji (T1),
- runnera i zapisu nieudanych przebiegów (T2),
- nazw w Ghidrze (T3) — to warsztat, nie funkcja meczu.

## Przegląd

Przy każdej bramce: spojrzeć na listę, sprawdzić czy któraś grupa B1–B6
zablokowała test. Jeśli nie — nie odmrażać. Jeśli tak — dopisać C# i zadanie.
