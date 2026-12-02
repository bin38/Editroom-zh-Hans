import AppKit

/// The community build publishes independently of upstream's signed update feed.
@MainActor
final class Updates: ObservableObject {
    static let shared = Updates()
    func check() {
        NSWorkspace.shared.open(URL(string: "https://github.com/bin38/Editroom-zh-Hans/releases")!)
    }
}
