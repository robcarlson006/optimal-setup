# Survey: "dotfiles for AI agents" and starter/bootstrap repos

Researched 2026-12-15. Star counts are from the date of fetching and are small for most personal repos. Small repos are included for their **patterns**, not their popularity.

## A. Personal multi-agent dotfiles (one source → many tools)

### 1. [cypher0n3/dotagents](https://github.com/cypher0n3/dotagents): ~3 stars
- **Structure:**
  - `skills/` (22, each with a SKILL.md)
  - `agent_sources/`, one file per subagent, used to generate per-tool agents into an uncommitted `generated/`
  - `scripts/` (bash and PowerShell installers), `.ci_scripts/` (validators and tests), `docs/`, `justfile`
  - root `AGENTS.md` and `AGENTS.override.md`
- **Install:** `just install` symlinks into `~/.claude`, `~/.codex`, `~/.cursor`, `~/.gemini/config/skills` and `~/.gemini/GEMINI.md`, `~/.grok`, `~/.copilot` and `~/.pi`. For **Hermes** it registers the clone's `skills/` in `skills.external_dirs` instead of symlinking.
- **Good:** canonical home is `~/.agents`. It has CI validation of skills, generates agents from a single source, and integrates with Hermes. Of the repos here, it's the closest to this user's tool mix.
- **Bad:**
  - Heavily opinionated (spec-first, `just`).
  - Moving or deleting the clone breaks every link.
  - Hermes can edit skills in the clone.
  - The installer is complex to audit.

### 2. [faruzzy/ai-dotfiles](https://github.com/faruzzy/ai-dotfiles): 0 stars
- **Structure:**
  - `global/AGENTS.md` and `skills/<name>/`
  - `claude/settings.json`, `codex/config.base.toml` + `.rules`, `agy/settings.base.json`
  - `mcp/servers.txt`
  - `VENDORED.md` (pinned upstream commits), `LICENSES/`, `install.sh`
- **Install:** `./install.sh --dry-run` first. One AGENTS.md is symlinked to `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md` and `~/.gemini/config/AGENTS.md`. Codex and agy config is **merged** into app-owned files rather than symlinked. MCP is registered through `claude/codex/agy mcp add` and skipped if already present.
- **Good:**
  - Exactly this user's Claude + Codex + agy trio.
  - Merging (not replacing) tool-owned configs that hold machine state.
  - Records vendored skill provenance.
  - Warns that `npx skills add -g` → `~/.agents/skills` causes duplicate listings in Codex.
- **Bad:**
  - No Devin.
  - The `~/.gemini/config/AGENTS.md` path isn't read by the Antigravity IDE ([rules docs](https://antigravity.google/docs/rules.md)).
  - Symlinking the whole AGENTS.md as CLAUDE.md leaves no room for Claude-only lines.

### 3. [pnwilly/dotfiles](https://github.com/pnwilly/dotfiles): 0 stars
- **Structure:**
  - `agents/doctrine/core.md` (always-on rules) and `agents/skills/`
  - `agents/fm/` (per-tool frontmatter for generated copies)
  - `agents/hooks/` (git hooks) and `agents/claude/hooks/`
  - `bin/new-worktree`
- **Install:** `install.sh` with `--dry-run` and `--uninstall`. It never overwrites files it didn't create and skips tools that aren't installed. Cursor gets a generated `.mdc` copy because of frontmatter. Git hooks are installed globally via `core.hooksPath` to strip AI attribution.
- **Good:** safe installer semantics (ownership tracking, uninstall). It openly flags its unverified assumption that tools follow symlinked skill dirs.
- **Bad:** needs GNU coreutils on macOS. `core.hooksPath` breaks the pre-commit framework. No MCP.

### 4. [lujoki/dotfiles](https://github.com/lujoki/dotfiles): pattern only, **404 when fetched**
- Search snippets describe a single `agents/AGENTS.md` linked into the global files of Claude, Codex, Gemini CLI, Zed, opencode and Cline. Possibly private or deleted now, so **unverified**.

### 5. [gabriel-rodin/dotfiles](https://github.com/gabriel-rodin/dotfiles): unverified details
- Per search snippets, one `install.sh` links into `~/.claude`, `~/.codex` and `~/.agents`, with skills linked into both Claude's and Codex's dirs. Not fetched.

### 6. [kristalynn-devv/dotfiles](https://github.com/kristalynn-devv/dotfiles): 0 stars
- **Structure:** `claude/` is "the single source of truth": `CLAUDE.md` (imports `@DB-ACCESS.md`, which is gitignored), `RULES-HISTORY.md` (rationale, not loaded), and `skills/` (pause/resume via `HANDOFF.md`, dispatch, advisor, llm-wiki). `cursor/` holds rules plus a `guard.sh` hook.
- **Install:** `sync.sh` symlinks. `install.sh` also installs plugins and an MCP server and merges `skillOverrides`.
- **Good:** keeps the *why* (`RULES-HISTORY.md`) out of the loaded context. Session handoff skills.
- **Bad:** Claude-centric. The search snippet's claim that it "generates AGENTS.md for Codex/Gemini" was **not confirmed** on the page.

### 7. [freekmurze/dotfiles](https://github.com/freekmurze/dotfiles)
- A traditional dotfiles repo with a `link-agent-skills` utility that links shared skills and AGENTS.md into Codex without touching Codex's built-in skills (per search snippet, **not fetched**). Good example of adding an AI layer to existing dotfiles instead of making a new repo.

### 8. [FerroxLabs/agents-md](https://github.com/FerroxLabs/agents-md)
- A single drop-in AGENTS.md (anti-sycophancy, no drive-by refactors, verification loops) with instructions to symlink CLAUDE.md and GEMINI.md to it.
- **Good:** short and tool-neutral.
- **Bad:** the symlink advice is dated. Claude now reads AGENTS.md directly, and symlinked duplicates double-load in Devin.

## B. Multi-agent libraries and bootstrappers

### 9. [obra/superpowers](https://github.com/obra/superpowers)
- **Structure:** `skills/` (brainstorm → plan → TDD → review workflow), plus per-harness manifests in `.claude-plugin/`, `.codex-plugin/`, `.cursor-plugin/`, `.antigravity-plugin/` and `.opencode/`. `hooks/` holds the session-start bootstrap.
- **Install:**

  | Tool | Command |
  |---|---|
  | Claude | `/plugin install superpowers@claude-plugins-official` |
  | Codex | plugin marketplace |
  | Gemini | `gemini extensions install …` |
  | Antigravity | `agy plugin install https://github.com/obra/superpowers` |

- **Good:** the best example of **one skill set shipped natively to every harness** via each tool's plugin system.
- **Bad:** the session-start hook injects a full skill every session (a token cost). Its mandated process is heavy for small tasks, and the README admits higher token burn ([DeepWiki](https://deepwiki.com/search/a5d7b859-e8cf-42c8-abe1-19bb6126d4b9)). Poor fit for a quota-limited Pro plan.

### 10. [vercel-labs/skills](https://github.com/vercel-labs/skills)
- **What:** `npx skills add <repo>` installs third-party skills for detected agents. Symlink mode keeps one copy in `.agents/skills/` and links the others. `skills-lock.json` tracks installs, and `npx skills update` refreshes them ([DeepWiki](https://deepwiki.com/search/480a72bc-33a0-45d5-b2c7-f913f6914cf7)).
- **Good:** a package manager for skills, with a lockfile.
- **Bad:** global installs into `~/.agents/skills` can show up twice next to tool-specific copies. Some reports say Claude didn't find skills in `~/.agents/skills` ([issue](https://github.com/vercel-labs/skills/issues/693)).

### 11. [github/spec-kit](https://github.com/github/spec-kit)
- **Structure:** `specify init --integration <agent>` writes `.specify/` (`memory/constitution.md`, templates for spec/plan/tasks/checklist, and scripts) plus that agent's files:

  | Agent | Files |
  |---|---|
  | Claude | `.claude/skills/speckit-*` |
  | Codex, Antigravity | `.agents/skills/` |
  | Devin | `.devin/skills/` |
  | Gemini | `.gemini/commands/*.toml` |

- **Good:** an official multi-agent bootstrapper with about 30 integrations ([integrations](https://github.github.com/spec-kit/reference/integrations.html)).
- **Bad:** one default integration per project. Adding more needs `--force`, and agents can see each other's commands ([DeepWiki](https://deepwiki.com/search/c85f2f21-3c39-4aca-9f66-750ed798e737)).

### 12. [bmad-code-org/BMAD-METHOD](https://github.com/bmad-code-org/BMAD-METHOD)
- **Structure:** skills are installed per tool (`.claude/skills/`, `.agents/skills/`, and the legacy `.agent/skills/` for Antigravity). `bmad setup` writes `_bmad/` (runtime config and scripts) and `_bmad-output/` (planning docs).
- **Good:** a full agile persona and workflow kit.
- **Bad:** needs `uv`, writes a lot of project files, and its skill scripts run with the tool's permissions. It's heavy for solo projects ([DeepWiki](https://deepwiki.com/search/aeb40fbd-1fd8-4797-a901-028a0883b160)).

### 13. [davila7/claude-code-templates](https://github.com/davila7/claude-code-templates)
- **Structure:** `cli-tool/` (the `src/` CLI, a `components/` catalog of agents, commands, MCPs, settings, hooks and skills, and `templates/`) plus the `docs/` website.
- **Good:** a big browsable catalog that installs à la carte.
- **Bad:** Claude-centric despite its "10+ tools" claim. Components vary in quality and include executable hooks, so review before installing ([DeepWiki](https://deepwiki.com/search/6d298768-675e-4885-80ea-ab676a3ef7de)).

### 14. [wshobson/agents](https://github.com/wshobson/agents)
- **Structure:** a `.claude-plugin/marketplace.json` listing about 80 single-purpose plugins, each with `agents/`, `commands/` and `skills/` (185 agents, 153 skills, 100 commands in total).
- **Good:** granular plugins, so you load only what you install. Its context-cost-aware design is worth copying.
- **Bad:** Claude Code only. Plugin counts are inconsistent between the README and CLAUDE.md ([DeepWiki](https://deepwiki.com/search/5a64d08a-050c-4f5c-bb5d-bb1d16ac0f61)).

### 15. [trailofbits/claude-code-config](https://github.com/trailofbits/claude-code-config)
- **Structure:** `settings.json` (deny rules for sensitive files, hooks, statusline), `claude-md-template.md`, `hooks/` (blocks `rm -rf` and direct pushes to main, plus an audit log), `commands/`, and a `/trailofbits:config` installer that detects existing config.
- **Good:** security-minded defaults. It's explicit that hooks are guardrails, not a security boundary. It recommends only Context7 and Exa as global MCP servers, and warns against auto-enabling repo `.mcp.json` ([DeepWiki](https://deepwiki.com/search/4bc6b221-8978-456e-85ac-ba42fe7b660c)).
- **Bad:** Claude only.

### 16–17. Generators: [intellectronica/ruler](https://github.com/intellectronica/ruler) and [dyoshikawa/rulesync](https://github.com/dyoshikawa/rulesync)
- Covered in cross-tool-sync.md.
- Ruler: `.ruler/` source, about 3k stars, no Devin, legacy Antigravity paths.
- rulesync: `.rulesync/` source, about 1.7k stars, about 82 targets including Devin and Hermes.

## C. Patterns worth stealing (and ones to avoid)

**Steal:**

- **A canonical `~/.agents/` home + symlinks** (dotagents, ai-dotfiles). It lines up with the paths Codex, agy and Devin read natively.
- **An idempotent installer** with `--dry-run`, ownership tracking and `--uninstall` (pnwilly), plus backups (ai-dotfiles).
- **Merging into tool-owned configs** instead of symlinking them (ai-dotfiles). `config.toml` and `~/.gemini/config/config.json` hold machine state such as trust entries and plugin installs.
- **Registering MCP via each tool's `mcp add`** from one manifest (ai-dotfiles).
- **`VENDORED.md` provenance** for third-party skills (ai-dotfiles).
- **Keeping rationale outside loaded context** (`RULES-HISTORY.md`, kristalynn). This repo's `history/` does the same.
- **Shipping to each harness through its native plugin system** (superpowers), for when a skill set grows big enough to version.
- **Skill CI validation** (dotagents) for frontmatter, name/folder match, and description length (Antigravity caps it at 1,024).

**Avoid:**

- Symlinking CLAUDE.md → AGENTS.md in repos (now redundant for Claude, and double-loads in Devin).
- Legacy `.agent/` paths (Ruler, BMAD) and Gemini CLI–era `.gemini/commands/`. Antigravity wants `.agents/`.
- Mega-libraries that inject a bootstrap every session (superpowers) on a quota-limited plan.
- Global `npx skills add -g` next to hand-linked skills, which lists them twice in Codex.
- Installers that overwrite `~/.codex/config.toml` or the agy config wholesale.
