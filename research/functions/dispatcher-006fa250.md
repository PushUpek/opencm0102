# `006FA250` — efekt po granicy (T11)

Data: 2026-10-25 (port pełny), wcześniejszy szkic tego samego dnia.

## Kolejna kontynuacja — 2026-10-27

Osiągnięte odrzucenie selektora komendy `0x6C`, recovery i ryzyko oraz ich
rzeczywisty powrót są już wpięte do korzenia. Dalsze zapisy i koszt akcji
przechodzą do `006FCE73`, po 477 wejść RNG bez różnic, także na syntetycznych
PC24/64. Akceptacja całego `006FAD40` nadal nie jest dostarczanym wynikiem ani
ukończoną częścią pętli. [Zakres i dowody](../LOOP-SELECTOR-2026-10-27.md).

## Integracja korzenia — 2026-10-27

Wspólna pętla wykonuje teraz osiągniętą ścieżkę `007137B1 → 006FA250 → 006FAD40`
do `006FB4D2`: 466 uporządkowanych losowań, cała arena i lokalne wartości bez
różnic względem prywatnego oryginału tego samego wejścia live. PC24/64 są
syntetycznymi wariantami i także przechodzą. `boundary_effect` poniżej nadal
opisuje osobny port po dostarczonym wyniku akceptacji; nie wstrzykujemy tego
wyniku do pętli. Szczegóły: [ciągły replay](../LOOP-CYCLE-2026-10-27.md).
W osiągniętym wywołaniu argumenty 4/5 to współrzędne w dolnych bajtach słów
stosu; dekompilowany typ `float` nie jest ich rzeczywistym kontraktem ABI.

## Funkcja

- `006FA250`, 576 B, jeden caller (`007109F0`, dispatcher), `__thiscall`;
- argumenty: `this` (kontekst akcji), `param_1` (kod akcji, `'6'` = 0x36),
  `param_2` (akcja), `param_3` (flaga commit, przekazywana przez `&` do
  `006FAD40`), `param_4`, `param_5` (float);
- wywołuje `006FAD40` (21 308 B) — to jest granica, nie część portu.

## Mapa gałęzi (z disassembly, nie z dekompilatora)

```text
this+0x2b += 1
ok = 006FAD40(this, this+0x102, this+0x103, param_1, &param_3, param_2, ...)
if not ok: return

if param_1 != 0x36:
    player = 006CFD70(match, this+0x27, this+0x103, param_5, NULL)
    if player:
        lane = player+0x27 == 0 ? 11 : 0
        d    = cm_distance(player, 4, lane)          # 006F09B0
        d2   = cm_distance(player, 4, lane)          # drugie wywołanie
        roll = rng(int(2*d*d2))                      # FMUL + FADD ST0,ST0 + __ftol
        if roll != 0:
            commentary 0x1F78 (006D6F70)
            match[0xF5CA + side*0x36] += 1
            player[0x13] += 1
            this[0x01] -= 1
            match[0x8EA7] = player[0x102]
            match[0x8EA8] = player[0x103]
            match[0x8EB2] = 7
            match[0x8EAE] = (side == 0)
            match[0xF582..0xF585] = 0
            return
        else:
            006BB9A0(match, 0xFFFF, player, 0, 0, 8, x, y, 0xFF, 0xFF)
            # brak return — wpada w blok niżej

if match[0x8EB2] == 0 and param_3 != 0:
    match[0xF57A] = param_2
    match[0x8EAB] = this+0x27
    if side != 0xFF:
        match[0x8D46 + side] += 1
        v = match[0x8D46 + (side == 0 ? 1 : 0)]
        if v > 0: match[0x8D46 + (side == 0 ? 1 : 0)] = v - 10
    if param_2 and param_2[0x2b] == 0:
        product = (i8)param_2[0x105] * (i8)param_2[0x107]
        roll = rng(0x50)
        if product > roll: 007103E0(param_2)
```

Uwagi do wcześniejszego szkicu:

- **roll to `rng(int(2*d*d))`, nie `rng(int(d))`** — disassembly ma dwa
  `cm_distance`, `FMUL` i `FADD ST0,ST0` przed `__ftol`; dekompilator tego
  nie pokazywał. Stary `boundary_reaction.odin` używał `int(d)`.
- `rng(0)` zwraca 0 **bez losowania** (`FUN_0090cfc0`: pierwsza instrukcja
  `if (param_1 == 0) return 0`), więc zerowy dystans nie zużywa RNG.
- gałąź `006BB9A0` **nie kończy** funkcji — po niej działa blok selekcji;
  `boundary_event.odin` modelował te gałęzie jako rozłączne.
- licznik `0x8D46`: zapis na `+side`, odczyt i ewentualne `-10` na
  `+(side == 0 ? 1 : 0)` (przeciwna strona), nie na tym samym bajcie.

## Port

- [boundary_effect.odin](../src/sim/match/boundary_effect.odin):
  pełna kontrola przepływu i wszystkie zapisy pól;
- `006BB9A0` jest sportowany jako `commentary_slot_write` (105 B, zapis tylko
  gdy `match+0x4761 == 0`);
- wskaźniki modelowane jako id: `match+0xF57A` = `action_id`,
  `match+0x4761` = `player_id` — jawne, nie udawane;
- [check_boundary_effect](../tools/check_boundary_effect/main.odin):
  **16/16**, `make boundary-effect`.

## Jawne granice (dostarczane przez wołającego)

| Adres | Rozmiar | Co jest dostarczane | Czego nie ma |
|---|---|---|---|
| `006FAD40` | 21 308 B | `boundary_ok`, `commit` po zapisie przez `&param_3` | cała egzekucja akcji |
| `006CFD70` → `006EA760` | 34 B → 1 017 B | **port**: [player_lookup](player-lookup-006ea760.md), 20/20 | brak — granica usunięta |
| `006D6F70` | — | żądanie komentarza `0x1F78` | kolejka/tekst |
| `007103E0` | 1 547 B | `selection` | wykonanie selekcji |

## Gdzie funkcja siedzi w przepływie

- `007109F0` (dispatcher) woła ją z gałęzi stanów: `'4'` (`00710B7C`),
  `'6'` (`00710C4F`), `'Z'`/0x5A (`00710D0C`), `'7'` (`00710E0A`) i dalej;
- tylko gałąź `'6'` pomija reakcję na zawodnika; pozostałe wchodzą w blok
  `param_1 != 0x36`;
- efekt zależy od `006FAD40`, więc ślad zatrzyma się na tej granicy, dopóki
  nie ma jej portu (albo jawnego wejścia w `run_match_slice`).

## Czego ten port nie robi

- nie jest jeszcze wołany przez dispatcher — `run_match_slice` kończy się na
  `006CFE10` wewnątrz `006FAD40`, przed efektem;
- `006EA760` jest sportowane osobno jako [player_lookup](player-lookup-006ea760.md);
  `player_found` można teraz liczyć tym portem zamiast wstrzykiwać;
- nie portuje `006FAD40` (jawne 21 KB i 59 callees — nie w tej bramce).

## Następny krok

1. `006BD930` (okresy) — domknięcie C6;
2. wpięcie `player_lookup` w `boundary_effect` (zamiast injected
   `player_found`) przy pierwszym śladzie, który przejdzie `006FAD40`.
