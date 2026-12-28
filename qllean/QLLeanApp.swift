import SwiftUI

/// Container app. It exists to register the Quick Look extension and the `.lean` file type.
@main
struct QLLeanApp: App {
    var body: some Scene {
        Window("QLLean", id: "main") {
            VStack(spacing: 8) {
                Text("QLLean").font(.title)
                Text("Select a .lean file in Finder and press Space.")
                Text("If the preview does not appear, enable QLLean under Quick Look extensions in System Settings.")
                    .font(.callout)
                    .foregroundStyle(.secondary)
            }
            .multilineTextAlignment(.center)
            .padding(32)
            .frame(width: 420)
        }
        .windowResizability(.contentSize)
    }
}
