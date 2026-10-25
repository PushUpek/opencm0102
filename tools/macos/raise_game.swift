import Cocoa
import ApplicationServices

// Raise the Wine game window by PID. Usage: raise_game <pid>
let pid = pid_t(CommandLine.arguments.dropFirst().first.flatMap { Int32($0) } ?? 7075)
let app = AXUIElementCreateApplication(pid)
var value: CFTypeRef?
let err = AXUIElementCopyAttributeValue(app, kAXWindowsAttribute as CFString, &value)
if err == .success, let windows = value as? [AXUIElement] {
    for w in windows { _ = AXUIElementPerformAction(w, kAXRaiseAction as CFString) }
    print("raised \(windows.count)")
} else {
    print("ax err \(err.rawValue)")
}
if let running = NSRunningApplication(processIdentifier: pid) {
    running.activate(options: [.activateAllWindows])
}
