# OpenCM0102

Native & WebAssembly (**WASM**) standalone **Championship Manager 01/02** reimplementation in **Odin** with **raylib**, built from binary-level reverse engineering and bit-exact verification against original `cm0102.exe` (v3.9.60, SHA-256 `0c78e7da...9bff86`).

> **Play in your browser (WebAssembly):** [**https://pushupek.github.io/opencm0102/**](https://pushupek.github.io/opencm0102/)
> Select your local CM 01/02 folder **or drop `CM0102.iso` directly onto the page** once (~75 MB of required & used assets are extracted on-device and cached locally in browser **IndexedDB** — never uploaded). Career saves (`CMSV v3`) are persisted in IndexedDB and can be exported/imported as `.cmsv` files compatible with desktop builds.

> **Getting the original game files:** Championship Manager 01/02 was officially released as freeware by Eidos/SI and the original CD image (`CM0102.iso`) can be downloaded from [**FM Scout — Championship Manager 01/02 Free Download**](https://www.fmscout.com/a-championship-manager-0102-free-download.html). Both the **Web** and **Desktop** builds include a built-in ISO 9660 / InstallShield 5.x extractor (`Import .ISO...` or drag & drop `CM0102.iso`) so you do not need Windows, Wine, or any external tools. This repository contains no original copyrighted game binaries or data.

## Features

- **1:1 Bit-Exact Match Engine (`src/sim/match`, `006B6BD0` loop)**:
  - Verified against two independent full live matches (1,522/1,522 roots, 1,187,722 + 190 ordered PRNG draws, 3,044 full `40×446 B` player samples, 2 × 1 MiB terminal arenas, **0 differences**).
  - Live **Match Day** with real-time **2D pitch view** (9×12 grid, 22 players, ball carrier, live commentary), in-match mentality & tackling switches, and up to 3 live substitutions injected directly into the 1 MiB arena.
- **All 176 Playable CM 01/02 Leagues (3,564 Clubs) + European Champions Cup (`src/sim/season`)**:
  - Default **92-Club 4-Tier English Football League Pyramid** (Premier 20, First 24, Second 24, Third 24) plus one-click access in **New Game** to **all 176 playable leagues** from `game/Data/` (Italy Serie A+B, Spain 1st+2nd, Germany 1st+2nd, France 1st+2nd, Poland, Scotland, Netherlands, Portugal, Brazil, Argentina, MLS, J-League, etc.).
  - Automatic end-of-season **promotion & relegation (3 down / 3 up)** across active tier boundaries with full squad movement.
  - **Domestic Cup** (auto-scaled for 8–24+ club leagues, extra time & penalty shootouts) and **European Champions Cup** (top 4 domestic clubs + top European clubs).
- **Original CM 01/02 Audio & Skins (`src/app/media.odin`)**:
  - Native `.RGN` decoder (`800×600` RGB565 backgrounds from `game/Pictures/*.RGN`) with live skin switcher (`K` key) and 3 UI color themes.
  - Native `.wav` match sound effects from `game/Sounds/` (Kickoff, Goal, Whistle, Card, Foul, Crowd chants) with live toggle (`V` key).
- **Career Depth (`src/sim/season/career_depth.odin`, `economy.odin`, `development.odin`)**:
  - **New Game** club selector across all 92 English clubs.
  - **Manager Inbox & Board Confidence** (monthly reviews, expectations, trophies, job offers from rival clubs).
  - **Finances, Contracts & Bosman Transfers** (weekly wages, gate receipts, contract renewals, £0 Bosman free signings, Wonderkids `<=21` scouting across all 4 divisions).
  - **Player Aging, Development, Retirements & Youth Regens**.
- **Versioned Binary Save/Load (`CMSV v3`, `src/sim/save`)**:
  - Saves all active divisions, European Champions Cup, multi-season honours, Board state, and Manager Inbox with 64-bit **FNV-1a** checksum verification and **0 memory leaks**.
- **Zero `build/` Runtime Dependencies**:
  - Loads the official 51,000-entry PRNG table directly from `game/cm0102.exe` (`0x6A2454`, with built-in deterministic fallback) and embeds the compressed match engine seed (`src/sim/season/engine_seed.cmes`).

## Architecture

Strict separation between headless simulation and presentation (**0 `raylib` imports** in `src/sim/` and `src/legacy/`):

- `src/sim/` — Headless simulation packages (`geometry`, `numeric`, `penalty`, `random`, `records`, `match`, `day`, `season`, `save`).
- `src/legacy/` — Original CM 01/02 binary formats, ISO/CAB extractor & calendar (`date`, `db`, `iso`, `match`, `tactics`).
- `src/app/` — Desktop & WebAssembly `raylib` frontend (`New Game`, `Table`, `Inbox`, `Squad`, `Tactics`, `Scout`, `FA Cup`, `Europe`, `Fixtures`, `Match Day`).
- `tools/audit/` — Parallel regression harness (`592 PASS / 7 KNOWN-RED / 0 FAIL`).

## Build & Run

Requirements: [Odin](https://odin-lang.org/) (`dev-2026-12` or newer, with bundled `vendor:raylib`) and local `game/Data/` (plus `game/cm0102.exe` for the original PRNG table).

```bash
# Type-check all 16 Odin packages
make check

# Build native desktop binary -> build/opencm0102
make app

# Build standalone CLI ISO extractor -> build/cm0102-extract
make extract-iso
./build/cm0102-extract path/to/CM0102.iso ./game

# Build macOS application bundle -> build/OpenCM0102.app
make bundle

# Type-check & build WebAssembly bundle (requires Emscripten `emcc`) -> build/web/
make check-wasm
make web
make web-serve

# Launch the desktop game
./build/opencm0102

# Run full parallel regression audit (599 checks)
make audit
```

### Keyboard Shortcuts (in-game)
- `SPACE` — Continue (+1 day) / Kick Off / Pause-Resume during Match Day
- `M` — Advance to Next Matchday
- `F` — Simulate rest of current season
- `S` / `L` — Save / Load full career (`opencm0102-save.cmsv`, `CMSV v3`)
- Mouse Wheel — Scroll Inbox, Squad, and Scout lists

See [research/PLAN.md](research/PLAN.md) and [research/STATUS.md](research/STATUS.md) for the complete reverse-engineering plan, verification reports, and milestone history.
