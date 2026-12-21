# Per-tool notes

Only what differs between tools. Detail and sources are in `research/`.

## Claude Code → [research/claude-code.md](../research/claude-code.md)
- **5.6 models:** `sonnet` (Sonnet 5.6) for everyday scoped work, `opus` (Opus 5.6) for 30m+ autonomous runs/large refactors/visual-spatial work, or `opusplan` (Opus 5.6 plan + Sonnet 5.6 execute).
- **Effort:** adaptive thinking is always on (legacy API `thinking.budget_tokens` throws `400`). Default is `medium`; use `high` for complex bugs/architecture, `xhigh` for long-horizon runs, avoid `max` on routine tasks. Prompt explicitly for concision.
- **Prompting:** skip "double-check"/"be thorough" prose (5.6 self-checks natively), explain *why* instead of rigid steps, bound scope on narrow tasks, and cap subagent spawning.
- **Safeguards:** stricter bio/cyber/crypto (and narrow Opus AI-pretraining) classifiers may redirect to an earlier model or return `stop_reason: "refusal"`.
- Reads `AGENTS.md` natively when there's no `CLAUDE.md` (2.1.277+). Loads nested files lazily.
- Does **not** read `.agents/skills`. For a repo skill, symlink `.claude/skills/<name>` → `../../.agents/skills/<name>`, then check with `/skills`.
- Useful: plan mode, `/doctor prompt-audit` (finds stale or contradictory rules), deny rules in `.claude/settings.json`, Stop hook for verification, auto-compact at 300–400K.
- Deferred tool loading keeps MCP cheap here, so Claude is the right home for occasional servers like `devin`.

## Codex → [research/codex.md](../research/codex.md)
- Loads the `AGENTS.md` chain from repo root to the start folder, with a 32 KiB combined cap. Start it in the subfolder you're working in.
- No deferred tool loading, so keep MCP lists **shortest** here. Use `enabled_tools`, and `startup_timeout_sec` > 10 for `npx`/`uvx` servers.
- Must-hold rules go in `.rules` files; there's a blocking Stop hook for verification.
- Avoid Fast mode on a limited plan (2–2.5x quota).
- `codex review` on the final commit is a good independent reviewer.

## Devin → [research/devin.md](../research/devin.md)
- Reads `AGENTS.md` **and** `CLAUDE.md` together, so another reason not to keep both. It auto-loads only the first ~16 KB.
- Knowledge is deprecated and playbooks are becoming skills, so use `.agents/skills/`.
- Commit `.devin/blueprint.yaml` (environment setup) and test it before relying on cloud runs.
- Worth paying for only with a steady queue of async, testable tickets (under ~3 h each). Otherwise the free DeepWiki covers it.
- Headless Devin can't run shell commands without approval.

## Antigravity (agy) → [research/antigravity-gemini.md](../research/antigravity-gemini.md)
- Adds up every rules file it finds (`AGENTS.md` + `GEMINI.md` …), so no `GEMINI.md`.
- 20K-token budget shared by rules, skill listings and MCP tools. Keep all three lean.
- Use `.agents/` paths (not the old `.agent/`). Workflows are deprecated in favour of skills.
- Gemini CLI is legacy for consumer tiers since 2026-06-18.

## Hermes → [research/memory-and-mcp.md](../research/memory-and-mcp.md)
- Reads sessions and the vault, and writes `wiki/`. Leave it the distiller. Don't make it a second rules store (`hermes import-agent --sync` copies your rules into its small memory).
- Has its own `~/.hermes/skills`. These aren't part of the coding agents.

## Cross-tool sync → [research/cross-tool-sync.md](../research/cross-tool-sync.md)
- **Per repo:** just `AGENTS.md` + `.agents/skills/` (+ Claude symlink). No generator needed.
- **Big multi-agent repos:** generate per-tool files from one `agents/` folder with a `--check` step in CI, the way the foundation repo does (`pnpm sync-agents`). → [scenarios/multi-agent.md](../scenarios/multi-agent.md)
- **Global:** one short preferences file, with the others symlinked to it. See [global-setup.md](global-setup.md).
- Revisit `rulesync` only if hooks and permissions also need syncing across tools.
