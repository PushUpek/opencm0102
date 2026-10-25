import CoreGraphics

// Move the cursor to screen coordinates without clicking (for Win32 menus
// that open on hover). Usage: move_mouse <x> <y>
let x = Double(CommandLine.arguments[1])!
let y = Double(CommandLine.arguments[2])!
CGEvent(mouseEventSource: nil, mouseType: .mouseMoved,
        mouseCursorPosition: CGPoint(x: x, y: y), mouseButton: .left)?
    .post(tap: .cghidEventTap)
