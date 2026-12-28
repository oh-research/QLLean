import Foundation

struct LeanToken: Equatable {
    enum Kind {
        case comment, string, number, keyword, definitionName, unfinishedMarker
    }

    let kind: Kind
    /// UTF-16 range, ready for `NSAttributedString`.
    let range: NSRange
}

/// Splits Lean 4 source into the tokens worth coloring. Plain text produces no token.
struct LeanTokenizer {

    private enum Group: String, CaseIterable {
        case lineComment, blockComment, string, attribute, word, number
    }

    private static let pattern: NSRegularExpression = {
        let namePart = #"(?:[\p{L}_][\p{L}\p{N}_'!?]*+|«[^»\n]*»)"#
        let source = [
            #"(?<lineComment>--[^\n]*)"#,
            #"(?<blockComment>/-)"#,
            // Raw string, string, character.
            ##"(?<string>r(?<hashes>#*)"[\s\S]*?"\k<hashes>|"(?:[^"\\]|\\[\s\S])*+"?|'(?:\\(?:x[0-9a-fA-F]{2}|u[0-9a-fA-F]{4}|.)|[^\\'\n])')"##,
            #"(?<attribute>@\[[^\]]*\])"#,
            // Dotted names match as a whole, so `h.at` is not the keyword `at`.
            "(?<word>[.#]?\(namePart)(?:\\.\(namePart))*+)",
            #"(?<number>0[xX][0-9a-fA-F]+|[0-9]+(?:\.[0-9]+)?(?:[eE][+-]?[0-9]+)?)"#,
        ].joined(separator: "|")
        do {
            return try NSRegularExpression(pattern: source)
        } catch {
            preconditionFailure("Invalid Lean token pattern: \(error)")
        }
    }()

    private let source: String
    private let text: NSString
    private let units: [UInt16]
    private var tokens: [LeanToken] = []
    private var expectsDefinitionName = false

    static func tokens(in source: String) -> [LeanToken] {
        var tokenizer = LeanTokenizer(source: source)
        tokenizer.run()
        return tokenizer.tokens
    }

    private init(source: String) {
        self.source = source
        text = source as NSString
        units = Array(source.utf16)
    }

    // MARK: - Scanning

    /// Regular expressions cannot match nested comments, so matching restarts after each one.
    private mutating func run() {
        var location = 0
        while let commentStart = scanUntilBlockComment(from: location) {
            location = endOfBlockComment(from: commentStart)
            let range = NSRange(location: commentStart, length: location - commentStart)
            tokens.append(LeanToken(kind: .comment, range: range))
        }
    }

    /// Returns the start of the next block comment, or nil at the end of the source.
    private mutating func scanUntilBlockComment(from location: Int) -> Int? {
        var commentStart: Int?
        var matches: [(group: Group, range: NSRange)] = []
        let searchRange = NSRange(location: location, length: units.count - location)
        Self.pattern.enumerateMatches(in: source, range: searchRange) { match, _, stop in
            guard let match, let group = Self.group(of: match) else { return }
            if group == .blockComment {
                commentStart = match.range.location
                stop.pointee = true
            } else {
                matches.append((group, match.range))
            }
        }
        for match in matches {
            if let kind = kind(of: match.group, match.range) {
                tokens.append(LeanToken(kind: kind, range: match.range))
            }
        }
        return commentStart
    }

    private static func group(of match: NSTextCheckingResult) -> Group? {
        Group.allCases.first { match.range(withName: $0.rawValue).location != NSNotFound }
    }

    /// An unterminated comment runs to the end of the source.
    private func endOfBlockComment(from start: Int) -> Int {
        let slash = UInt16(UInt8(ascii: "/")), dash = UInt16(UInt8(ascii: "-"))
        var depth = 1
        var index = start + 2
        while index + 1 < units.count {
            switch (units[index], units[index + 1]) {
            case (slash, dash):
                depth += 1
                index += 2
            case (dash, slash):
                depth -= 1
                index += 2
                if depth == 0 { return index }
            default:
                index += 1
            }
        }
        return units.count
    }

    // MARK: - Classification

    private mutating func kind(of group: Group, _ range: NSRange) -> LeanToken.Kind? {
        switch group {
        case .lineComment, .blockComment: return .comment
        case .string: return .string
        case .attribute: return .keyword
        case .number: return .number
        case .word: return wordKind(range)
        }
    }

    private mutating func wordKind(_ range: NSRange) -> LeanToken.Kind? {
        let word = text.substring(with: range)
        let isDefinitionName = expectsDefinitionName && isAfterKeyword(range.location)
        expectsDefinitionName = LeanVocabulary.definitionKeywords.contains(word)

        if LeanVocabulary.keywords.contains(word) { return .keyword }
        if LeanVocabulary.unfinishedMarkers.contains(word) { return .unfinishedMarker }
        return isDefinitionName ? .definitionName : nil
    }

    /// True when only whitespace separates `location` from the previous token, so that
    /// `instance : Foo` does not treat `Foo` as the defined name.
    private func isAfterKeyword(_ location: Int) -> Bool {
        guard let previous = tokens.last else { return false }
        let gap = NSRange(location: NSMaxRange(previous.range), length: location - NSMaxRange(previous.range))
        return text.substring(with: gap).allSatisfy(\.isWhitespace)
    }
}
