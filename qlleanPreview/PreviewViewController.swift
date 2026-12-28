import AppKit
import QuickLookUI

/// Shows a `.lean` file as read-only highlighted text.
final class PreviewViewController: NSViewController, QLPreviewingController {

    private let scrollView = NSTextView.scrollableTextView()

    override func loadView() {
        scrollView.frame = NSRect(x: 0, y: 0, width: 900, height: 1000)
        if let textView = scrollView.documentView as? NSTextView {
            textView.isEditable = false
            textView.textContainerInset = NSSize(width: 16, height: 16)
        }
        view = scrollView
        preferredContentSize = scrollView.frame.size
    }

    func preparePreviewOfFile(at url: URL) async throws {
        // Lean source is always UTF-8; stray invalid bytes become replacement characters.
        let source = String(decoding: try Data(contentsOf: url), as: UTF8.self)
        let textView = scrollView.documentView as? NSTextView
        textView?.textStorage?.setAttributedString(LeanTheme.attributedString(for: source))
    }
}
