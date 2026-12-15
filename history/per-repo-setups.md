# Per-repo agent setups (as of 2026-12-15)

Sizes are bytes / lines. The date is when the rules file was first committed. **Reuse** marks a pattern to copy and **Avoid** marks a problem. The repos are under `~/Developer/`.

## Mature multi-agent repos (newest first)

**Workout folder** (the "foundation" repo, 2026-12-15). Targets Claude, Codex, Devin and Antigravity.
- **Files:** CLAUDE.md 353 B (`@AGENTS.md` + notes), GEMINI.md 557 B (pointer), AGENTS.md 7.4 KB / 92 lines.
- **Generated config:** `.claude/agents` + `skills`, `.codex/agents/*.toml`, `.agents/agents|skills|workflows`. All of it comes from `agents/roles` and `agents/playbooks` via `pnpm sync-agents`, with `--check` in CI.
- **Coordination:** a SessionStart hook prints unread board messages, and the allow list covers only the repo's own pnpm scripts. ADR 0003 records each tool's load paths and the smoke-test results.
- **Reuse:** this is the best model found.
- **Avoid:** AGENTS.md is long-ish because it holds domain safety rules. Devin also picks up the `.claude` copies.

**Writing** (2026-12-15). Targets Claude, Codex, Devin and Antigravity.
- **Files:** thin CLAUDE.md, with AGENTS.md and GEMINI.md identical (4.5 KB).
- **Config:** a `context-recall.py` SessionStart/PreCompact hook that also injects up to 5 unread `.board/` messages. Slash commands `/lint-prose`, `/voice-pass` and `/board`. Codex agents fact-checker and prose-editor, plus Devin playbooks.
- **Reuse:** the board-in-recall-hook pattern.
- **Avoid:** GEMINI.md as a full copy instead of a pointer.

**twinrail-pos** (2026-12-07) and **AI Investment Challange** (2026-12-07). Both are clones of the alfrd kit for Claude, Codex and Devin.
- **Config:** CLAUDE.md under 2 KB, AGENTS.md 4–5 KB, `.claude/agents`, `/kickoff`, `/devin-dispatch`, a compliance or audit command, `context-recall.py`, `.codex/config.toml` with a `compact_prompt`, and `.devin/playbooks`.
- **Reuse:** the per-tool `compact_prompt` and recall hook.
- **Avoid:** the `.env*` deny rule also blocked editing `.env.example`, and an agent got around it with a bash heredoc (vault `wiki/tools-and-workflows.md`).

**countersign** (2026-12-04, pivoted 2026-12-06). Targets Antigravity (orchestrator only), Devin, Claude and Codex.
- **Files:** AGENTS.md 6.4 KB with a stated 14,000-byte cap, plus a lane and budget table.
- **Config:** `.claudeignore`, `.env` deny rules, `CLAUDE_AUTOCOMPACT_PCT_OVERRIDE=60`, `CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS=1`, `scripts/verify-setup.py` to check config integrity, and `scripts/worktree.sh`.
- **Reuse:** the byte cap, the setup verifier and directory ownership.
- **Avoid:** budget and model routing prose inside rules files goes stale quickly.

**alfrd-hackathon**, **alfrd-practice** (2026-12-04) and **alfrd-live-pitch** (2026-12-05). The hackathon starter kit and its byte-identical practice copy, plus a pitch repo bootstrapped from nvda-live-pitch.
- **Avoid:** copying whole repos to "practice" doubles the configs to maintain.

**The presentation app/live-presenter** (2026-11-29 to 12-04). Targets Claude and Codex.
- **Roles:** an Opus orchestrator that a guard hook blocks from editing `crates/`, `web/` and tests, with an `override: code directly` escape. Sonnet coders, a Haiku scout and a read-only reviewer.
- **Hooks:** SessionStart recall; a checkpoint on Stop, PreCompact and SubagentStop; a `selftest.py` for the hooks.
- **Memory:** `.claude/memory/state.md` (hot), plus `lessons.jsonl` (65 entries) → auto top-10 `playbook.md`.
- **Config:** a Compact Instructions section, `.claude/rules/` per area, and Codex `hooks.json` with a `compact_prompt`.
- **Reuse:** the guarded orchestrator, the lessons pipeline and the hook self-test.
- **Avoid:** Codex hooks use absolute home paths, and the global settings carry this repo's autoMode rules.

**games/franchise-forge-studio** (2026-11-18 to 11-22). Claude-focused; its AGENTS.md was written for Codex.
- **Harness:** an overnight `/goal` harness. OVERNIGHT_PLAN.md, a worker/judge/haiku-sentinel team, `guard.py` and `worker_no_holdout.py` PreToolUse hooks, a `session_context.py` SessionStart hook, locked eval files, and `LESSONS.md` imported into CLAUDE.md.
- **Change control:** PROPOSED_HARNESS_CHANGES.md for human review.
- **Reuse:** the lessons loop, the sceptical judge and "state lives in files".
- **Avoid:** an over-broad guard regex, a shared CARGO_TARGET_DIR, leftover `.claude/worktrees/`, and "ignore the Codex lines in AGENTS.md".

## Single-tool or older repos

| Repo | Files (size) | Tools | Note |
|---|---|---|---|
| apps/Neuron2.0 | CLAUDE.md = AGENTS.md (3.9 KB, identical) | Claude, Codex | **Reuse:** commands table, "done = check.sh passes, report what ran". **Avoid:** the duplicate file. |
| apps/arova | CLAUDE.md 12.6 KB, AGENTS.md 12 KB, `.claude/rules/` | Claude, Codex | **Avoid:** the AGENTS.md was made by find-and-replace (`.Codex/rules`), the two files disagree on an ADR, and a giant status paragraph sits in the rules. |
| apple/Workout app, apple/workout-app | CLAUDE.md about 8.3 KB each (they differ), AGENTS.md 7.9 KB | Claude, Codex | **Avoid:** two copies of the repo with drifted rules. |
| The presentation app/nvda-live-pitch, apps/nvda-live-pitch, school/nvidia-stock-pitch | CLAUDE.md 6.7 KB / 102 lines (same in all 3) | Claude (+Codex) | **Avoid:** three copies of the repo. The loop harness itself is documented in the vault wiki. |
| Make Studying Fun | CLAUDE.md 1.9 KB, AGENTS.md 3.5 KB | Claude, Codex | Small and fine. |
| apple/pantry-tracker, apple/iPhone Food tracking app | CLAUDE.md 2.4 KB, `.cursor/`, `.claude/rules` and `skills` | Claude, Cursor | July-era "Project Identity / Behavioral Rules" template. The two are duplicates. |
| apple/calorie-tracking-app, apple/The calorie tracking app | CLAUDE.md 3.9 KB, `.agents/`, `.claude/skills` | Claude, Codex | The two are duplicates. |
| apps/my-dashboard, apps/My dashboard | CLAUDE.md 3.5 KB | Claude | **Avoid:** project rules that restate the global Hermes, hot.md and hindsight protocol. The two are duplicates. |
| apps/monarch-financial (+3 copies) | CLAUDE.md 0.6–2.2 KB | Claude | Four copies of one app. |
| apple/budget-app-ios, iphone-alarm-app (+copy), personal-os-ios | CLAUDE.md 1.9–4.8 KB | Claude | Early single-tool files. |
| apps/CodeWhale, sandbox/codewhale | AGENTS.md 5.2 KB | Codex | The earliest file found (2026-01-20). Duplicated. |
| apps/daymark, fantasy-basketball-draft-intelligence, stirling-basketball-fundraiser | AGENTS.md 1–6.7 KB | Codex | Codex-only era. daymark's file (1 KB) is a good short example. |
| apps/fantasy-basketball-ai-gm, apps/video-editing (+copy), sandbox/wood-designs (+copy) | CLAUDE.md about 2 KB | Claude | Small. |
| school/my-own-investment-fund | CLAUDE.md about AGENTS.md (2.8 KB) | Claude, Codex | Near-duplicate pair. |
| smif/econ-officer-research-workspace, smif/the-smif/09_Daily_Briefing | AGENTS.md 0.7 KB, CLAUDE.md 0.75 KB | Codex, Claude | Minimal. |
| apps/claude-make-me-money | `.claude/` only | Claude | No rules file. |
| sandbox/antigravity/goofy-lavoisier | `.agents/` only | Antigravity | Scratch project. |
| _archive/* (neuron copies, Desktop duplicates, mempalace-backup, chatgpt-exports) | up to 9.5 KB | mixed | Archived duplicates. Ignore them. |
