# Templates

| File | Copy to | When |
|---|---|---|
| `AGENTS.md` | `<repo>/AGENTS.md` | Always. Fill in, then delete unused sections. |
| `claude-settings.json` | `<repo>/.claude/settings.json` | Always with Claude. Denies `.env` and force-push. |
| `verify-on-stop.sh` | `<repo>/.claude/hooks/verify-on-stop.sh` | Unattended runs only. Set `VERIFY_CMD` and add the block below. |

```json
"hooks": {
  "Stop": [{ "hooks": [{ "type": "command", "command": "bash .claude/hooks/verify-on-stop.sh" }] }]
}
```

If a project earns a skill: `<repo>/.agents/skills/<name>/SKILL.md`, plus a symlink `<repo>/.claude/skills/<name>` → `../../.agents/skills/<name>` for Claude.

If it earns an MCP server: `<repo>/.mcp.json` (Claude) and `<repo>/.codex/config.toml` (Codex). Secrets as `${ENV_VAR}`.
