import Foundation
import CoreGraphics
let windows = CGWindowListCopyWindowInfo(.optionOnScreenOnly, kCGNullWindowID) as? [[String: Any]] ?? []
let matches = windows.filter {
 let title = $0[kCGWindowName as String] as? String ?? ""
 let owner = $0[kCGWindowOwnerName as String] as? String ?? ""
 return title == "Championship Manager 01/02" || owner.lowercased() == "cm0102.exe"
}
let data = try JSONSerialization.data(withJSONObject: matches, options: [.sortedKeys])
print(String(data: data, encoding: .utf8)!)
