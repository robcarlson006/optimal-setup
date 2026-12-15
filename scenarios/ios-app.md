# iOS app (Swift / SwiftUI)

**Pull in**
- `AGENTS.md` with the exact `xcodebuild` build and test commands (scheme, simulator destination), and how to run a single test (`-only-testing:Target/Class/test`).
- `xcode` MCP **in this project's config only** (`.mcp.json` / `.codex/config.toml`) for previews, build logs and running the app.
- Optional: a swiftformat/swiftlint hook on edited files.
- Traps section: signing/team settings (don't change), entitlements, minimum iOS version.

**Skip**
- Global iOS skills (the old ios-simulator / iphone-app-debugger skills are archived; the xcode MCP covers them).
- XcodeBuildMCP *and* the xcode MCP together. Pick one.

**Traps seen before**
- Agents changing signing/bundle settings. Say "never edit project.pbxproj signing" explicitly.
- Duplicate copies of the same app in several folders, with drifted CLAUDE.md files. Keep one repo per app.
