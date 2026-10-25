# Clamp komórki piłki `006C2BE0` (T11)

Data: 2026-10-25. Źródło: dekompilacja `006C2BE0`.

## Reguła

`clamp_ball_cell(x,y)`:

- `x` przycięte do **0..8**;
- `y` przycięte do **0..11**.

To lokalne `local_6`/`local_5` z defaultu dispatcherа, przed odczytem
komórki taktyki. Test: `tools/check_ball_cell` — **4/4**.

## Granice

- Brak oracle; czysty clamp.
- Reszta `006C2BE0` (tactic grid, `00717410`, `006BB9A0`) poza portem.
