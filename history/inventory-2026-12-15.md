# Inventory of the global setup, 2026-12-15

This is a snapshot taken right after that day's cleanup. Secrets are left out: where a config holds a key or token, this file says "inline secret present" and nothing more.

## Claude Code

- **Rules:** `~/.claude/CLAUDE.md` (21 lines): working preferences (Pro plan quota, ask only when the decision is the user's, verify before claiming done) and the vault `hot.md` checkpoint rule. It imports `@RTK.md` (output-compression notes). The backup of the old 45-line version is `~/.claude/CLAUDE.md.bak-2026-12-15`.
- **Settings** (`~/.claude/settings.json`):
  - Model `opus` with `effortLevel` medium.
  - `autoCompactWindow` 400000, set both globally and per model in `modelSettings`.
  - Env `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE`. `enableWorkflows` true and `skipDangerousModePermissionPrompt` true.
  - `autoMode` soft-deny and environment entries that are specific to live-presenter (see what-didnt #8).
  - No global allow or deny permission lists.
- **Hooks:**
  - PreToolUse `Bash` → `python3 ~/.claude/hooks/pre_tool_guard.py` (blocks `rm -rf` on root, home or `.`, force-push, `reset --hard`, `DROP DATABASE/TABLE`)
  - PreToolUse `Bash|Read` → `rtk hook claude` (RTK 1.3.0 output compression)
  - Stop → `python3 ~/.claude/hooks/notify_done.py` (macOS notification)
  - On disk but not wired: `~/.claude/hooks/session-end.sh` (old claude-flow `hot.md` writer)
- **Plugins:** typescript-lsp, rust-analyzer-lsp and swift-lsp (`claude-plugins-official`). ralph-loop was removed on 2026-12-15, which is the only difference between `~/skills-archive-2026-12-15/claude-settings.json.bak` and the current settings. Marketplaces on disk: `anthropic-agent-skills`, `claude-plugins-official`.
- **MCP servers (user scope, `~/.claude.json`):** `xcode` (xcrun), `deepwiki` (http), `context7` (npx), `devin` (http). Project-scoped: `blender` (home folder) and `github` (an Antigravity scratch project). claude.ai connectors also show up in sessions; several only expose `authenticate`.
- **Skills:** none user-installed. `~/.claude/skills/synced/` is the claude.ai account-synced folder, managed by the app. Earlier third-party skill folders are in `~/.claude/skills-removed-backup/`.
- **Memory:** `~/.claude/projects/-Users-robmcarlson/memory/` holds MEMORY.md plus user_profile, feedback_style, project_context, vault_system, external_references and no-global-skills. vault_system and project_context are stale (old vault path).

## Codex

- **Rules:** `~/.codex/AGENTS.md` (2.6 KB, last changed 2026-10-20). This is still the old "Autonomous Multi-Agent Operating System Constitution" with Ruflo, hindsight, wiki-ingest and the ios-simulator skill path, several of which no longer exist. **Not yet cleaned up.**
- **Config** (`~/.codex/config.toml`): model `gpt-6.2-sol`, reasoning medium. Holds 41 `[projects."…"]` trust entries.
  - **Plugins on:** codex-app-tools, browser, unified-computer-use, visualize, computer-use, documents, pdf, spreadsheets, presentations, template-creator, typescript-lsp.
  - **Plugins off:** document-skills (turned off on 2026-12-15, the only change from `~/skills-archive-2026-12-15/codex-config.toml.bak`).
  - **MCP servers:** node_repl (ChatGPT app), blender (uvx), XcodeBuildMCP (npx), walletmcppass (url), xcode (xcrun, four tools set to approve), deepwiki (url), context7 (npx).
- **Rules file:** `~/.codex/rules/default.rules` (40 lines).
- **Skills:** none user-installed now. Archived: ios-simulator-skill, iphone-app-debugger.

## Antigravity (Gemini, `agy`)

- **Rules:** no global `GEMINI.md`. Projects use `AGENTS.md` plus a thin `GEMINI.md`.
- **Config** (`~/.gemini/config/config.json`):
  - **Plugins:** gcalendar, gdocs, gdrive, gmail, gsheets, gslides (installed 2026-11-29 to 12-01), plus swarm.
  - **Sidecars:** file-drop-processor, morning-brief, todo-concierge, weekly-dissertation-scout and weekly-finance-audit are on. dissertation-research is off.
- **MCP** (`~/.gemini/config/mcp_config.json`): `mempalace` (python module) and `github-mcp-server` (Docker; **inline secret present**, so move it to an env var).
- **Skill roots** (`~/.gemini/config/skills.json`): `~/.gemini/config/skills`, `~/.agents/skills` and `~/.claude/skills`. It reads the other tools' folders.

## Devin

- No global rules file found on disk. It is used through the `devin` MCP server in Claude and the Devin CLI per repo.
- Per repo, it reads `AGENTS.md` (`devin rules list`) and skills from `.agents/skills`. It also imports `.claude/` agents and skills. Some repos keep `.devin/playbooks/*.md`.
- Billing per the vault: Devin Max at $200/mo, with a cancellation reminder before about 2027-01-06 (`Finance/2026-12-13-weekly-audit.md`).

## Hermes (background agent)

- **Config** (`~/.hermes/config.yaml`): custom provider `deepseek` (OpenAI-compatible endpoint, key read from an env var), default model `deepseek-flash`, `agent.max_turns: 30`. Persona is in `~/.hermes/SOUL.md`.
- **Cron jobs** (`~/.hermes/cron/jobs.json`), all enabled with last status `ok` on 2026-12-15:
  - Claude Code Session Ingestion: every 30 minutes
  - Claude Session Summarizer: `0,30 * * * *`
  - Pattern Discovery Engine: `0 */2 * * *`
  - Daily Wiki Distill (DeepSeek Flash): every 30 minutes
- **Scripts:** `~/.hermes/scripts/` holds session_ingest, summarizer, pattern_discovery, skill_generator and vault_digest_input.
- **Skills:** 55 folders in `~/.hermes/skills/` (Hermes's own, untouched by the cleanup) and 13 in `~/.hermes/hermes-agent/skills/staging/`, none of them promoted.
- **Outputs:** `~/Documents/Obsidian-Vault/wiki/` (index, about-me, projects, tools-and-workflows, workout-app, `projects/*`, `palace-map/*`) and `patterns/*.md` candidates.

## Shared memory

- **Obsidian vault** `~/Documents/Obsidian-Vault` (iCloud): `hot.md` (prepend-only, 320 lines against a 200-line cap), `wiki/`, `sessions/`, `hindsight/`, `patterns/`, and its own `AGENTS.md` for vault agents.
- **MemPalace:** `~/.mempalace` (ChromaDB, about 38.6K drawers in 9 wings per `wiki/palace-map/index.md`). The Claude plugin was removed. Antigravity MCP still points at it.

## Archived global skills (`~/skills-archive-2026-12-15/`)

The archive is 75 MB and restorable. Folders: `agents/` (the shared `~/.agents/skills`, 31), `claude/` (6), `codex/` (2), `gemini/` (14 symlinks), `gemini-disabled/` (259 symlinks, 230 broken).

**Shared `~/.agents/skills` (also used by Antigravity and Codex):**
- academic-research-skills: academic paper writing, review and pipeline bundle (ARS)
- babysit: keep a PR merge-ready (comments, conflicts, CI) in a loop
- create-hook / create-rule / create-skill / create-subagent: author hooks, rules, skills and subagents. These are Cursor-origin skills with "Cursor" text replaced by "Codex".
- deep-design-planner: deep visual design research for premium UI layouts
- deep-research: multi-source research with citations and a structured report
- dissertation-research-scout: weekly dissertation literature sweep
- docx / pdf / pptx / xlsx: Office and PDF file handling
- frontend-design: guidance on distinctive visual design for new UI
- frontend-slides: animation-rich HTML presentations
- hermes-skill-creator: mine sessions for recurring workflows and generate skills
- mcp-builder: guide for building MCP servers
- mempalace: install and operate the MemPalace memory store
- migrate-to-skills: convert Cursor rules and commands to skills
- neuron-feature-builder: add features to the Neuron study app without re-explaining it
- paper-orchestra: multi-agent research paper writing pipeline
- playwright-skill: Playwright E2E patterns
- security-audit: security guidance and vulnerability review
- shell: run a literal `/shell` command
- skill-creator: create, edit and benchmark skills
- smart-explore: tree-sitter AST code search to avoid reading whole files
- split-to-prs: split work into small PRs
- sports-gm-simulator: NBA GM sim domain knowledge (CBA, caps)
- statusline: configure a CLI status line
- update-cli-config / update-cursor-settings: edit CLI and editor settings

**Claude-only (`~/.claude/skills`):** deep-design-planner, dissertation-research-scout, hermes-skill-creator, neuron-feature-builder, sports-gm-simulator, plus a frontend-design symlink.

**Codex-only:**
- ios-simulator-skill: 29 scripts for iOS simulator build, test and automation
- iphone-app-debugger: explore and debug an iPhone app in the simulator

**Antigravity enabled (symlinks):** deep-research, docx, frontend-design, frontend-slides, mcp-builder, mempalace, mempalace-recall, paper-orchestra, pdf, playwright-skill, pptx, skill-creator, smart-explore, xlsx.

**Antigravity disabled (259 symlinks)** into `~/.agents/skills` and Claude plugin marketplaces. The largest groups were Remotion (12), SEO (8), LinkedIn (7), planning (6), competitor (5) and claude-* (5). Examples: ad-creative, apollo-lead-finder, brand-voice-extractor, build-mcp-server, canvas-design, claude-md-improver, claude-automation-recommender, doc-coauthoring, session-report, theme-factory, web-artifacts-builder. Most were marketing and sales packs unrelated to coding.

Removed earlier the same day (folders in `~/.claude/skills-removed-backup/`): academic-research-skills (academic-paper, academic-paper-reviewer, academic-pipeline, deep-research) and playwright-skill. Also removed: the superpowers and codex plugins, and the thedotmack, superpowers-dev, mempalace, remotion and openai-codex marketplaces.
