# Pełne pole +0x99

EXE SHA-256: `0c78e7da6d0bcb4603fa179449bbe6d1b6b5e1c627a22c445d14d489bd9bff86`.
Port: `src/sim/penalty/working_99.odin`. Cały zakres pola:
`0x006ECDCA..0x006ECEF6`.

## 1. Baza i uporządkowane korekty masek

`working_99_masks` odtwarza `0x006ECDCA..0x006ECEA9`:

1. Float32 local+0x14 mnożony jest przez binary64(0.67) z precyzją x87,
   następnie zapisywany jako binary64 local+0x44.
2. Signed player+0x27 zostaje podwojony i dodany do signed common+0x3B.
   Odejmowany jest zapisany scaled modifier, potem mnożenie przez binary64(0.1).
3. Wynik zapisywany jest do float32 object+0x99. Oryginał porównuje
   nadal niezdjęty extended z zerem i ewentualnie zastępuje zapis zerem.
4. Jeśli **obie** maski mają jakikolwiek bit 0x880, mnożenie zapisanego
   float32 przez binary64(0.92) i kolejny zapis float32.
5. Jeśli pierwsza maska ma bit 0x20 oraz jakikolwiek z 0x0C,
   mnożenie przez binary64(0.95) i kolejny zapis float32.

Kolejność obu mnożeń i zapisów jest zachowana. Nie łączymy współczynników
w pojedynczą stałą. Brak meczu lub slot poza signed 0..10 daje maski zero.
API ma domenę rc_float_valid dla modyfikatora oraz jawne p=24/53/64.

`python3 tools/penalty_oracle/run_working_99_masks.py`:
**294 912 porównań bitowych, zero różnic** dla trzech precyzji.
Korpus zawiera osiem common, 16 wzorów modifier, wszystkie signed byte,
osobny przebieg wszystkich pierwszych masek u16 z odmienną drugą maską,
obie strony oraz brak meczu i sloty -1/11. Druga drużyna ma inne dane,
by wykryć wybór błędnej tabeli. Oracle wykonuje rzeczywiste czytniki obu masek.
Raport: `research/experiments/working-99-masks-result.json`.

## 2. Warunkowy finał nieliniowy

`working_99_attribute` dodaje `0x006ECEAA..0x006ECEF6`.
Gdy zapisane +0x99 >16 i wcześniejsze high (common>150) jest niezerowe,
oryginał wywołuje 0x0053B900 dla wskaźnika **object+0xF9**. Nie jest to
sprawdzenie bieżącego klubu ani stanu ludzkiego managera. Klasyfikator
porównuje signed ID tego rekordu z clubs-2*extra_clubs; dla limitów 100/5
próg wynosi 90. Wynik niezerowy pomija potęgowanie.

Dla wyniku zerowego wykonywany jest ten sam numeryczny fragment co w +0x8D:
F32(16 + (F32_value-16)^1.25), z zachowaniem oryginalnych operacji x87,
zapisu argumentu jako binary64, pośrednich zaokrągleń i końcowego F32.
Port korzysta ze sprawdzonego `working_8d_power` i jego aproksymacji Q96,
bez wywoływania hostowego pow. Kontrakt i ograniczenia Q96 opisano
w `working-8d-power.md`: nie twierdzimy zgodności wewnętrznych 80-bitowych
wyników lub dowolnej implementacji sprzętowej instrukcji transcendentalnych.
Wartości po bazie/maskach z obecnej domeny mieszczą się w limicie tego helpera.

`python3 tools/penalty_oracle/run_working_99.py`:
**2 359 296 porównań, zero różnic**. Dla każdego wejścia z poprzedniego
korpusu wykonano high=0/1 i cztery ID powiązanego rekordu: 89,90,-1,99.
Oracle wykonuje prawdziwy klasyfikator 0x0053B900 i pełne oryginalne helpery CRT.
Nie zastępuje wyniku klasyfikatora gotowym bool po stronie x86.
API Odin otrzymuje rozwiązany bool related_modern jako jawne wejście.

Dodatkowe sprawdzenie grup wyników potwierdza:

- Wszystkie high=0 oraz high=1 z ID 90/99 mają identyczny wynik pominięcia.
- ID 89 i -1 z high=1 mają identyczny wynik ścieżki nieliniowej.
- W 129 963 grupach wejście do finału przekracza 16.
- W 129 933 grupach przełączenie klasyfikatora rzeczywiście zmienia wynik,
  zatem korpus nie obejmuje wyłącznie nieaktywnych gałęzi.

Raport: `research/experiments/working-99-result.json`.

## 3. Ciągły początek przez całe +0x99

`src/legacy/match/refresh_through_99.odin` łączy pole ze wspólnym common,
wyliczonym local+0x14, flagą high, obiema maskami i tym samym rozwiązanym
stanem rekordu object+0xF9, który jest używany we wcześniejszym prefixie.

`python3 tools/penalty_oracle/run_refresh_through_99.py`:
**98 304 scenariusze / 1 376 256 porównań, zero różnic**.
Oryginał wykonuje nieprzerwanie **0x006EC010..0x006ECEF6** z własnym
prologiem i wszystkimi helperami. Przechwycenie wcześniejszych lokalnych
wyników oraz syntetyczny epilog są dopiero pod 0x006ECEF7.
Porównano 14 wyników na przypadek: wcześniejszy slot, helper źródła,
pięć floatów, common, +0x7D, high, +0x8D, Decisions, +0x95 i końcowe +0x99.

32 profile, cztery układy źródła, wszystkie packed bytes i trzy tryby x87.
Player+0x27 ma oddzielną permutację wszystkich signed byte. Powiązany
rekord ma ID 89/90 zależnie od wariantu, niezależnie od klubu bieżącej
selekcji. Wcześniejsze pola nadal są porównywane.
Raport: `research/experiments/refresh-through-99-result.json`.

## Granice i następny zakres

Korpusy są skończone, migawki stabilne, wskaźniki i indeksy prawidłowe.
Wyjątki CRT, ogólne aliasy/rodzice i żywy mecz nie są objęte.
Oracle modyfikuje tylko prywatny obraz pamięci; runnery sprawdzają EXE SHA-256
przed i po. Maski/klasyfikator mają rzeczywiste implementacje w oracle.

Następny odcinek to **Handling 0x006ECEF7..0x006ECF3E**, którego osobna
arytmetyka jest już sprawdzona, a potem +0xA9 i dalsze pola. Handling zapisuje
common jako binary64 w lokalnym +0x1C, nadpisując wcześniejszy kontekstowy
float; kolejny oracle musi uwzględnić tę zmianę czasu życia lokalnej wartości,
zamiast dalej przechwytywać jej starą zawartość na końcu funkcji.
