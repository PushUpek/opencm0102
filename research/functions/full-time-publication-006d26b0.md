# Publikacja ocen 006D26B0 (T16 / M8)

Aktualizacja2026-11-18: [zweryfikowany model komponentu i zakres](../LOOP-G2-PLAYER-PUBLICATION-2026-11-18.md).
Poniżej zachowano historyczne notatki robocze. Przycięcie[-20,20] dotyczy
granicy RNG zmiany zawodnika; publikowane oceny47/49/4B mają zakres1..10000.
Stary model full_time_rating i WIP oracle nie były zatwierdzonym portem.

Data: 2026-11-08. Źródło: dekompilacja Ghidry (`build/g4-decomp/g4-006d26b0.c`,
253 linie) i disassembly `objdump` (1 125 linii, `0x6D26B0..0x6D35F2`).

## Wejście i wyjście

Wywołania: `0x6D2112` (pętla po składzie po `006D0F80`) i `0x4CAFC8`.
Sygnatura (cdecl, 8 argumentów): `FUN_006d26b0(int team_a, int team_b,
int fixture, int staff, int *player, float score, undefined4 ctx, char flag)`.

Zapisuje trzy shorty ocen:

- `param_1 == 0`: `*(short*)(team_b[0x61] + 9/0xB/0xD)`;
- inaczej: `param_1[0x49]`, `[0x47]`, `[0x4B]`.

Ocena jest ograniczana do `[-20, 20]`.

## Losowania (4 miejsca)

| Adres | Granica | Uwaga |
|---|---|---|
| `0x6D30B0` | 3 | gałąź oceny dodatniej |
| `0x6D3100` | 3 | gałąź oceny ujemnej (korekta) |
| `0x6D3136` | `player[0x58]` (signed char) | gdy ocena < 0 |
| `0x6D317A` | ocena po przycięciu `[-20,20]` | zapis przez `FUN_00544710`/`FUN_007172d0` |

W odcinku `k` cała publikacja zużywa **99 losowań**, pierwsze na
`0x6D30B0` — zgodnie z tymi czterema miejscami razy skład.

## Czego brakuje do portu

- **26 miejsc `__ftol`** (adresy `0x6D2A89 … 0x6D3554`): dekompilator zgubił
  argumenty x87. Każde trzeba odczytać z disassembly (sekwencje
  `fild/fmul/fdiv/fadd` przed `call 0x945640`) i zapisać jako
  `n.sb_*` + `sb_ftol`.
- Zależności: `FUN_0076D940`, `FUN_0053B900`, `FUN_007172D0`,
  `FUN_00544710`, `FUN_004CF5F0`, `FUN_00945FF0` — ustalić, które zużywają
  RNG i które są czystymi zapisami.
- Oracle: po sportowaniu porównać z odcinkiem `k` (99 losowań i końcowy
  stan), tak jak przy `006EAB60`.

## Kolejność

1. Odczytać 26 operandów `__ftol` z disassembly.
2. Sportować funkcję i dwie ścieżki zapisu.
3. Oracle na odcinku `k`: 99 losowań + końcowe oceny.

## Operandy `__ftol` (26 miejsc)

Odczytane z disassembly: wyrażenie w ST0 jest budowane z `fildl/flds`
locales i stałych, często z przycięciem przez `fcom*` + wybór stałej.
Stałe (odczytane z obrazu):

| Miejsce | Wyrażenie / stałe |
|---|---|
| `6D2A89` | `fildl[54] * (flds[10] - 6.5)`, clamp do 8000 |
| `6D2B10`, `6D2D12` | `fildl[54] * (flds[10] - 7.0)`, clamp do 7000 |
| `6D2B57`, `6D2D59` | `7000 * 2/3`, clamp do 5500 |
| `6D2D7D` | `5500 * 2/3`, clamp do 5500 |
| `6D2DFF` | `(flds[10] - 8.0) * 5/9` |
| `6D2E18` | `(flds[10] - 8.0) * 5/9 * 1/3` |
| `6D2E27` | `(flds[10] - 8.0) * 5/9 * 1/3 * 1/3` |
| `6D2ED7` | `(X * 0.5 + 5.0) * 50` |
| `6D2EEF` | `(X + 5.0) * 50` |
| `6D2F04` | (bez stałych — wyrażenie z rejestrów) |
| `6D2F7A`, `6D2FE5` | clamp do 6.8 |
| `6D309B` | `(X * 300 + 1.0) * 0.5` |
| `6D3114` | (bez stałych) |
| `6D3151` | `* 0.25` |
| `6D32B1` | `* 300.0f` |
| `6D3343` | `* 375.0f` |
| `6D33ED` | (bez stałych) |
| `6D34AA` | `* 0.5 * 1.2` |
| `6D34CA`, `6D34E4` | `* 1.2 * 1.1` |
| `6D3504` | `* 1.1 * 0.8` |
| `6D351E` | `* 0.8` |
| `6D3554` | `* 0.1 * 0.9` |

Stałe w obrazie: `0x968DC8=8000.0`, `0x96D470=7000.0`, `0x96D468=5500.0`,
`0x96AF90=6.5f`, `0x968988=7.0f`, `0x968F10=8.0f`, `0x96A670=2/3`,
`0x96AFD8=5/9`, `0x968A80=1/3`, `0x968968=0.5`, `0x96A6B0=300.0`,
`0x967890=1.0`, `0x9688A0=5.0`, `0x968FF8=50.0`, `0x9689E0=0.25`,
`0x96D20C=300.0f`, `0x96D208=375.0f`, `0x968998=6.8`, `0x968978=1.2`,
`0x9689C0=1.1`, `0x9689B0=0.8`, `0x967880=0.1`, `0x9689D8=0.9`.

To pełna lista operandów potrzebna do portu; pozostałe do ustalenia:
kolejność `fildl/flds` lokalnych (0x54, 0x10) oraz znaczenie trzech
zapisów ocen. Następny krok: port z tymi stałymi + oracle na odcinku `k`.

## Układ stosu (do ustalenia przed portem)

Prolog: `subl $0x34,%esp`, potem `push ebx/ebp/esi/edi`. Po dwóch pushach
`0x50(%esp)` to `param_5` (wskaźnik zawodnika), a `0x54(%esp)` to
`param_7`, kopiowany do lokalnego `[esp+8]`. Po kolejnych pushach offsety
przesuwają się o 8, więc `fildl 0x54(%esp)` w miejscach `__ftol` **nie
jest** tym samym slotem co `param_7` — trzeba prześledzić `esp` przez całą
funkcję i przypisać `[0x54]`/`[0x10]` do konkretnych zmiennych C
(`local_34`, `local_30/2c/28`, `local_c`).

To ostatni brakujący element przed portem; reszta (26 operandów i stałe)
jest już odczytana.

| C (linia) | asm | cel | wyrażenie |
|---|---|---|---|
| 94 | `6D2A89` | `local_2c` | fildl[54] * (flds[10] - 6.5), clamp 8000 |
| 97 | `6D2B10` | `local_30` | fildl[54] * (flds[10] - 7.0), clamp 7000 |
| 99 | `6D2B57` | `local_28` | 7000 * 2/3, clamp 5500 |
| 113 | `6D2D12` | `local_2c` | fildl[54] * (flds[10] - 7.0), clamp 7000 |
| 114 | `6D2D59` | `local_30` | 7000 * 2/3, clamp 5500 |
| 131 | `6D2D7D` | `local_2c` | 5500 * 2/3, clamp 5500 |
| 132 | `6D2DFF` | `local_30` | (flds[10] - 8.0) * 5/9 |
| 137 | `6D2E18` | `local_28` | (flds[10] - 8.0) * 5/9 * 1/3 |
| 140 | `6D2E27` | `local_2c` | (flds[10] - 8.0) * 5/9 * 1/3 * 1/3 |
| 146 | `6D2ED7` | `—` | (X * 0.5 + 5.0) * 50 |
| 148 | `6D2EEF` | `sVar4` | (X + 5.0) * 50 |
| 149 | `6D2F04` | `—` | bez stałych |
| 151 | `6D2F7A` | `sVar5` | clamp 6.8 |
| 153 | `6D2FE5` | `sVar5` | clamp 6.8 |
| 160 | `6D309B` | `sVar4` | (X * 300 + 1.0) * 0.5 |
| 164 | `6D3114` | `sVar4` | bez stałych |
| 175 | `6D3151` | `sVar4` | * 0.25 |
| 194 | `6D32B1` | `sVar6` | * 300.0f |
| 195 | `6D3343` | `sVar4` | * 375.0f |
| 196 | `6D33ED` | `sVar5` | bez stałych |
| 203 | `6D34AA` | `sVar7` | * 0.5 * 1.2 |
| 206 | `6D34CA` | `sVar7` | * 1.2 * 1.1 |
| 209 | `6D34E4` | `sVar7` | * 1.2 * 1.1 |
| 212 | `6D3504` | `sVar7` | * 1.1 * 0.8 |
| 215 | `6D351E` | `sVar7` | * 0.8 |
| 221 | `6D3554` | `sVar6` | * 0.1 * 0.9 |

## Oracle WIP: czego brakuje w środowisku

Szkielet oracle'a (`tools/penalty_oracle/full_time_publication.c`) mapuje
obraz pod `0x20000000`, przepisuje 90 operandów i wywołuje funkcję na
syntetycznych rekordach. Kolejne błędy odsłoniły wymagane zależności:

1. `player+0x14` → wskaźnik na rekord osoby (`+0x69`) — poprawione.
2. `0x53B900` czyta globalne limity `0xAE2350`/`0xAE235C` — dopisane do
   listy operandów.
3. `0xB74350` → wskaźnik na rekord pogody (`fldl +0x18/+0x20/+0x28`) —
   podstawiony syntetyczny rekord.
4. `0x7172D0` (ścieżka nie-NULL) dereferencjonuje globalny stan meczu
   (`+0x477A`) — nadal brak.

**Stan po rundzie G4-27:** oracle działa na **34 560/34 560**
przypadków, **0 faultów**, 38 różnych trójek ocen. Ostatnia luka to
`this` wywołania `0x7172D0`: rejestr `ECX` wskazywał na rekord flag
(`mem+0`), nie na drużynę — po ustawieniu `flags+0x19E` wszystkie
przypadki przechodzą. Ścieżka `param_1 == NULL` (`FUN_00544710`) nadal
faultuje na globalnej tablicy `0xAE1050` (15 520 przypadków).

Dodane poprawki: rekord osoby pod `player+0x14`, globalne limity
`0xAE2350/0xAE235C`, rekord pogody `0xB74350`, wskaźnik meczu
`team+0x19E` z `+0x477A = -1`, oraz **11 operandów helpera RNG**
(`0x90CFC0`, `0x946A04`) — bez nich każde losowanie faultowało.

Następny krok: dostarczyć tablicę `0xAE1050` dla `FUN_00544710` (ścieżka
zapisu do rekordu zawodnika) albo zacząć port od ścieżki nie-NULL,
która ma już pełny oracle.

### Próba domknięcia ostatnich 1 280 (runda G4-26)

Podstawienie wskaźnika meczu także pod `player+0x19E` i `person+0x19E`
**nie zmieniło** liczby faultów (nadal 1 280, ten sam adres `0x7172E5`,
odczyt `+0x477A` z zerowej bazy). Czyli `this` w tym wywołaniu to inny
rekord niż drużyna/gracz/osoba — trzeba prześledzić, skąd `ecx`
pochodzi w tej konkretnej kombinacji flag.

Zmiana cofnięta; oracle pozostaje na 33 280/34 560 przypadków.
Następny krok: instrumentacja wywołania `0x7172D0` w oracle (zapis `ecx`
i `[ecx+0x19E]` przed wywołaniem) zamiast zgadywania rekordu.

## Korekta korpusu (runda G4-29)

Oracle zapisywał trzy shorty **z rekordu ocen** — ale przy
`param_1 != NULL` funkcja pisze je do `param_1+0x47/0x49/0x4b`, więc dla
połowy macierzy wynik był niezmieniony i bezużyteczny do porównań.
Po poprawce korpus ma **70 różnych trójek** (było 38 „pozornych") i nadal
0 faultów; to jest teraz właściwy wzorzec dla portu.


### Arytmetyka oceny: wzór z `0x6D3005` (runda G4-33)

Ścieżka `param_8 == 0` miesza każdą z trzech ocen z wartością
poprzednią, z dzielnikiem `n`:

```
wynik = ((n-1)*poprzednia + skladnik) / n     // dzielenie całkowite, idivl
```

Trzy niezależne trójki argumentów (z asm):

| Składnik | Poprzednia | Dzielnik | Slot wyniku |
|---|---|---|---|
| `bx` (delta + score[0xb]) | `[esp+0x54]` | `[esp+0x38]` | `[esp+0x64]` |
| `bp` (delta + score[9]) | `[esp+0x24]` | `[esp+0x2c]` | `[esp+0x10]` |
| `si` (delta + score[0xd]) | `[esp+0x28]` | `[esp+0x20]` | `[esp+0x28]` |

Czyli w C: `((local_c-1)*iVar8 + sVar4) / local_c` to dokładnie ten
wzór, a nie „- iVar8" — dekompilator zgubił przypisanie. Następny krok:
ustalić, czym są sloty `0x38`/`0x2c`/`0x20` (dzielniki) i
`0x54`/`0x24`/`0x28` (poprzednie wartości) — kandydatem jest
`local_c` oraz oceny sprzed delty.

### Poprzednie wartości ustalone; dzielniki częściowo (runda G4-34)

Wartości „poprzednie" w mieszaniu to **oceny sprzed delty**:

| Składnik | Poprzednia | Skąd |
|---|---|---|
| `bx` (delta+ocena[0xb]) | ocena[0xb] | `movl %edx,0x54` po `movswl 0xb(%esi)` |
| `bp` (delta+ocena[9]) | ocena[9] | `movl %ecx,0x24` po `movswl 9(%esi)` |
| `si` (delta+ocena[0xd]) | ocena[0xd] | `movl %eax,0x28` po `movswl 0xd(%esi)` |

Dzielniki: `0x2c` i `0x20` są ustawiane w blokach pozycji (`0x2c` = max(4, …),
`0x20` = …), ale **`0x38` jest czytany pod `0x6D3007`, zanim w tej ścieżce
zostanie zapisany** — w ścieżce `param_8 == 0` nie ma wcześniejszego
zapisu. To otwarta kwestia: albo slot jest ustawiany przez gałąź, której
nie odczytaliśmy, albo `__ftol` w C odpowiada innemu miejscu. Dopóki to
nie jest wyjaśnione, port nie odtworzy trójki ocen.


### Dzielnik `0x38`: czytany bez zapisu w ramce (runda G4-36)

Pełny przegląd zapisów do `[esp+0x30..0x3f]` w `0x6D26B0` pokazuje, że
**`0x38` nie jest zapisywany przed odczytem**:

- `movw %di,0x34` i `movw %cx,0x34` (0x34–0x35),
- `movl %eax,0x3c` (0x3c–0x3f),
- `movl %edx,0x30` (0x30–0x33),
- `fstpl 0x38` dopiero pod `0x6D30D7` — **po** odczycie pod `0x6D3007`.

Do bloku mieszania prowadzą dwa wejścia: `0x6D3005` (ścieżka
`param_8 == 0`) i `0x6D3007` (ścieżka pogodowa, `jle` z `0x6D2FFF`);
oba czytają `0x38` bez wcześniejszego zapisu w tej ramce.

**Wniosek:** dzielnik pochodzi z pamięci stosu pozostawionej przez
wywołującego (`0x6D2112` w pętli po składzie) — jest deterministyczny
w grze, ale **nie odtwarzalny przez oracle**, który wywołuje funkcję z
własnym stosem. Dlatego korpus oracle'a może nie odpowiadać grze
w gałęzi mieszania; do wiarygodnego portu potrzebny jest albo odczyt
rzeczywistego dzielnika z żywego wywołania, albo przeniesienie kontekstu
wywołującego do harnessu.
