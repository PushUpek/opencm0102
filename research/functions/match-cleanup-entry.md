# Wejście `006FA250` — busy (T11, zależność)

Data: 2026-10-25. Źródło: dekompilacja `006FA250`.

## Zakres

Pierwszy efekt `006FA250`:

```
player+0x2B = player+0x2B + 1
```

To ten sam signed-byte wrap, co `007160D0`. Port: `cleanup_entry_busy`
w `src/sim/match/cleanup_entry.odin`; granica `006FAD40`.

Test: `tools/check_cleanup_entry` — **3/3** (0→1, 255→0, zły offset).

## Granice

- `006FAD40` (akceptacja akcji), komentarz, mutacje meczu, `006CE460`
  i kolejka nie są portowane.
- To zależność dispatcherа, nie jego pełny cleanup.
