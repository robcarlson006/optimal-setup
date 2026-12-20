# iOS app (Swift / SwiftUI)

**Pull in**
- `AGENTS.md` with the exact `xcodebuild` build and test commands (scheme, simulator destination), and how to run a single test (`-only-testing:Target/Class/test`).
- `xcode` MCP **in this project's config only** (`.mcp.json` / `.codex/config.toml`) for previews, build logs and running the app.
- Optional: a swiftformat/swiftlint hook on edited files.
- Traps section: signing/team settings (don't change), entitlements, minimum iOS version.

- **Generate the project** (XcodeGen `project.yml` or Tuist), gitignore the `.xcodeproj`, and deny edits to `*.pbxproj`/`*.entitlements`. Removes merge conflicts between parallel agents.
- **Put logic and screens in a local Swift package** (iOS + macOS platforms) so `swift test` runs on the Mac with no simulator. Render screens to PNG with `ImageRenderer` in a Mac test (light/dark/huge text) so agents can look at the UI. It can't draw `List`/`ScrollView`/navigation, so snapshot content views. Example: `~/Developer/My coochie app/scripts/snapshots`.
- Formatter: Xcode's bundled `xcrun swift-format` (no install). Lint `--strict` in the verify script.
- Swift/SwiftUI rules: a short `docs/swift-rules.md` adapted from twostraws/SwiftAgents, linked from AGENTS.md.

**Skip**
- Global iOS skills (the old ios-simulator / iphone-app-debugger skills are archived; the xcode MCP covers them).
- XcodeBuildMCP *and* the xcode MCP together. Pick one. (XcodeBuildMCP was renamed MobileBuildMCP on 2026-09-23; old `XCODEBUILDMCP_*` env vars are ignored.)
- Simulator runtimes on a low-disk Mac (~8 GB each). Use Mac snapshots instead.

**Traps seen before**
- Agents changing signing/bundle settings. Say "never edit project.pbxproj signing" explicitly.
- Duplicate copies of the same app in several folders, with drifted CLAUDE.md files. Keep one repo per app.
- Codex's `workspace-write` sandbox can't run `xcodebuild` (XPC errors) or write `.git` even with `--add-dir`. Let the harness verify/commit for it, or run Codex unsandboxed.
- Codex auto-imports Claude hooks into `.codex/hooks.json` with absolute paths. Make Claude hooks exit early when `CLAUDE_PROJECT_DIR` is unset.
