# Piłka poza boiskiem — decyzja 006CD490 (T12/T14)

Data: 2026-10-25. Źródło: dekompilacja `006CD490`.

## Decyzja

Dla `state == 0`:

| x | y | wynik |
|---|---|---|
| 0..8 | 0..11 | `handled=false` (gra trwa) |
| 0..8 | < 0 | `param1==1`: state 4, side 0, komentarz `0x1F77`; inaczej state 3, side 1, `0x1F75` |
| 0..8 | >= 12 | `param1==1`: state 3, side 0, `0x1F75`; inaczej state 4, side 1, `0x1F77` |
| poza 0..8 | dowolne | state 2, side `(param1==0)`, komentarz `0x1F76` |

Dla `state != 0` funkcja zwraca 1 bez zmian.

`clear_side` i `release_carrier` są flagami dla callera; sam `carrier_release`
(006F0970) to osobny, prosty port. `cm_commentary_queue` nie jest wołane.

Test: `tools/check_ball_out` — **8/8** (in-play, góra/dół dla obu `param1`,
lewo/prawo, już aktywne).

## Zastosowanie (kolejność 006CD490)

`apply_ball_out` najpierw czyści stronę i zwalnia nosiciela (`carrier_release`),
potem zapisuje wynikowy `state`/`side`. **Nawet przy `handled=false`**
(in-play) strona zostaje wyczyszczona, a nosiciel zwolniony — tak jak w
oryginale. Test: `tools/check_apply_ball_out` — **4/4**.

## Granice

- Brak oracle; decyzja jest czysta, skutki kolejki/komentarza poza portem.
- `carrier_release` i pętla zdarzeń `006CD770` nadal do podłączenia.
