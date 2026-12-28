import SwiftUI

/// Container app. It exists to register the Quick Look extension and the `.lean` file type.
@main
struct QLLeanApp: App {
    var body: some Scene {
        Window("QLLean", id: "main") {
            ContentView()
        }
        .windowResizability(.contentSize)
        .defaultPosition(.center)
    }
}
