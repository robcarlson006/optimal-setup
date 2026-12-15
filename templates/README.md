# Templates

| File | Copy to | Notes |
|---|---|---|
| `AGENTS.md` | `<repo>/AGENTS.md` | The only rules file. Fill in, then delete unused sections. |
| `claude-settings.json` | `<repo>/.claude/settings.json` | Deny `.env`, block force-push. Drop the Stop hook for small or interactive projects. |
| `verify-on-stop.sh` | `<repo>/.claude/hooks/verify-on-stop.sh` | Pairs with the Stop hook. Set `VERIFY_CMD`. |

Repo skills (only if a workflow repeats in that project): `<repo>/.agents/skills/<name>/SKILL.md`, plus a symlink `<repo>/.claude/skills/<name>` → `../../.agents/skills/<name>` for Claude.

Per-project MCP: `<repo>/.mcp.json` (Claude) and `<repo>/.codex/config.toml` (Codex). Secrets as `${ENV_VAR}`.
