# Sterowanie grą z macOS (2026-10-25)

## Ustalenia

- `macos-cu` OCR czyta HUD gry, ale **CGEvent kliknięcia nie docierają** do Wine.
- Win32 `SendInput` **działa** po restarcie gry.
- `macos_shot windows` podaje CGWindow id i bounds, ale `game_input` potrzebuje **HWND**.
- `game_input find` znajduje HWND i Windows PID:

```text
$ wine --bottle cm-analysis --no-update --no-gui build/game_input.exe 0 0 find
hwnd=131172 pid=292
```

## Mapowanie współrzędnych

Gra: client **800×600**, okno `bounds=[695,59,800,628]`, scale 2.
Screen → client:

```text
client_x = screen_x - bounds.x
client_y = screen_y - bounds.y - 28   # title bar
```

OCR `Continue` center `[740,202]` → client `(45,115)`, i to kliknięcie
przesunęło grę z 14.7 na 18.7. Wcześniejsze `(131,65)` trafiało w listę newsów.

## Przykład

```bash
wine --bottle cm-analysis --no-update --no-gui \
  build/game_input.exe 292 131172 click 45 115
```

## Tactics / Team Selection (2026-10-25)

- `Tactics → Set To Default → 4-4-2 Defensive` działa (hover + klik), ale
  ustawia tylko formację; na boisku zostają Barthez i Wes Brown.
- Klik w puste **DR** otwiera dialog **„Defender Centre Right”** z
  instrukcjami, nie listę zawodników.
- **Edit** ma Undo/Copy/Copy All/Paste/Reflect/Show Runs — brak wyboru XI.
- To blokuje T8: Team Selection wymaga 11 outfield, a nie znaleziono flow
  przypisania.

## Ograniczenia

- Współrzędne client zależą od aktualnego `bounds`; po każdym ruchu okna
  trzeba je przeliczyć z `macos_shot windows`.
- `macos-cu` AXRaise może podnieść okno, ale CGEvent nadal nie klika.
- Nie używać `screencapture -l <CGWindow>` jako źródła współrzędnych client.
