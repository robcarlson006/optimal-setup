# Global setup: the target state for this Mac

What should exist outside any repo. Compare with `history/inventory-YYYY-MM-DD.md` to see the gap.

## Rules (one source)
- `~/.agents/AGENTS.md`: Rob's cross-project preferences, **under 30 lines**: how he likes to work, quota awareness, verify before "done", vault checkpoint rule.
- Symlinked to it: `~/.codex/AGENTS.md`, `~/.gemini/AGENTS.md`.
- `~/.claude/CLAUDE.md`: `@~/.agents/AGENTS.md` plus the Claude-only lines (RTK note).

## Skills and plugins
- None global. `~/.claude/skills`, `~/.agents/skills` and `~/.gemini/config/skills` are empty except the app-managed `synced/` folders.
- Antigravity `~/.gemini/config/skills.json` shouldn't list `~/.claude/skills` (that shows skills twice).
- Claude plugins: language-server (LSP) plugins only.

## MCP
- In every tool: `context7`, `deepwiki`.
- Claude only: `devin` (deferred loading makes it cheap). Remove it if Devin isn't being paid for.
- Per project, not global: `xcode`/`XcodeBuildMCP` (iOS repos), `blender` (3D repos), GitHub (use `gh` instead).
- Removed: `mempalace` (duplicates the vault). Signed-out connectors get disconnected in claude.ai settings.
- No inline tokens. Use env vars.

## Hooks (global)
- `pre_tool_guard.py` (blocks destructive commands) and the RTK hook. Nothing project-specific in global `settings.json` (`autoMode` rules for one repo belong in that repo).

## Memory
- Claude auto-memory: preferences and pointers only. Delete entries that describe old paths.
- Vault `hot.md` ≤ 200 lines; older entries roll into `sessions/hot-archive-YYYY.md`.
- Vault lives somewhere iCloud won't evict (or "Keep Downloaded"). Dataless files broke reads on six or more dates.

## Running several agents on one project
- One worktree, owned paths and build folder per agent; one verify script; one merger.
- Check the build folder from inside a session: a project `env` setting beats what the start script exports.
- Put each review verdict on the pull request; keep pull requests small (about 400 lines).
- Screen changes carry before and after screenshots.
- Testers must be able to fail: plant a fault and watch it get caught before trusting a green run.
- Waiting for work should be a blocking command, not a model polling.
