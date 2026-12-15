# history/

This folder records which AI coding-agent setups have been tried on this Mac, what changed and what worked. Everything here comes from files on disk as of **2026-12-15**: repos under `~/Developer`, global config in `~/.claude`, `~/.codex`, `~/.gemini`, `~/.hermes`, the skills archive, the Obsidian vault (`~/Documents/Obsidian-Vault`) and Claude Code memory files. Nothing is guessed. Where a date comes from a file's modification time rather than a commit, the entry says so.

## How to read it

| File | Use it for |
|---|---|
| `timeline.md` | The order things happened in, with the evidence path for each change |
| `what-worked.md` | Patterns to keep, each with proof |
| `what-didnt.md` | Patterns to avoid, each with proof |
| `inventory-2026-12-15.md` | A snapshot of the global setup per tool (Claude Code, Codex, Antigravity, Devin, Hermes), secrets redacted |
| `per-repo-setups.md` | One entry per repo that has agent config, with a reuse or avoid verdict |

Paths are written with `~` for the home folder. No keys, tokens, emails or phone numbers appear in any file.

## Current state as of 2026-12-15

- **Global layer cut back hard on this day.** Every user-installed global skill (Claude, Codex, the shared `~/.agents/skills`, Antigravity) was moved to `~/skills-archive-2026-12-15/`. The skill-only plugins (ralph-loop, claude-api) were removed, Codex's document-skills plugin was turned off, and a memory note records that the user wants no global skills ("we are past skills"). Only app-managed built-in skills and the claude.ai-synced `skills/synced` folders remain.
- **Global CLAUDE.md is about 20 lines.** It went from 45 lines (the "Autonomous Multi-Agent Operating System Constitution" with persona, hindsight protocol and $240/mo routing) to a short list of preferences plus the vault checkpoint rule. The rewrite followed a research report on best practices.
- **Codex's global AGENTS.md has not been rewritten.** It still holds the old constitution (dated 2026-10-20) and points to paths that no longer exist.
- **Enforcement lives in hooks.** Global Claude hooks are a destructive-command guard, RTK output compression and a desktop notification on Stop. Repo-level hooks handle memory recall and checkpoints, plus guards in the overnight and orchestrator repos.
- **The newest project pattern is "one source, generated per tool".** In the foundation repo (`~/Developer/Workout folder`), `agents/` holds tool-neutral roles and playbooks. `pnpm sync-agents` generates Claude, Codex, Devin and Antigravity configs from them, and CI fails on drift. A file-based message board coordinates the agents.
- **Memory has three layers.** Vault `hot.md` checkpoints are read by Hermes. Hermes cron jobs ingest Claude sessions every 30 minutes and distil them into `wiki/`. Some repos also keep their own `.memory/state.md` or `.claude/memory/`. MemPalace (a ChromaDB store) still exists in `~/.mempalace` but its plugin was removed from Claude on 2026-12-15.
