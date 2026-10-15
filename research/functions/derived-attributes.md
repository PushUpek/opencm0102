# Dalsze przeliczenia pól — 2026-10-15

EXE SHA-256 `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.

Odtworzono w Odin pętlę 0x006F0426–0x006F05B6. Przelicza 63 pola int16 pod offsetami +0x11A..+0x196 obiektu meczowego zawodnika. Wybór jednego z ośmiu wzorów wynika z oryginalnej tabeli pod 0x006F05E8.

## Wynik testu

| Test | Porównania | Różnice |
| --- | ---: | ---: |
| Osiem gałęzi, wszystkie wartości wejściowe int16, 17 wartości kary, 3 precyzje | 26738688 | 0 |
| Rzeczywisty dispatcher, 256 wektorów 63 pól, te same kary i precyzje | 822528 | 0 |
| Razem | 27561216 | 0 |

Oba testy wykonują oryginalne instrukcje i helper konwersji w CrossOver. Drugi sprawdza również mapowanie indeksów pól na gałęzie; nie opiera się wyłącznie na osobnym teście każdego wzoru. Program porównuje pełne wyniki int16, w tym zawijanie dolnego słowa przy dużych wartościach. Brak saturacji jest częścią zachowania oryginału.

Kod: `src/sim/penalty/derived.odin`. Powtórzenie:

```bash
python3 tools/penalty_oracle/run_derived.py
```

Raport: `research/experiments/derived-attributes-result.json`. Mapa: `research/structures/derived-attribute-table.json`.

## Zakres zgodności

Precyzja x87 24/53/64 bitów, round-to-nearest-even, konwersja końcowa obcina w stronę zera. Każda operacja zmiennoprzecinkowa ma odtworzone własne zaokrąglenie. To istotne dla stałych takich jak 0.13, 0.775 i 1.8 oraz wartości tuż przy liczbach całkowitych.

Testy nie obejmują wszystkich kombinacji kary i starej wartości: stara wartość jest wyczerpana, kara ma 17 dobranych wartości. Nie obejmują wcześniejszego tworzenia 63 wejść ani następującego wywołania 0x006F44A0. Nie jest to ślad meczu ani dowód, że znamy nazwy wszystkich pól.

## Warstwy danych

Trzeba rozróżniać:

1. Bajty atrybutów w 70-bajtowym rekordzie player.
2. Robocze wartości float w obiekcie zawodnika używanym przez mecz.
3. Dalsze pola int16, w tym kombinacje kilku wartości roboczych, przeliczane badaną tabelą.

63 pola z trzeciej warstwy nie są automatycznie 63 atrybutami widocznymi na ekranie. Poprzedzający kod tworzy też średnie i kombinacje. Nadanie wszystkim nazw znanych z profilu zawodnika byłoby nieuzasadnione.

## Pierwsze powiązania z nazwami

Forum wskazało projekt agevak/CM0102. Odczytano jego deklaracje rekordu player i źródło patcha InMatchAttributesRaw, przypięte do commita `4e18ac82878b9d2b3c03cddf53c9e9f6b888e605`. 20 bloków deklarowanych starych bajtów zgadza się dokładnie z naszym EXE; 2 nie są mapowane, a 4 się różnią. Nie zastosowano patcha. Różnice zapisano zamiast pomijać.

Nazwy poniżej pochodzą ze źródła społeczności. Lokalna analiza 0x006EC010 potwierdza odczyt wskazanego bajtu i przepływ do wskazanego pola float, ale pełne zachowanie tych wzorów nie jest jeszcze portem:

| Bajt player | Nazwa społeczności | Pole float obiektu meczowego |
| --- | --- | --- |
| +0x23 | Crossing | +0x8D |
| +0x24 | Decisions | +0x91 |
| +0x26 | Dribbling | +0x95 |
| +0x27 | Finishing | +0x99 |
| +0x2A | Handling | +0xA5 |
| +0x2B | Heading | +0xA9 |
| +0x31 | LongShots | +0xB1 |
| +0x42 | Versatility | +0xED |

Są to powiązania źródło→wartość robocza; część wartości ma dodatkowe modyfikatory, progi i przeliczenia. Nie są bezpośrednią mapą do wszystkich pól +0x11A..+0x196.

Źródła i ograniczenia etykiet: `research/structures/player-record-community-labels.json`, `research/experiments/community-byte-check.json`, `research/sources.md`. Nie importowano obcej implementacji funkcji; port powstał z instrukcji naszego EXE.

## Następne kroki

- Prześledzić tworzenie pól int16 z roboczych float i oznaczyć pola będące kombinacjami.
- Sprawdzić zapis i odczyt obu masek w kodzie taktyki oraz ich związek z pozycją bazową i strzałką.
- Przechwycić control word x87 oraz rzeczywisty obiekt zawodnika podczas meczu.

## Pierwszy port roboczych float: Decisions i Handling

2026-10-15: `src/sim/penalty/working.odin`, procedura `working_attribute`.
Oryginalne przedziały: 0x006ECCF0..0x006ECD31 (player+0x24 → obiekt+0x91)
i 0x006ECEF7..0x006ECF3E (player+0x2A → obiekt+0xA5).
Nazwy pochodzą z wcześniej sprawdzonej mapy społeczności; port zachowuje
wspólny wzór i nie nadaje zgadywanej nazwy polu int16 obiekt+0x3B.

Dla tych dwóch fragmentów operacje są następujące:

1. Sign-extend bajt umiejętności, podwój go i dodaj signed int16 z +0x3B.
2. Odejmij float32 wcześniejszego modyfikatora z lokalnego stosu +0x14.
3. Pomnóż przez binary64 pod 0x00967880: bity 0x3FB999999999999A,
   czyli 3602879701896397 / 2^55 (przybliżenie 0.1).
4. Zapisz float32. Porównaj jeszcze niezapisany wynik x87 z zerem;
   jeśli ujemny, zastąp zapis zerem.

Oryginalna kolejność zaokrągleń jest zachowana: precyzja x87 przy
odejmowaniu i mnożeniu, następnie osobne zaokrąglenie zapisu float32.
Port oblicza dyadyczne liczniki w int128, korzystając z `round_dyadic`.
API jawnie ogranicza modyfikator do skończonych wielokrotności 2^-16
w przedziale [-65536,65536]; pozostałe wartości odrzuca. To częściowy
zakres liczbowy, nie twierdzenie o pełnej domenie oryginału.

`python3 tools/penalty_oracle/run_working.py`

[Raport](../experiments/working-attributes-result.json): 18 874 368
porównań, zero różnic w bitach float32. Obejmuje wszystkie wartości
int16 wspólnego pola, sześć signed bajtów umiejętności (0,1,10,20,-128,127),
osiem modyfikatorów (0, ±2^-16, 0.125, 5.5, 20, ±65536), oba fragmenty
oraz precyzje x87 24/53/64, nearest-even. Nie wyczerpuje wszystkich
umiejętności i obsługiwanych modyfikatorów.

Oracle mapuje oryginalne EXE, relokuje cztery operandy stałych i zastępuje
kontynuacje fragmentów instrukcją RET. Wrapper przekazuje ESI obiektu,
EBP=0 oraz lokalny modyfikator. Pierwszą próbę odrzucono: wrapper miał
błędny offset uwzględniający adres powrotu CALL. Po poprawieniu przekazania
stosu wykonano pełny korpus od nowa; raport dotyczy wyłącznie udanej próby.
Pliki game/ nie były zmieniane.

Nadal otwarte: wcześniejsze obliczenie +0x3B i modyfikatora, pozostałe
robocze pola float, ich przejście do kombinacji int16 i ślad pełnego meczu.
Te dwa fragmenty występują przed wywołaniem kary pozycyjnej; same jej
nie zawierają. Nie potwierdzają całej funkcji odświeżania 0x006EC010.
