# Częściowy czytnik taktyk PCT

```bash
/opt/homebrew/bin/odin run tools/inspect_tactics -- game/Data/*.pct
```

CSV zawiera sloty i dwie maski dla każdego pliku. Czytnik dekoduje także siatki i sprawdza zakres punktów. Obsługuje wspólny prefiks wariantów występujących lokalnie; nie odtwarza całego loadera ani algorytmu wyznaczania masek z siatek.

Eksperyment oryginalnego przeliczania:

```bash
python3 tools/penalty_oracle/run_tactics.py
```

Opis i ograniczenia: `research/structures/tactic-layout.md`.
