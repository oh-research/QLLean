# QLLean

A macOS Quick Look extension that shows `.lean` files with syntax highlighting.
Select a file in Finder and press Space.

<p>
  <img src="docs/light.png" width="49%" alt="A Lean file previewed in light mode, with colored keywords, comments, and theorem names">
  <img src="docs/dark.png" width="49%" alt="The same Lean file previewed in dark mode">
</p>

- Colors follow the VS Code default themes and the system light/dark appearance.
- Handles nested comments, doc comments, raw strings, and `«quoted names»`.
- Native Swift, no web view and no bundled libraries.

## Install

Requires macOS 15 or later.

```sh
brew install --cask oh-research/tap/qllean
open /Applications/QLLean.app
```

Or download the DMG from [Releases](https://github.com/oh-research/QLLean/releases)
and move `QLLean.app` to Applications.

Open the app once after installing or updating. It registers the Quick Look extension
and shows whether the extension is enabled.

If the preview does not appear, enable QLLean under Quick Look extensions in System Settings.

## Uninstall

```sh
brew uninstall --cask qllean
```

## Build

The Xcode project is generated from `project.yml` with [XcodeGen](https://github.com/yonaskolb/XcodeGen).
Set your own signing team there before building.

```sh
xcodegen generate
open qllean.xcodeproj
```

## License

[MIT](LICENSE)

---

QLLean is an independent project. It is not affiliated with or endorsed by Lean FRO.
Keyword categories follow the grammar of [vscode-lean4](https://github.com/leanprover/vscode-lean4).
