# Web app (TypeScript)

**Pull in**
- `AGENTS.md` with exact commands: install, dev, `typecheck`, `test`, run a single test (`pnpm vitest run path -t name`), lint.
- One `verify` script (`pnpm typecheck && pnpm test`). It's the definition of done.
- `.claude/settings.json` from the template: deny `.env*`, Stop hook running `verify` for unattended work.
- Optional: one prettier/eslint `--fix` hook on edited files.
- If it uses a DB/auth service, note the local-dev and migration commands, and the trap "never run migrations against prod".
- **5.6 model split:** Opus 5.6 for visual/spatial UI, layout, canvas/3D work; Sonnet 5.6 (pointed at existing components first) for routine component/API edits.

**Skip**
- Global UI/design skills. Point to a design reference file in the repo if design matters.
- Playwright/browser MCP by default. Add it to project `.mcp.json` only when doing UI testing.
- Architecture tours of `src/`.

**Traps seen before**
- Vitest picked up tests inside `.claude/worktrees/`, so exclude it in the test config.
- iCloud-synced folders evicted `node_modules`, so keep repos in `~/Developer`, not in iCloud.
