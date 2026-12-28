import AppKit

/// Styles Lean source with the VS Code default colors, following the system appearance.
enum LeanTheme {

    static func attributedString(for source: String) -> NSAttributedString {
        let paragraph = NSMutableParagraphStyle()
        paragraph.lineSpacing = 3
        let result = NSMutableAttributedString(string: source, attributes: [
            .font: NSFont.monospacedSystemFont(ofSize: 13, weight: .regular),
            .foregroundColor: NSColor.textColor,
            .paragraphStyle: paragraph,
        ])
        for token in LeanTokenizer.tokens(in: source) {
            result.addAttribute(.foregroundColor, value: color(for: token.kind), range: token.range)
        }
        return result
    }

    // MARK: - Palette

    private static let comment = dynamicColor(light: 0x008000, dark: 0x6A9955)
    private static let string = dynamicColor(light: 0xA31515, dark: 0xCE9178)
    private static let number = dynamicColor(light: 0x098658, dark: 0xB5CEA8)
    private static let keyword = dynamicColor(light: 0x0000FF, dark: 0x569CD6)
    private static let definitionName = dynamicColor(light: 0x795E26, dark: 0xDCDCAA)
    private static let unfinishedMarker = dynamicColor(light: 0xCD3131, dark: 0xF44747)

    private static func color(for kind: LeanToken.Kind) -> NSColor {
        switch kind {
        case .comment: return comment
        case .string: return string
        case .number: return number
        case .keyword: return keyword
        case .definitionName: return definitionName
        case .unfinishedMarker: return unfinishedMarker
        }
    }

    private static func dynamicColor(light: Int, dark: Int) -> NSColor {
        NSColor(name: nil) { appearance in
            let isDark = appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            let hex = isDark ? dark : light
            return NSColor(
                srgbRed: CGFloat((hex >> 16) & 0xFF) / 255,
                green: CGFloat((hex >> 8) & 0xFF) / 255,
                blue: CGFloat(hex & 0xFF) / 255,
                alpha: 1
            )
        }
    }
}
