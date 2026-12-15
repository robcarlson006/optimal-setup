# Cross-tool single source of truth (Claude Code, Codex, Devin, Antigravity, Hermes)

Researched 2026-12-15. This covers how to keep one rules/skills/MCP set and feed every tool from it.

## 1. What each tool natively reads (late 2026)

This matrix decides most of the design. Paths are verified against official docs unless marked.

| | Project rules | Global rules | Repo skills | Global skills | MCP config |
|---|---|---|---|---|---|
| **Claude Code** | `CLAUDE.md`; **`AGENTS.md` only when no CLAUDE.md/CLAUDE.local.md exists** (v2.1.277+) | `~/.claude/CLAUDE.md` (no global AGENTS.md) | `.claude/skills/` only | `~/.claude/skills/` only | `.mcp.json`, `~/.claude.json` |
| **Codex** | `AGENTS.override.md` > `AGENTS.md` > fallback names, one per directory, root to cwd, 32 KiB total | `~/.codex/AGENTS.md` | `.agents/skills/` (cwd up to repo root) | `~/.agents/skills/` | `~/.codex/config.toml`, `.codex/config.toml` (trusted) |
| **Antigravity** | `AGENTS.md`, `GEMINI.md`, `.agents/rules/*.md`; cumulative | `~/.gemini/AGENTS.md`/`GEMINI.md`, `~/.gemini/config/rules/` | `.agents/skills/` | `~/.gemini/config/skills/`, `~/.agents/skills/` | `.agents/mcp_config.json`, `~/.gemini/config/mcp_config.json` |
| **Devin CLI/cloud** | `AGENTS.md`, `CLAUDE.md`, `.devin/rules/`, `.cursor/`, `.windsurf/`; all at once | `~/.config/devin/AGENTS.md`, `~/.claude/CLAUDE.md` | 10 paths incl. `.agents/`, `.claude/`, `.devin/` | `~/.agents/skills/`, `~/.config/devin/skills/` | `.devin/mcp_config.json`, **imports Claude's MCP** |
| **Hermes** | first match wins: `.hermes.md` > `AGENTS.override.md` > `AGENTS.md` > `CLAUDE.md` > `.cursorrules` | `~/.hermes/SOUL.md` + memory files | its own `~/.hermes/skills/` (+ `skills.external_dirs`) | same | its own config |

Sources:
- Claude Code: [memory docs](https://code.claude.com/docs/en/memory), [changelog](https://claude.com/changelog/claude-code-reads-agents-md), [skills docs](https://code.claude.com/docs/en/skills)
- Codex: [AGENTS.md guide](https://learn.chatgpt.com/docs/agent-configuration/agents-md), [skills](https://developers.openai.com/codex/skills), [MCP](https://learn.chatgpt.com/docs/extend/mcp.md?surface=cli)
- Antigravity: [rules](https://antigravity.google/docs/rules.md), [discovery](https://antigravity.google/docs/customization-discovery/), [MCP](https://antigravity.google/docs/mcp.md)
- Devin: [CLI rules](https://docs.devin.ai/cli/extensibility/rules.md), [read_config_from](https://docs.devin.ai/cli/reference/configuration/read-config-from.md), [skills](https://docs.devin.ai/product-guides/skills.md), [CLI skills](https://docs.devin.ai/cli/extensibility/skills.md)
- Hermes: [context files](https://hermesagent.com/docs/user-guide/features/context-files)

Key consequences:

1. **`AGENTS.md` is now the universal project rules file.** Claude Code reads it natively when no CLAUDE.md exists. Codex, Antigravity, Devin and Hermes read it too. The [agents.md](https://agents.md/) spec is now stewarded by the Agentic AI Foundation (Linux Foundation).
2. **`.agents/skills/` is the universal skill folder, except for Claude Code.** Codex, Antigravity and Devin read it. Claude Code reads only `.claude/skills/`. Requests to add `.agents/skills` to Claude Code are closed, and I couldn't confirm whether the feature shipped ([issue 66352](https://claudeissues.com/issue/66352-feature-support-user-level-agents-skills-discovery-for-cross-agent-single-source)). **Unverified.** The current official skills page doesn't list it, so assume it hasn't shipped.
3. **Global rules have no shared path.** You need one canonical file plus symlinks: `~/.codex/AGENTS.md`, `~/.gemini/AGENTS.md`, `~/.config/devin/AGENTS.md`, and `~/.claude/CLAUDE.md`.
4. **Duplication traps:**
   - Devin loads `CLAUDE.md` **and** `AGENTS.md` (and `~/.claude/CLAUDE.md` **and** `~/.config/devin/AGENTS.md`).
   - Antigravity sums `AGENTS.md` and `GEMINI.md`.
   - Codex lists two skills with the same name separately, without merging them ([Codex skills](https://developers.openai.com/codex/skills)).
   - Antigravity with `~/.claude/skills` as an extra root, plus symlinks into `~/.agents/skills`, lists every skill twice.
   - Claude Code dedupes an AGENTS.md it has already loaded through an import or symlink, but only in `claude-md-and-agents-md` mode ([memory docs](https://code.claude.com/docs/en/memory)).

## 2. Tools for generating per-tool config

### rulesync ([dyoshikawa/rulesync](https://github.com/dyoshikawa/rulesync))
- Node CLI: `npm i -g rulesync`, brew, or a single binary. About 1.7k stars and very active (~9.9k commits).
- **Widest coverage.** The README lists about 82 targets, including Claude Code, Codex CLI, Antigravity IDE/CLI/plugin, Devin Desktop/plugin, **Hermes Agent**, and the AGENTS.md / Agent Skills standards.
- Source lives in `.rulesync/`: `rules/*.md`, `commands/`, `subagents/`, `skills/<n>/SKILL.md`, `mcp.jsonc`, `hooks.jsonc`, `permissions.jsonc`, `.aiignore`. Settings go in `rulesync.jsonc`, with an optional `rulesync.local.jsonc`.
- Features per target cover rules, ignore, MCP, commands, subagents, skills and hooks. It can **simulate** commands, subagents and skills for tools that lack them (project mode only). It has `import` (tool files → `.rulesync/`) and `convert`.
- **Global mode** (`--global`) writes to `~/.claude/`, `~/.codex/` and `~/.agents/`. Its docs suggest a dedicated source dir such as `~/.aiglobal/` ([DeepWiki](https://deepwiki.com/search/6090a185-21d4-4bcf-ab80-08a11aa4d075)).
- Caveats:
  - `generate --delete` can remove skills it doesn't own unless `preserveUnownedSkills` is set. That's dangerous for a shared `~/.agents/skills`.
  - Codex commands are global-only.
  - It doesn't set Codex project trust.
  - It produces generated files, so you have to regenerate after every edit.
  - Watch out for the unrelated PyPI package that's also called "rulesync" ([developertoolkit comparison](https://developertoolkit.ai/en/ecosystem/frameworks/rules-sync/)).

### Ruler ([intellectronica/ruler](https://github.com/intellectronica/ruler))
- `npm i -g @intellectronica/ruler`. About 3.0k stars.
- Source is `.ruler/AGENTS.md` + `ruler.toml` + any `*.md` (concatenated) + `.ruler/skills/`. Global source is `~/.config/ruler`.
- `ruler apply` writes every agent's file. `ruler revert` restores `.bak` files. It manages a `.gitignore` block.
- MCP comes from `[mcp_servers.*]` in TOML, merged by default.
- Caveats ([DeepWiki](https://deepwiki.com/search/52875409-0c3c-4244-9866-1831d34816e9)):
  - **No Devin target.**
  - Antigravity output goes to the **legacy** `.agent/rules/ruler.md` and `.agent/skills/` paths.
  - Every agent gets the same concatenated rules.
  - Nested mode and skills are experimental.
  - MCP is written to project paths only, and Codex MCP needs `CODEX_HOME` pointed at the project.

### Vercel `skills` CLI ([vercel-labs/skills](https://github.com/vercel-labs/skills))
- `npx skills add <repo>` installs skills for detected agents.
- **Symlink mode** keeps one canonical copy in `.agents/skills/<skill>` and links each agent's folder to it, e.g. `.claude/skills/`.
- Global paths: Claude `~/.claude/skills/`, Codex `~/.agents/skills/`, Antigravity `~/.gemini/config/skills/`, Devin `~/.config/devin/skills/`. A lockfile (`skills-lock.json`) is kept, and `npx skills update` refreshes ([DeepWiki](https://deepwiki.com/search/480a72bc-33a0-45d5-b2c7-f913f6914cf7)).
- Good for *third-party* skills. It doesn't handle rules or MCP.

### Plain symlinks + a small install script (the "dotagents" pattern)
- One canonical `AGENTS.md` and one `skills/` folder in a git repo, plus an idempotent `install.sh` that symlinks them into each tool's paths.
- Examples: [faruzzy/ai-dotfiles](https://github.com/faruzzy/ai-dotfiles) (Claude + Codex + agy, MCP registered via each CLI from `mcp/servers.txt`), [cypher0n3/dotagents](https://github.com/cypher0n3/dotagents), and [pnwilly/dotfiles](https://github.com/pnwilly/dotfiles). See setup-repos-survey.md.
- Upside: nothing to regenerate, edits apply instantly, no tool in between.
- Downside: no per-tool divergence (frontmatter, hooks, permissions), and you have to check that every tool follows directory symlinks. pnwilly flags this as an unverified assumption.

### Symlinked AGENTS.md / CLAUDE.md in repos
- `ln -s AGENTS.md CLAUDE.md` used to be the standard trick ([agents.md](https://agents.md/), [FerroxLabs/agents-md](https://github.com/FerroxLabs/agents-md)).
- **Now mostly unnecessary for Claude** (2.1.277+ reads AGENTS.md). It's actively harmful for Devin, which would load the same content twice under two names (unverified whether Devin dedupes symlinks).

### Comparison

| | Symlinks + script | rulesync | Ruler | skills CLI |
|---|---|---|---|---|
| Rules | yes (identical text) | yes, per-tool format | yes (concatenated) | no |
| Skills | yes | yes (+ simulation) | experimental | yes, best for 3rd-party |
| MCP | via each tool's `mcp add` | yes (+ tool filters) | project only | no |
| Hooks/permissions | manual | yes | no | no |
| Devin / Hermes | yes (paths) | yes / yes | no / no | Devin yes |
| Antigravity path | `.agents/` (current) | `.agents/` | `.agent/` (legacy) | `.agents/` |
| Moving parts | one shell script | Node CLI + generated files | Node CLI + generated files | Node CLI + lockfile |
| Failure mode | broken links if repo moves | stale outputs if you forget `generate`; `--delete` overreach | stale outputs; legacy paths | duplicate listing if folders overlap |

Also seen: agent-rules-sync, agentsync, ai-rules-sync (smaller, less adopted) ([developertoolkit](https://developertoolkit.ai/en/ecosystem/frameworks/rules-sync/)), and [GitHub Spec Kit](https://github.github.com/spec-kit/reference/integrations.html), which writes per-agent skill files. Spec Kit warns that installing several integrations in one project can make agents see each other's commands, and notes that Codex and Antigravity share `.agents/skills/` ([DeepWiki](https://deepwiki.com/search/c85f2f21-3c39-4aca-9f66-750ed798e737)).

## 3. Does more context even help? (a reason to keep the source small)

- Gloaguen et al., *Evaluating AGENTS.md* (ICLR 2026), tested Claude Code, Codex and Qwen Code on SWE-bench Lite plus 12 repos. LLM-generated context files slightly **lowered** success, developer-written ones raised it only ~4%, and both **raised cost by more than 20%**. The authors conclude that human-written files should state only minimal requirements ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)).
- Claude's docs say to keep each CLAUDE.md under 200 lines, that imports don't save context, and that contradictions make Claude pick one arbitrarily. `/doctor prompt-audit` (v2.1.283+) finds conflicts across CLAUDE.md, AGENTS.md, skills and rules ([memory docs](https://code.claude.com/docs/en/memory)).
- Hard caps: Devin auto-includes 16 KiB per AGENTS.md, Codex 32 KiB total, and Antigravity has a 20k-token always-on budget.

**So the single source should be short. Its value is consistency, not volume.**

## 4. Recommended approach for this user

Goal: one place to edit and zero duplicate loading, across Claude Code, Codex, Devin and Antigravity, with Hermes and the vault handling memory. The user is on the Pro plan, prefers already-installed tools, and repos already use `AGENTS.md` plus a thin `GEMINI.md`.

**Pick: plain symlinks + one small idempotent script, no generator.** Revisit rulesync (global mode, from a dedicated source dir) only if per-tool hooks or permissions start drifting and need syncing too.

### Layout

```
~/.agents/                      # canonical (a git repo, or a folder inside optimal-setup symlinked here)
  AGENTS.md                     # global rules, ~40 lines, tool-neutral
  skills/<name>/SKILL.md        # all personal skills (Codex, agy, Devin read this natively)
  mcp/servers.txt               # one line per global MCP server: name, transport, command/url, env var names
  install.sh                    # idempotent; --dry-run; backs up before replacing
```

### What `install.sh` links

| Target | Action |
|---|---|
| `~/.codex/AGENTS.md` | symlink → `~/.agents/AGENTS.md` |
| `~/.gemini/AGENTS.md` | symlink → `~/.agents/AGENTS.md` |
| `~/.config/devin/AGENTS.md` | symlink → `~/.agents/AGENTS.md` |
| `~/.claude/CLAUDE.md` | **real file**, a thin wrapper: `@~/.agents/AGENTS.md` + Claude-only lines (`@RTK.md`, hooks notes) |
| `~/.claude/skills/<name>` | per-skill symlink → `~/.agents/skills/<name>` (Claude doesn't read `~/.agents/skills`) |
| `~/.gemini/config/skills.json` | **remove** `~/.claude/skills` from skill roots, or agy lists every skill twice |
| MCP | for each line in `servers.txt`: `claude mcp add -s user …`, `codex mcp add …`, `agy mcp add …` (skip if present). **Don't add to Devin.** It imports Claude's MCP. |

### Per project

- **`AGENTS.md` is the only rules file.** Delete thin `GEMINI.md` files unless they hold Gemini-only content, because Antigravity adds them on top of AGENTS.md.
- **Don't add `CLAUDE.md`.** Claude reads AGENTS.md when no CLAUDE.md exists. If Claude-only content is unavoidable, use a CLAUDE.md that starts with `@AGENTS.md`, and accept that Devin will load both. Alternatively, set `.devin/config.json` `read_config_from.claude=false`, but note that this also stops Devin importing `.claude/skills` and MCP.
- **Don't add `CLAUDE.local.md`.** It silently turns off Claude's AGENTS.md reading ([memory docs](https://code.claude.com/docs/en/memory)).
- **Repo skills go in `.agents/skills/`**, with a `.claude/skills → ../.agents/skills` directory symlink for Claude. Check that Claude follows the symlink by running `/skills` (**unverified**; pnwilly flags the same doubt).
- **MCP:**
  - Claude: `.mcp.json` with `${ENV}` references.
  - Codex: `.codex/config.toml`, which needs a trusted project.
  - agy: `.agents/mcp_config.json`.
  - Devin: picks up `.mcp.json`.
  - Only add MCP for project-only servers (Xcode, Blender, GitHub).
- **Cloud Devin:** `.devin/blueprint.yaml`.

### Per-tool exceptions (keep them few and explicit)

These stay native and are not synced:

- Claude: `settings.json`, hooks, and auto memory.
- Codex: `config.toml` model, trust, `rules/default.rules`.
- agy: `settings.json` toolPermission.
- Devin: web-app Skills/plugins and the blueprint.

The one-source rule covers instructions, skills and the MCP list only.

### Verification after setup

Each tool should show the same rule text once and each skill once:

- Claude: `/memory`, `/skills`, `/context`
- Codex: `/status` and the skills list
- agy: the Customizations panel
- Devin: `devin rules list`
- Claude Code: `/doctor prompt-audit` to catch contradictions

### Why not rulesync now

- It would add a Node build step and generated-file churn in every repo.
- Its `--delete` behaviour is risky on a shared `~/.agents/skills`.
- Its main advantage, per-tool format translation of hooks, permissions and subagents, isn't needed: every tool already reads AGENTS.md and SKILL.md natively.
- It *is* the best option if the user later wants hooks/permissions synced too, or wants Hermes and Devin-plugin outputs generated.
