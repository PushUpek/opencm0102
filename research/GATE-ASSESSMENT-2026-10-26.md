# Ocena bram po sesji 2026-10-25/26 (G2/G3)

Data: 2026-10-26. Zakres: sesja od commita `899d2df` do `9355605`.

## W skrócie

- **14 commitów**, **12 nowych checkerów** (wszystkie zielone), `make audit`
  **21/21** po każdym commicie.
- **G2 nadal otwarta.** Domknięte duże klocki okresów, wyboru zawodnika,
  efektu po granicy i prologu defaultu; brakuje ciała `00710ABD` i kilku
  dużych funkcji dispatcherа.
- **G3 rozpoczęta.** `006CD770` i `006CD490` sportowane z granicami;
  ciągłość posiadania/stanów sprawdzona na poziomie jednostki, ale nie
  w pętli 5 minut.

## Co dokładnie przybyło

| klocek | rozmiar | checker | wynik |
|---|---|---|---|
| `006FA250` efekt po granicy + `006BB9A0` | 576 B + 105 B | `check_boundary_effect` | 16/16 |
| `006EA760` wybór zawodnika + `006BAB90`/`006CB700` | 1 017 B | `check_player_lookup` | 20/20 |
| `006BD930` decyzje okresów (990/1155/1320) | 2 025 B | `check_period` | 25/25 |
| `006CE460` reset okresu | 1 373 B | `check_period_reset` | 8/8 |
| `006CE9C0` procenty statystyk | 455 B | `check_team_stats` | 7/7 |
| `00715F50` + `006C38C0` rola/kierunek | 379 B + 42 B | `check_role` | 10/10 |
| `006C2BE0` komórka taktyki + filtry | 1 016 B | `check_tactic_resolve` | 11/11 |
| `006CB910/930/4180/713D90` predykaty | 345 B | `check_default_predicates` | 8/8 |
| `006BBA80` selektor zdarzenia | 211 B | `check_last_event` | 9/9 |
| prolog `00710ABD..00711046` | — | `check_default_prologue` | 5/5 |
| `006CD770` wynik akcji | 685 B | `check_action_result` | 8/8 |
| `006CD490` następstwo akcji | 346 B | `check_action_follow` | 9/9 |
| łańcuch + `006C38F0` | 42 B | `check_action_chain` | 5/5 |
| poprawka indeksu `tactic_cell` + `005B5270` | 22 B | `check_tactic_cell` | 4/4 |

## G2 — dlaczego nadal otwarta

Kryterium bramy: pętla, okresy i dispatcher **bez stubów sterowania**,
55 jednostek, 0 „controlled suffix”.

- okresy: **kontrola sportowana** (`006BD930`), efekty okresu częściowo
  (`006CE460`/`006CE9C0`), `006F5810` świadomie odłożone (zależy od
  globalów dat/kontraktów, etap 6);
- dispatcher: sportowany tylko prolog defaultu do `00711046`; **ciało
  `00710ABD..00713CC5` (3 359 instrukcji, 50 miejsc RNG) nie jest
  sportowane**, `007103E0` (1 547 B) tylko częściowo, `00700BD0` (5 135 B)
  i `00702050` (34 115 B) to granice;
- pętla `006B98C0`: 9/50 callees (18%), `006FAD40` (21 308 B) pozostaje
  terminalną granicą egzekucji akcji;
- **55 jednostek nie zostało uruchomione** — ślad zatrzymuje się na
  `006CFE10`/`006FAD40`.

## G3 — co jest, a czego nie ma

Kryterium: jedna klasa akcji end-to-end, ≥20 akcji, posiadanie, następna
akcja, pierwsza rozbieżność wyjaśniona.

Jest:

- `006CD770`: położenie piłki, kąt, licznik `0x8D46`, pętla 40 zawodników,
  gałąź bramkarza jako `keeper_branch`;
- `006CD490`: przejścia stanów 2/3/4 i żądania komentarza `0x1F75/76/77`;
- łańcuch `006CD770`→`006CD490` z release posiadania — `check_action_chain`.

Brakuje:

- wykonania 20 akcji w pętli (wymaga ciała dispatcherа i `006CD490` w śladzie);
- `0070A910`/`0070C040` (progi bramkarza, 5–6 KB każdy);
- kolejki następnej akcji i 5 ciągłych minut (C9).

## Następna kolejność (najkrótsza droga)

1. **`00710ABD` ciało** — port etapami z granicą na kolejnym nieportowanym
   adresie; to odblokowuje 55 jednostek i G3.
2. `007103E0` (selekcja), `00700BD0` (strzał), `00702050` (commit).
3. `0070A910`/`0070C040` (bramkarz) albo jawne granice w śladzie.
4. `006F5810` po udostępnieniu dat/kontraktów.
5. 55 jednostek + 20 akcji + G3.

## Czego ta sesja nie zmienia

G0 ✅ i G1 ✅ (T8 deferred) bez zmian; M1–M10 bez podnoszenia procentów
(zasada: procent tylko przy przejściu bramy).


---

## Aktualizacja po rundzie 24/24 (2026-10-26)

- **30 commitów** od `899d2df`, **24 nowe checkery** (wszystkie zielone);
  `make audit` 21/21.
- Doszły: `006D4A20` (poziom trudności), `006F55C0` (energia), `007164B0`
  (losowanie progu), `006F46B0` (siatka zajętości), `006D0F80` (najlepszy
  zawodnik), `007160F0` (zawodnik po rekordzie rejestru),
  `006CFDA0`/`006C2A40` (pomocniki wejścia `00714D40`).
- **Pętla `006B98C0`: 20/50 ported (40%)**, 2 partial, 7 granic błędów —
  [inwentarz](functions/match-loop-inventory.md),
  [raport pokrycia](experiments/loop-coverage-2026-10-26.json).
  Wcześniejsze „19/51” liczyło funkcje spoza listy callees; poprawione.
- **T8/T9 oznaczenia poprawione** w [TODO-EXECUTION](TODO-EXECUTION.md):
  T8 ma odhaczone artefakty live (11 jednostek = 1 minuta, compare, crash),
  otwarte zostaje porównanie port↔live; T9 ma inwentarz i raport pokrycia,
  a port sterowania jest jawnie częściowy (brak `006F6C00`/`006C9CD0`).
- **Nadal brak**: 55 jednostek, 20 akcji, ciało `00710ABD..00713CC5`,
  `00700BD0`, `00702050`, `006F09F0`, bramkarz `0070A910`/`0070C040`.
  G2 i G3 pozostają otwarte — bez podnoszenia procentów bram.


---

## Aktualizacja po rundach 25–39 (2026-10-26)

- **Pętla `006B98C0`: 23/50 ported (46%)** — doszły `006CF750`
  (akumulator okresu/stref), `006C30E0` (najbliższy zawodnik), `006F0630`
  (przekazanie posiadania), `006D0F80`, `007160F0`, `007164B0`.
- **`00714D40`**: prefiks wejścia (bramy `-1`, bit 4, offside `006C2A40` +
  `006F46B0`, granica `006F09F0`).
- **`00713FC0` pokryte end-to-end** poza granicami: prefiks, komórka docelowa
  (`006C2BE0` + `role_adjust` + role `0x80`/`0x800`), effort + brama
  `0x9766`, korekty `y` (C7/E2 + `count_ahead` + `lane_delta`), payload
  `+0x1AA`, ogon decyzyjny (stany `0x68`/`0x69`/`0x6A`/`0x6B`/`0x76`) oraz
  kompozycja `position_chain` (**5/5**).
- **Infrastruktura**: `arena_state` / `arena_cells` (Role_State + komórki
  z areny) i `neighbor_from_arena` (ścieżka flags-0 `006BCE80`).
- Pomocniki: `006C4130`, `006CD5F0`, `006F5B80`, `006CFDA0`, `006C2A40`,
  `006F46B0` (siatka zajętości), `007164B0`, `006F55C0`.
- Wszystkie checkery zielone; `make audit` 21/21.

**Nadal brak**: 55 jednostek, 20 akcji, ciało `00710ABD..00713CC5`,
`007109F0`, `00700BD0`, `00702050`, `006F09F0`, bramkarz
`0070A910`/`0070C040`, ścieżka `006BCE80` z `param_4 = 4/0xC`.
G2 i G3 pozostają otwarte.


---

## Aktualizacja po rundach 41–59 (2026-10-26)

- **Pętla `006B98C0`: 25/50 ported (50%)**, 3 partial, 7 granic błędów —
  doszły `006F4AA0` (prefiks), `006C3AA0`, `006D4330` (rola), `006BBF60`/
  `005B5910` (sloty ról), `005B73A0` (maska ról), `00716450`, `00716630`
  (drabinka/efekty/komentarz/kolejka).
- **55 jednostek** (ponownie zweryfikowane): zegar 0→55, każda jednostka
  przechodzi łańcuch decyzyjny i staje na **`006CFE10`** (wykonanie akcji) —
  [raport](experiments/units55-attempt-2026-10-26.json). G2 nadal otwarta.
- **G3**: `resolve_cell_attempt` + `emit_action` + `queue_action_entry` +
  `set_carrier` dają ścieżkę „kandydat → próba → komentarz → kolejka” poza
  granicami `006BB950`/`006CFC60`/`006D6F70`.
- **Poprawki błędów**: `final_commentary` rozdziela kod komentarza od stanu;
  konwencja `006F5810`/`007160F0` wskaźników gry pozostaje.

**Nadal brak**: dispatcher `007109F0` (13 162 B), ciało
`00710ABD..00713CC5`, `00700BD0`, `00702050`, `006F09F0`, bramkarz
`0070A910`/`0070C040`, 20 akcji w pętli. G2 i G3 pozostają otwarte.
