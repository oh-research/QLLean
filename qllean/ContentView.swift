import SwiftUI

struct ContentView: View {
    /// Nil while the check is running.
    @State private var isExtensionEnabled: Bool?

    private let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""

    var body: some View {
        VStack(spacing: 0) {
            about
            Divider()
            status
            Divider()
            references
        }
        .frame(width: 450)
        .task { isExtensionEnabled = await ExtensionStatus.waitUntilEnabled() }
    }

    // MARK: - Sections

    private var about: some View {
        VStack(spacing: 12) {
            Image(nsImage: NSApplication.shared.applicationIconImage)
                .resizable()
                .frame(width: 96, height: 96)
                .accessibilityHidden(true)
            Text("QLLean").font(.title).fontWeight(.bold)
            Group {
                Text("Version \(version)")
                Text("Developed by oh-research")
            }
            .font(.callout)
            .foregroundStyle(.secondary)
            Text("[github.com/oh-research/QLLean](https://github.com/oh-research/QLLean)").font(.caption)
        }
        .padding(.top, 28)
        .padding(.bottom, 20)
    }

    private var status: some View {
        VStack(spacing: 8) {
            switch isExtensionEnabled {
            case nil:
                Label("Checking the Quick Look extension…", systemImage: "hourglass")
                    .foregroundStyle(.secondary)
            case true?:
                Label("The Quick Look extension is enabled.", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                hint("Select a .lean file in Finder and press Space.")
            case false?:
                Label("The Quick Look extension is not enabled.", systemImage: "exclamationmark.triangle.fill")
                    .foregroundStyle(.orange)
                hint("Turn on QLLean under Quick Look extensions in System Settings.")
            }
        }
        .frame(maxWidth: .infinity, minHeight: 48)
        .padding(.vertical, 16)
    }

    private var references: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Based On").font(.headline).frame(maxWidth: .infinity)
            referenceRow("vscode-lean4", detail: "Keyword categories", license: "Apache-2.0")
            referenceRow("VS Code", detail: "Default light and dark colors", license: "MIT")
            Text("Not affiliated with or endorsed by Lean FRO.")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
                .padding(.top, 8)
        }
        .padding(.horizontal, 24)
        .padding(.top, 12)
        .padding(.bottom, 20)
    }

    // MARK: - Pieces

    private func hint(_ text: String) -> some View {
        Text(text).font(.callout).foregroundStyle(.secondary)
    }

    private func referenceRow(_ name: String, detail: String, license: String) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name).font(.system(.body, design: .monospaced)).fontWeight(.medium)
                Text(detail).font(.caption).foregroundStyle(.secondary)
            }
            Spacer()
            Text(license).font(.caption).foregroundStyle(.secondary)
        }
    }
}
