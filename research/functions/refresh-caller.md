# Cały caller odświeżania

## Pomiar przygotowania meczu — 2026-10-16

Osobny przebieg Arsenal–Liverpool, Charity Shield, 12.08.2001 PM:
22 kolejne wywołania dla slotów 0..10 obu stron jednego obiektu meczu,
wszystkie z aktualizacją włączoną. Pomiar nastąpił przy przygotowaniu meczu,
przed potwierdzeniem składu. 374 próbki control word mają `0x027F`
(PC53, nearest): wejście callera, refreshu i PRNG oraz wyjście callera.
308 wywołań PRNG daje dokładnie 14 końcowych losowań na zawodnika;
nie wystąpiły dodatkowe losowania cech. Wszystkie obserwowane stany przed
losowaniami i na końcu callera zgadzają się z modelem przejść.
Wyniki losowań są przewidywane z tych stanów, nie próbkowane na powrocie.
[Raport](../experiments/live-match-trace-result.json).

Programowe breakpointy tymczasowo zmieniały pamięć procesu i jego timing.
Po 22 wywołaniach debugger odłączył się; niezależny odczyt potwierdził
przywrócenie wszystkich czterech instrukcji i działający proces gry.
Pliki EXE pozostały bez zmian. To nie dowód całego meczu, zmian zawodników
ani wszystkich wątków. Brak losowań cech w tej próbce nie wyklucza ich gdzie indziej.

## Replay wejść rzeczywistego meczu — 2026-10-16

Pełne oryginalne006EECB0..006F05C7 oraz006F44A0..006F45F1 wykonano
na zapisanych wejściach22 zawodników Waterford Utd–Arsenal. PC24/53/64
i oba argumenty aktualizacji dają132 niezależne przypadki. Porównano
28116 wartości z Odin;zero różnic. Oba wykonania są powtarzalne.

Na przypadek:34 bity float32,63 wejścia i63 wyjścia int16,karę,licznik,
10 bajtów pomocniczych,10 wynikowych bajtów losowych,14 granic i14 wyników
losowań oraz3 pola końcowego stanu PRNG. Komparator wykrywa kontrolowaną
zmianę pojedynczego bitu. [Raport](../experiments/live-refresh-caller-result.json).

Wariant CM_LIVE_REPLAY korzysta z dotychczasowych relokacji i hooków
diagnostycznych. W osobnym procesie odtwarza dynamiczne zakresy pamięci
pod zapisanymi adresami,odrzuca kolizje,zachowuje tożsamości wskaźników.
Globale i tablica trafiają do prywatnego PE;wskaźniki PRNG są relokowane.
Każde wywołanie przywraca ten sam zrzut sprzed Kick Off. Gra nie jest
uruchamiana ani odczytywana. Oryginalny plik EXE pozostaje bez zmian.

Dodanie opcjonalnego wariantu nie zmienia skompilowanych pięciu sekcji
ani relokacji domyślnego harnessu syntetycznego względem548ef6b.
[Kontrola kompilacji](../experiments/refresh-caller-build-isolation.json).

Dowód obejmuje ten jeden kontekst,graczy boiskowych i zwykłe kluby.
Nie ustala faktycznego trybu x87 na wejściu funkcji ani kolejności PRNG
w żywym meczu;nie jest odtworzeniem całego przebiegu spotkania.

Oryginał: `006EECB0..006F05C7`, wywoływane `006EC010..006EECA9`
i `006F44A0..006F45F1`. SHA-256:
`0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Port kompozycji: `src/legacy/match/refresh_caller.odin`.

## Trzy bramki

| Wariant pełnego przebiegu | Przypadki | Porównania | Różnice |
| --- | ---: | ---: | ---: |
| Obliczana kara i licznik drużyny | 98304 | 40206336 | 0 |
| Także dziesięć bajtów pomocniczych | 98304 | 41189376 | 0 |
| Także końcowy helper i stan PRNG | 98304 | 45219840 | 0 |

Każdy korpus wykonuje PC24/53/64, nearest-even. Oryginalne instrukcje
wykonano w prywatnie mapowanej kopii PE przez CrossOver; nie uruchamiano
entrypointu i nie zmieniano pliku gry. Relokowano stałe i tabele oraz dodano
migawki diagnostyczne. Najnowszy wariant nie wstrzykuje kary i nie pomija
bajtów ani końcowego helpera. Trampoliny zachowują zastępowane instrukcje;
przed helperem zapisują stan PRNG dla wcześniejszych punktów kontrolnych.

## Kara i bajty

`compute_unscaled` współdzieli naliczanie przed skalowaniem między starszym
API `compute` i nowym `compute_working`. Stare API nadal wymaga całkowitej
wszechstronności1..20. Kontrola na niezmienionym oryginalnym korpusie:
18874368 przypadków i37748736 porównań kary/licznika,zero różnic.

Pełne odświeżanie zapisuje `+ED` jako float32 z signed bajtu `skill42`.
`refresh_with_penalty` korzysta z tego samego wejścia oraz masek aktualnej
strony i slotu; nie korzysta z zewnętrznej gotowej kary. `scale_working`
zachowuje binarne stałe1.079 i0.0395 oraz kolejność operacji x87.
Korpus obejmuje cały signed zakres-128..127 wartości `+ED`.
Atrybuty pozycji0F..1A pozostają w kontrakcie0..20.

`auxiliary_bytes` tworzy `+10E..+117`. Kara jest dzielona signed przez3
z obcięciem do zera. Dolne ograniczenie2 jest stosowane przed konwersją;
zapis zachowuje dolny bajt, więc duża wartość może dać signed liczbę ujemną.
Pole `+113` używa w oryginale CRT `pow(base,2)`, z argumentem zapisanym jako
double; port używa binary64 modelu kwadratu. Dowód dotyczy bajtowych wyników
w badanym korpusie, bez twierdzenia o identycznych pośrednich80 bitach CRT.

## Czternaście losowań

`auxiliary_rolls` odczytuje wszystkie bajty wejściowe jako signed.
Pierwsze dwie granice to signed low-word konwersji
`+4D * binary32(0.0025)`, plus signed `+10E`, minus25.
Kolejne granice pochodzą z `+110,+111,+112,+113,+114,+10F,+115,+116,+117`.
Dla pięciu pól wykonywane są dwa losowania i wybierane maksimum.
Łącznie14 wywołań zapisuje10 bajtów `+104..+10D`.

Test porównuje14 granic,14 wyników,10 bajtów i końcowy CRT/index/bias.
Zawiera1376256 wywołań,274174 ujemnych granic,936 zerowych granic
oraz64824 przypadki zawinięcia tabeli. Stan jest kontynuowany po wcześniejszych
losowaniach50/20/25. Granica zero zachowuje oryginalny brak przesunięcia strumienia.

## Granice dowodu i odtwarzanie

To test syntetycznych migawek. Zawiera aliasy pierwszego/drugiego rekordu,
klub3/95, jeden rodzic, dziedziczoną kontrolę staff i obie strony meczu.
Inne niepoprawne wejścia lookupu i dwa poziomy rodziców mają osobne testy.
Korpus nie wyczerpuje kombinacji atrybutów pozycji; sześć z12 bajtów pozycji
jest zerowych w integracji. Pełniejszy korpus pozycji pokrywa osobny test kary.
Obsługiwany jest CRT mode0, nearest-even i skończone ograniczone floaty.
Rzeczywiste wejścia i ograniczony pomiar x87/PRNG opisano powyżej. Pełny ślad całego spotkania pozostaje poza tym dowodem.

Uruchomienia z katalogu repozytorium:

```sh
python3 tools/penalty_oracle/run_refresh_with_penalty.py
python3 tools/penalty_oracle/run_refresh_with_auxiliary.py
python3 tools/penalty_oracle/run_refresh_caller.py
```

Raporty z hashami: `research/experiments/refresh-with-penalty-result.json`,
`refresh-with-auxiliary-result.json`, `refresh-caller-result.json`,
`penalty-compatibility-result.json`. Oryginalne instrukcje i stałe:
`research/experiments/refresh-caller-static.json`.
