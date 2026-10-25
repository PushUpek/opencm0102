# `006EA760` — zawodnik przy celi (T11)

Data: 2026-10-25.

## Funkcja i kontekst

- `006EA760`, 1 017 B, jeden caller: `006CFD70`;
- `006CFD70` (34 B) to thunk: `006FA250` woła je z `this = match`, a ono przekazuje
  `match + 0xF5B2` jako `this` do `006EA760`;
- dlatego `*(match+0xF5B2)` jest wskaźnikiem na sam mecz (potwierdzone na
  `build/live-kickoff.bin`: `0x05B0F440`), `match+0xF5B6` to wskaźnik do
  zewnętrznego rekordu, a `match+0xF5BA` to 16-bitowy akumulator;
- argumenty: `param_1` = strona, `param_2` = cela, `param_3` = pas/lane,
  `param_4` = wykluczany zawodnik (w jedynym realnym wywołaniu `NULL`).

## Mapa gałęzi

```text
006BAB90(match)                       # brama komentarza; 1 = zablokuj
if blocked: return NULL

if side == 0:                         # obie granice signed
    if lane <= cell: return NULL
    if lane <  match+0x8EAF: return NULL
if side == 1:
    if lane >= cell: return NULL
    if lane >  match+0x8EB0: return NULL
# inne strony: bez strażników, ale count = 0 -> NULL

if exclude != NULL:                   # 006CB700 tylko na ścieżce exclude
    count = 006CB700(match, cell, side, 0)  # aktywni zawodnicy przed celą
    if count == 0: return NULL

if *(match+0xF5B6) != 0:
    if rng(*(i8*)(other+0x29) + 0x19) == 0:
        match+0xF5BA -= 75; return NULL

for index in 0..<20:                  # baza 0x4796, krok 0x1BE
    if i8(player+0x19) < 0: continue  # nieaktywny
    if exclude != NULL and player == exclude: continue
    if exclude != NULL:
        if not 006F5B20(exclude, side == 0): continue     # box 10..11 / 0..1
        if cm_distance(player, 4, lane) > rng(4) + 1: continue
    if side == 0:                      # boundary = i8(match+0x8EAF)
        y == boundary-2 and rng(6*v+500) == 0      -> return, acc -= 25
        y == boundary-1 and rng(v^3+25) == 0       -> return, acc -= 15
        y == boundary   and rng(3) != 0 and v < rng(0x12) -> return, acc += 15
        y >  boundary   and v < rng(100)           -> return, acc bez zmian
    if side == 1:                      # boundary = i8(match+0x8EB0)
        y == boundary+2 and rng(6*v+500) == 0      -> return, acc -= 15
        y == boundary+1 and rng(v^3+25) == 0       -> return, acc -= 15
        y == boundary   and rng(3) != 0 and v < rng(0x12) -> return, acc += 15
        y <  boundary   and v < rng(100)           -> return, acc bez zmian
return NULL
```

`v` = `i8(player+0x107)`. Wyrażenie `v^3 + 25` pochodzi z `FILD v`,
`FLD 3.0`, `00945FF0` (x87 pow), `FADD [0x00968890] = 25.0`, `__ftol`.
Kolejność operandów pow potwierdza strona `006C76A1` (`3-count` daje
`100*base^3`, nie `100*3^base`); dla `v` będącego bajtem `v*v*v` jest
dokładne w binary64.

## Brama komentarza (`006BAB90`, 165 B)

Blokuje, gdy w slocie `match+0x4761` czeka zawodnik strony 0; gdy strona 1,
sprawdza posiadacza (`match+0xF582`): strona 1 blokuje, brak posiadacza
przepuszcza, strona 0 porównuje `match+0x8EA8` z `match+0x475C`. Przy
niezgodności Y slot jest czyszczony (`0x4761`, `0x475F`, `0x4765`, `0x4769`,
`0x475A..0x475E`) i lookup przechodzi.

## Port

- [player_lookup.odin](../src/sim/match/player_lookup.odin):
  `player_lookup`, `commentary_gate`, `count_ahead`;
- własny slot `match+0x4761` modelowany jako offset w arenie;
  `match+0xF582` (posiadanie) to **wskaźnik gry** (`FIXTURE_BASE`) —
  poprawione 2026-10-26 w `commentary_gate`;
- [check_player_lookup](../tools/check_player_lookup/main.odin): **20/20**,
  `make player-lookup`.

## Jawne granice

| Co | Jak dostarczone | Czego nie ma |
|---|---|---|
| RNG `0090CFC0` | `rng` wstrzykiwany | kolejność/stan RNG; port nie losuje sam |
| rekord `match+0xF5B6` | `other_present`, `other_byte` | wskaźnik do obiektu spoza areny |
| ścieżka `match+0x4796 == 0` | nie odtwarzana | błąd fatalny (nieosiągalny w arenie) |

## Pułapki

- dystans w gałęzi `exclude` liczy się od **kandydata** do `(4, lane)`,
  nie od wykluczanego zawodnika — predykat box dotyczy wykluczanego;
- warunki granic są **signed**, także porównania `cell`/`lane`;
- strona 1 ma inne znaki i inne kary akumulatora (`-15` przy obu progach)
  niż strona 0 (`-25` przy `boundary-2`, `-15` przy `boundary-1`);
- `rng(0)` nie zużywa losowania.

## Następny krok

`006FA250` może teraz dostać `player_found` z tego portu zamiast injected
flagi; kolejny klocek to `006BD930` (okresy, C6).
