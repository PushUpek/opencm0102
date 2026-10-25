# macOS GUI helpers for the Wine game

These are observation/automation helpers for the CrossOver CM 01/02 window.
They do not modify the game.

```bash
swiftc -module-cache-path build/swift-cache tools/macos/raise_game.swift -o build/raise_game
build/raise_game 7075          # AXRaise + activate the game PID
swiftc -module-cache-path build/swift-cache tools/macos/click_hold.swift -o build/click_hold
build/click_hold 723 158       # held CGEvent click at screen coords
swiftc -module-cache-path build/swift-cache tools/macos/move_mouse.swift -o build/move_mouse
build/move_mouse 825 236       # hover (Win32 menus open on hover)
```

Find the game PID/window with `macos-cu shot windows` and `macos-cu ocr`.
The game surface has no usable AX tree, so OCR is the locator. In the
2026-10-25 session AXRaise worked (`raised 1`), but CGEvent clicks still did
not change the paused game; see
`research/experiments/macos-cu-game-control-2026-10-25.json`.
