# `006F55C0` — aktualizacja energii/kondycji

Data: 2026-10-26. Źródło: dekompilacja + disassembly (255 B).

```text
006F44A0(player)                      # auxiliary rolls oraz zapisy +104..+10D
b = rng(11); if b != 0: return
threshold = i8(match+0x100)/2 + 10 + i8(club+0x25)
if threshold/4 < i8(match+0xFF): match[0xFF] -= 1
f32[+0x4D] += f32[+0x59]
f32[+0x59] = (bits == 0x3F800000) ? 0 : f32[+0x59]*0.5
if u8[match+1] > 50:
    x = u8[match+1] - 50
    v = min(pow(x, 1.25)*0.25, 25.0)      # 1.25 @0x968928, 0.25 @0x96D22C, 25.0 @0x968890/0x96AF88
    f32[+0x4D] -= v
clamp f32[+0x4D] to 1..10000
```

Port: [energy.odin](../src/sim/match/energy.odin) — `energy_update`,
korzysta ze sportowanego `penalty.auxiliary_rolls` (strumień RNG bez zmian).
[check_energy](../tools/check_energy/main.odin) — **5/5**, `make energy`
(dla każdego przypadku szukany jest seed, przy którym `rng(11) == 0`).

Granica precyzji: `pow` w binary64 zamiast x87 (wynik i tak zapisywany jako
f32); jawnie udokumentowane.

Aktualizacja integracji: wynik `auxiliary_rolls.values` jest kopiowany do
`player+0x104..+0x10D` także wtedy, gdy następujące `rng(11)` jest niezerowe.
Wcześniejszy port zużywał RNG, lecz gubił te zapisy.
[Oracle pętli](../experiments/loop-prefix-2026-10-26.json) porównuje cały
stan, w tym te bajty, na 24 osiągniętych aktualizacjach energii w trzech
trybach precyzji. Gałąź pow nie jest osiągnięta przez ten korpus.
