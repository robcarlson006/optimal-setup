# Google Antigravity (agy) and Gemini CLI

Researched 2026-12-15. Primary source: the official docs at antigravity.google.

## 1. Status: Gemini CLI is legacy, Antigravity CLI (`agy`) replaces it

- Google announced the move on May 19, 2026. **Gemini CLI stopped serving requests on June 18, 2026** for AI Pro/Ultra and free Code Assist individual users. It stays available for Code Assist Standard/Enterprise licences and through paid Gemini API keys. Skills, hooks, subagents and extensions (now "Antigravity plugins") carry over, but the announcement says there won't be 1:1 parity at launch ([Google Developers Blog](https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/)).
- `agy plugin import gemini` brings Gemini extensions across, and on its first run `agy` copies your local Gemini config into the Antigravity profile ([Flutter docs](https://docs.flutter.dev/ai/antigravity-cli), [The Register](https://www.theregister.com/ai-ml/2026/05/20/bye-bye-gemini-cli-google-nudges-devs-toward-antigravity/5243605)). The migration guide is at antigravity.google/docs/gcli-migration (not fetched).
- **Anything written for Gemini CLI is likely outdated:** `.gemini/settings.json` `context.fileName`, `~/.gemini/GEMINI.md`-only setups, and `gemini extensions install`. That includes many "GEMINI.md best practices" blog posts from 2025.

## 2. Rules files

From the [Antigravity rules docs](https://antigravity.google/docs/rules.md):

- **Workspace rules** are read at each directory level from the workspace folder up to the repo root:
  - `AGENTS.md` or `GEMINI.md`
  - `.agents/AGENTS.md` or `.agents/GEMINI.md`
  - `.agents/rules/*.md`, scanned flat with no subfolders (legacy path `.agent/rules/`)
- **Global rules:**
  - `~/.gemini/AGENTS.md`, `~/.gemini/GEMINI.md`, `~/.gemini/config/AGENTS.md`, `~/.gemini/config/GEMINI.md`: standalone files, always on.
  - `~/.gemini/config/rules/*.md`: modular rules. These **must** have frontmatter.
  - The IDE/extension list leaves out the two `~/.gemini/config/*.md` files, so use **`~/.gemini/AGENTS.md`** for something every surface reads.
- **Rules are cumulative.** Antigravity "combines all the rules it finds into the prompt", so there's no override and no dedupe. A thin `GEMINI.md` next to `AGENTS.md` therefore adds tokens. It doesn't replace anything.
- **Triggers for `rules/*.md` frontmatter:**
  - `always_on`
  - `model_decision`: only the path and description are injected, and the agent reads the full rule on demand. Needs a `description`.
  - `glob`: needs `globs`.
  - `manual`: loaded by @-mention, which the IDE/App support but the CLI doesn't.
  - A missing or invalid trigger means the file is **silently dropped**.
- **Limits:**
  - Per rule file: 24,000 bytes after `@[label](path)` inlining. Bigger files get truncated.
  - Global plus `always_on` rules share a **20,000-token budget**. When it overflows, the largest files are demoted to pointers.
  - An older community guide says rules are capped at 12,000 characters ([dev.to](https://dev.to/malloc72p/antigravity-getting-the-most-out-of-agentic-coding-with-rules-skills-and-workflows-54pb)). **That's outdated.** Use the official numbers.
- `@[label](path)` inlines the target file. A plain `@filename` only rewrites the path and doesn't inline anything.

## 3. Customization layout (`.agents/` and `~/.gemini/config/`)

The [customization discovery](https://antigravity.google/docs/customization-discovery/) table, for paths inside `.agents/` (workspace) or `~/.gemini/config/` (global):

| Thing | Path |
|---|---|
| Rules | `rules/*.md`, `AGENTS.md`, `GEMINI.md` |
| Skills | `skills/<name>/SKILL.md` (or `skills/<package>/<version>/SKILL.md`) |
| Custom agents | `agents/<name>.md` or `agents/<name>/agent.md` |
| Plugins | `plugins/<plugin-folder>/` |
| Hooks | `hooks.json` |
| MCP | `mcp_config.json` |

- Global skills are also read from **`~/.agents/skills/`**, at lower priority than `~/.gemini/config/skills/`. The CLI additionally reads `~/.gemini/antigravity-cli/skills/` and `~/.gemini/skills/`.
- `.agent/`, `_agents/` and `_agent/` are still recognised as legacy names. Use `.agents/` for new work.
- **Workflows are deprecated.** The page says to "replace deprecated workflows with skills". Older guides that tell you to put slash-command workflows in `.agents/workflows/` ([Google codelab](https://codelabs.developers.google.com/autonomous-ai-developer-pipelines-antigravity)) describe the old model. A skill without `disable-slash-command: true` already shows up as a `/` command ([skills docs](https://antigravity.google/docs/skills.md)).
- This user's `~/.gemini/config/skills.json` adds `~/.claude/skills` as a skill root. Antigravity has no native `.claude/` support, so that's a user-level setting. If `~/.claude/skills` holds symlinks into `~/.agents/skills`, the same skill gets listed twice (see cross-tool-sync.md).

## 4. Skills

From the [skills docs](https://antigravity.google/docs/skills.md):

- Frontmatter: `name`, `description`, and `disable-slash-command`.
- Progressive disclosure: the agent sees every skill's name and description on every turn, and the body loads when the skill activates.
- Limits:
  - Preloaded body: 24 KB.
  - Per-read file ceiling: 800 lines or 45 KiB.
  - **The 20,000-token customization budget is shared with subagents, workflows and MCP tools.**
  - Recommended bounds: name ≤64 characters, description ≤1,024 characters, body under 500 lines.
- Best practices:
  - Give each skill one job.
  - Write specific descriptions that include negative triggers ("Don't use for…").
  - Have scripts run `--help` before reading their source.
- Google codelab on writing skills: [codelabs](https://codelabs.developers.google.com/getting-started-with-antigravity-skills).

## 5. MCP

From the [MCP docs](https://antigravity.google/docs/mcp.md):

- **Files:** global `~/.gemini/config/mcp_config.json` and workspace `<ws>/.agents/mcp_config.json`. The root key is `mcpServers`. Each server uses either `command`/`args`/`env` (stdio) or `serverUrl`/`headers` (Streamable HTTP).
- **Note the key name:** it's `serverUrl`, not Claude's `url`/`type`. Hand-copied Claude JSON will fail.
- **Tools are lazy-loaded by default.** The `eager` flag sends a tool's full schema on every turn, so keep it for core tools only.
- **Filtering and permissions:** `enabledTools` (allowlist), `disabledTools` (denylist), and `disabled` (turn a server off without deleting it). Permissions use `mcp(server/tool)`, `mcp(server/*)` or `mcp(*)`. Unconfigured tools default to Ask.
- **OAuth:** automatic OAuth 2.1 PKCE, via CIMD or DCR. Tokens are stored in `~/.gemini/antigravity/mcp_oauth_tokens.json`.
- **Timeouts:** 5 minutes to connect and list tools, 3 minutes per tool call. `timeoutSeconds` overrides both, and `-1` disables them.
- **Secrets:** put them in `env`/`headers` from environment variables, not inline. This user's inventory flags an inline GitHub token in `mcp_config.json`.

## 6. Known best practices (CLI)

From the [official CLI best practices](https://antigravity.google/docs/cli/best-practices):

- Give the agent a verification loop (tests, a build command, a formatter).
- Explore, then plan, then execute.
- Keep a root `AGENTS.md` or `GEMINI.md` with directory standards, test commands and deprecations.
- Use `@` to add files as context.
- Set permissions with `toolPermission` in `~/.gemini/antigravity-cli/settings.json`. Options are `request-review` (default), `proceed-in-sandbox` and `strict`.
- Manage sessions with Esc, `/rewind`, `/compact`, `/fork` and `/resume`.
- Use `agy -p` for one-shot scripted runs.
- Fan out to parallel subagents for big sweeps.

## 7. Recommendations for this user

1. Don't create a separate GEMINI.md. Antigravity reads `AGENTS.md` natively and rules are cumulative, so a thin `GEMINI.md` only adds tokens. Keep one only for genuinely Gemini-specific lines.
2. Make the global rules file `~/.gemini/AGENTS.md`, symlinked to the canonical global AGENTS.md. Every surface reads that path.
3. Put repo skills in `.agents/skills/` and global skills in `~/.agents/skills/`. Then take `~/.claude/skills` out of `skills.json` if Claude's folder becomes symlinks into `~/.agents/skills`.
4. Convert any leftover `.agents/workflows/` or `.agent/workflows/` files into skills.
5. Move the inline token in `mcp_config.json` to an env var. The `mempalace` MCP probably duplicates the vault (see memory-and-mcp.md).
6. Watch the shared 20k-token customization budget. Many always-on rules plus eager MCP tools plus lots of skill descriptions compete for it.
