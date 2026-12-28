import Foundation

/// Asks the system whether the Quick Look extension is registered and enabled.
enum ExtensionStatus {

    private static let identifier = "com.ohresearch.qllean.qlleanPreview"

    /// Registration finishes shortly after the first launch, so this retries for a few seconds.
    static func waitUntilEnabled() async -> Bool {
        for _ in 0..<10 {
            if isEnabled() { return true }
            try? await Task.sleep(for: .seconds(1))
        }
        return false
    }

    /// `pluginkit` marks a disabled extension with a leading "-".
    private static func isEnabled() -> Bool {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pluginkit")
        process.arguments = ["-m", "-i", identifier]
        process.standardOutput = output
        guard (try? process.run()) != nil else { return false }
        let listing = String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
        return listing.contains(identifier) && !listing.hasPrefix("-")
    }
}
