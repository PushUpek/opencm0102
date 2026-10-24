# N1–N50: przygotowanie wiadomości3013 w419AD0

Port: `src/sim/records/parent_event_followup.odin`.
[Wynik maszynowy](../experiments/parent-event-followup-result.json),
[audyt oryginalnych instrukcji](parent-event-followup-static.json).

## Zakres

Oracle wykonuje419AD0, konstruktor77BBE0 i wszystkie settery785790.
Granice przechwycenia to786780 (ogólne wywołanie) i7863F0 (wywołanie
ze wskaźnikiem odbiorcy). Ich ciała nie są wykonane. Rejestrujemy próby
wywołań, bez twierdzenia o dostarczeniu wiadomości do kolejki.

Obserwator przy ostatnim setterze419BEA wykonuje oryginalne785790 i kopiuje
222 bajty przygotowanej wiadomości. Dzięki temu porównywany jest również
payload, gdy helper nie próbuje żadnego downstream call. Wiadomość nie jest
zastępowana przez testową implementację. Wszystkie bufory wejściowe są
porównane po powrocie; sprawdzono ABI/ESP/nieulotne rejestry/CW/TOP/SEH.

## Guardy, payload i próby odbiorców

Kolejne null source/source+39/source+61/argument club kończą funkcję.
Pozostałe przypadki tworzą type3013 (0xBC5), first flag0 i dziewięć pól:
source ID, trzy identyfikatory nazw z+33, argument-club ID, source-club ID,
signed8 route, signed16 extra oraz source-club+53 ID (lub−1).
Data8 bajtów jest kopiowana z bieżącej globalnej daty; bajt213 dostaje
AE2C88. Pozostałe sloty konstruktora są zerowe.

Jeżeli signed16 auxiliary+D >7500, następuje jedna próba786780 przy419C05.
W przeciwnym razie niepusty club+53 daje próbę7863F0 przy419C26, a różnica
wskaźników club+53 i source+1A daje następną próbę przy419C42.
Porównanie dotyczy tożsamości wskaźników, nie tylko wartości ID.
Druga próba może mieć null target; oryginalne7863F0 obsłużyłoby to dopiero
we własnym ciele. Capture z null nie jest dowodem dostarczenia.

Gdy oba wskaźniki są null, payload istnieje, lecz nie ma próby wywołania.
Równe niezerowe wskaźniki dają jedno wywołanie; różne mogą dać dwa.

## Wyniki

- 50 domen ×256 fixture =12800 porównań,0 różnic.
- 9600 przygotowanych wiadomości i10374 prób:3840 ogólnych i6534 targeted,
  w tym1026 targeted z null argumentem.
- Dokładne222 bajty oraz site/kind/target/kolejność/liczba prób porównane.
  Low-byte route i low-word extra sprawdzono także z niezerowymi high bits.
- Dwa identyczne korpusy;500 mutacji odrzucono, obejmując każdy bajt
  wyniku oraz wybrane pola we wszystkich50 domenach.

## Pięćdziesiąt domen

Dziesięć wartości auxiliary+D ×pięć układów odbiorców. Każda domena ma256
fixture z guardami, różnymi ID/nazwami/datami/flagami i signed argumentami.

| Punkt | Auxiliary+D | Układ odbiorców |
| --- | --- | --- |
| N1 | -32768 | `both_null` |
| N2 | -32768 | `same_identity` |
| N3 | -32768 | `distinct_identities` |
| N4 | -32768 | `all_identity_pairs` |
| N5 | -32768 | `source_target_null` |
| N6 | -1 | `both_null` |
| N7 | -1 | `same_identity` |
| N8 | -1 | `distinct_identities` |
| N9 | -1 | `all_identity_pairs` |
| N10 | -1 | `source_target_null` |
| N11 | 0 | `both_null` |
| N12 | 0 | `same_identity` |
| N13 | 0 | `distinct_identities` |
| N14 | 0 | `all_identity_pairs` |
| N15 | 0 | `source_target_null` |
| N16 | 7499 | `both_null` |
| N17 | 7499 | `same_identity` |
| N18 | 7499 | `distinct_identities` |
| N19 | 7499 | `all_identity_pairs` |
| N20 | 7499 | `source_target_null` |
| N21 | 7500 | `both_null` |
| N22 | 7500 | `same_identity` |
| N23 | 7500 | `distinct_identities` |
| N24 | 7500 | `all_identity_pairs` |
| N25 | 7500 | `source_target_null` |
| N26 | 7501 | `both_null` |
| N27 | 7501 | `same_identity` |
| N28 | 7501 | `distinct_identities` |
| N29 | 7501 | `all_identity_pairs` |
| N30 | 7501 | `source_target_null` |
| N31 | 10000 | `both_null` |
| N32 | 10000 | `same_identity` |
| N33 | 10000 | `distinct_identities` |
| N34 | 10000 | `all_identity_pairs` |
| N35 | 10000 | `source_target_null` |
| N36 | 32767 | `both_null` |
| N37 | 32767 | `same_identity` |
| N38 | 32767 | `distinct_identities` |
| N39 | 32767 | `all_identity_pairs` |
| N40 | 32767 | `source_target_null` |
| N41 | -2 | `both_null` |
| N42 | -2 | `same_identity` |
| N43 | -2 | `distinct_identities` |
| N44 | -2 | `all_identity_pairs` |
| N45 | -2 | `source_target_null` |
| N46 | 7502 | `both_null` |
| N47 | 7502 | `same_identity` |
| N48 | 7502 | `distinct_identities` |
| N49 | 7502 | `all_identity_pairs` |
| N50 | 7502 | `source_target_null` |

## Odtworzenie

`python3 tools/penalty_oracle/run_parent_event_complete.py` uruchamia N i O.
CrossOver/cm-analysis, MinGW i Odin są wymagane. Raport zawiera hash źródeł,
oryginału i korpusu. Nie obejmuje skutków786780/7863F0, dowolnych błędnych
wskaźników ani live. [Kompozycja z rodzicem O1–O50](parent-event-complete.md).
