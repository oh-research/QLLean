import Foundation

/// Registers the bundled Quick Look extension and reports whether it is enabled.
enum ExtensionStatus {

    private static let identifier = "com.ohresearch.qllean.qlleanPreview"

    /// Launching the app does not always register the extension after a reinstall, so this
    /// adds it explicitly. The system can take a few seconds to accept it, hence the retries.
    static func registerAndWait() async -> Bool {
        for _ in 0..<15 {
            let listing = pluginkit(["-m", "-i", identifier])
            if listing.contains(identifier) {
                // A leading "-" means the user turned the extension off; leave that choice alone.
                return !listing.hasPrefix("-")
            }
            if let extensionURL = Bundle.main.builtInPlugInsURL?.appendingPathComponent("qlleanPreview.appex") {
                _ = pluginkit(["-a", extensionURL.path])
            }
            try? await Task.sleep(for: .seconds(1))
        }
        return false
    }

    private static func pluginkit(_ arguments: [String]) -> String {
        let process = Process()
        let output = Pipe()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pluginkit")
        process.arguments = arguments
        process.standardOutput = output
        guard (try? process.run()) != nil else { return "" }
        return String(decoding: output.fileHandleForReading.readDataToEndOfFile(), as: UTF8.self)
    }
}
