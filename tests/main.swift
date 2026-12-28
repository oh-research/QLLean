import Foundation

// Run with scripts/test.sh. Each case lists the exact tokens expected, in order.

func check(_ source: String, _ expected: [(LeanToken.Kind, String)], line: Int = #line) {
    let actual = LeanTokenizer.tokens(in: source).map { ($0.kind, (source as NSString).substring(with: $0.range)) }
    guard actual.elementsEqual(expected, by: ==) else {
        print("FAIL line \(line)\n  expected: \(expected)\n  actual:   \(actual)")
        exit(1)
    }
}

check("/- a /- b -/ \" c -/ def f", [(.comment, "/- a /- b -/ \" c -/"), (.keyword, "def"), (.definitionName, "f")])
check("/-- 한글 𝓝 -/ theorem\n  A.b' : ℝ", [(.comment, "/-- 한글 𝓝 -/"), (.keyword, "theorem"), (.definitionName, "A.b'")])
check("/-! open", [(.comment, "/-! open")])
check("x -- by /- no\nby", [(.comment, "-- by /- no"), (.keyword, "by")])
check(#""a \" -- b" 'x' '\n' h' '"#, [(.string, #""a \" -- b""#), (.string, "'x'"), (.string, #"'\n'"#)])
check(##"r#"a " b"# r"c\" 1"##, [(.string, ##"r#"a " b"#"##), (.string, #"r"c\""#), (.number, "1")])
check("instance : Foo", [(.keyword, "instance")])
check("namespace Foo", [(.keyword, "namespace")])
check("h.by h.1.where simp", [(.number, "1")])
check("∀ y, #s #eval 0x1F", [(.keyword, "#eval"), (.number, "0x1F")])
check("@[simp] lemma «a b» := by sorry", [
    (.keyword, "@[simp]"), (.keyword, "lemma"), (.definitionName, "«a b»"), (.keyword, "by"), (.unfinishedMarker, "sorry"),
])

// Any file passed as an argument must produce ordered, in-bounds tokens.
for path in CommandLine.arguments.dropFirst() {
    guard let source = try? String(contentsOfFile: path, encoding: .utf8) else { fatalError("Cannot read \(path)") }
    let start = Date()
    let tokens = LeanTokenizer.tokens(in: source)
    let milliseconds = Int(Date().timeIntervalSince(start) * 1000)
    var end = 0
    for token in tokens {
        precondition(token.range.location >= end)
        end = NSMaxRange(token.range)
    }
    precondition(end <= source.utf16.count)
    print("\(URL(fileURLWithPath: path).lastPathComponent): \(tokens.count) tokens, \(milliseconds) ms")
}
print("PASS")
