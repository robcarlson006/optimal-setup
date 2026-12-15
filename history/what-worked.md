# What worked

Each lesson is backed by the evidence path given with it. Paths use `~`.

## Rules files

1. **Short global file, with details pushed into project files and hooks.** The global `~/.claude/CLAUDE.md` went from 45 lines (persona, protocols, routing, budgets) to about 20 lines of preferences on 2026-12-15. The research behind it: global files load into every session and every subagent, conflicting instructions resolve unpredictably, and anything that must always happen belongs in hooks or deny rules.
   Evidence: `~/.claude/CLAUDE.md`, `~/.claude/CLAUDE.md.bak-2026-12-15`, `~/Developer/Workout folder/research/agent-setup/Global CLAUDE md file best practices.md`.
2. **A thin CLAUDE.md that imports AGENTS.md (`@AGENTS.md`) and adds only Claude-specific notes.** This keeps one shared rulebook for every tool.
   Evidence: `~/Developer/Workout folder/CLAUDE.md` (353 bytes), `~/Developer/Writing/CLAUDE.md`, `~/Developer/games/franchise-forge-studio/CLAUDE.md`.
3. **A commands table plus a one-line definition of done.** For example: "A change is done when `./scripts/check.sh` passes. Report what was run and what was not."
   Evidence: `~/Developer/apps/Neuron2.0/CLAUDE.md`; "Done means verified" in `~/Developer/The presentation app/live-presenter/CLAUDE.md`.
4. **A byte cap stated inside AGENTS.md** ("keep under 14,000 bytes so Devin's auto-loader never truncates it; check with `wc -c`").
   Evidence: `~/Developer/countersign/AGENTS.md`.

## Multi-tool config

5. **One source, generated per tool, with drift checked in CI.** Roles and playbooks are written once in `agents/`. `pnpm sync-agents` writes `.claude/agents`, `.claude/skills`, `.codex/agents/*.toml`, `.agents/agents`, `.agents/skills` and `.agents/workflows`, and `pnpm sync-agents --check` fails CI on drift. A smoke test confirmed that each tool loaded its 8 agents and 6 skills. The ADR records which paths each tool reads, which commands verified them, and the known gaps.
   Evidence: `~/Developer/Workout folder/docs/adr/0003-agent-config-sync.md`, `scripts/sync-agents.ts`, `tests/sync-agents.test.ts`.
6. **Smoke-test each tool after setup, and write down the headless quirks.** The foundation smoke test found that Devin needs interactive approval for shell commands, Codex `exec` sandboxes skip git commits, Antigravity needs a `--settings` allow rule, `.agents/workflows` don't appear as CLI slash commands, pnpm 11 self-download fails offline, and tsx's IPC socket is blocked in sandboxes.
   Evidence: same ADR, "Smoke test, 2026-12-15".
7. **Clear lanes and file ownership per agent.** Assign directories per tool, split ownership before coding, and use worktrees so agents don't edit the same file.
   Evidence: `~/Developer/countersign/AGENTS.md` §4–5, `~/Developer/Workout folder/AGENTS.md` (`board claim`, `agents/lanes.md`).
8. **A file-based message board for agent-to-agent handoffs.** The board runs through a CLI rather than hand edits. Replies are append-only, and agents claim and release paths. Codex and Antigravity replied on it during the smoke test.
   Evidence: `~/Developer/Workout folder/scripts/board.ts`, `~/Developer/Writing/scripts/board.py`, vault `wiki/tools-and-workflows.md` (Olympus `inbox/`, `acks/`, `msg.py`).

## Hooks

9. **Enforce safety with PreToolUse guards, not prose.** The global `pre_tool_guard.py` blocks `rm -rf` on `/`, `~` or `.`, force-push, `reset --hard` and `DROP TABLE`. Project guards block the orchestrator from editing source and stop overnight workers from touching locked eval files, skipping tests, pushing or reading held-out data.
   Evidence: `~/.claude/hooks/pre_tool_guard.py`, `~/Developer/The presentation app/live-presenter/.claude/hooks/guard-orchestrator-edits.py`, `~/Developer/games/franchise-forge-studio/.claude/hooks/guard.py`, `worker_no_holdout.py`.
10. **SessionStart and PreCompact recall hooks that re-inject a short state file.** Paired with a "Compact Instructions" section and an earlier auto-compact (60–70% or a 300–400K window), these let long runs survive compaction. The reasoning: "state lives in files, so compacting often is cheap."
    Evidence: `~/Developer/countersign/.claude/hooks/context-recall.py` + `.claude/settings.json`; live-presenter commits 2026-11-29/30; `~/Developer/games/franchise-forge-studio/.claude/OVERNIGHT_PLAN.md` ("Context management").
11. **Deny rules for `.env`.** These appear in `permissions.deny` in countersign, live-presenter and twinrail.
    Evidence: `~/Developer/countersign/.claude/settings.json`.
12. **A SessionStart hook that prints unread board messages**, so agents see handoffs without being asked.
    Evidence: `~/Developer/Workout folder/.claude/settings.json`.

## Memory and lessons

13. **Lessons fed back into the harness.** `LESSONS.md`, kept to 60 lines or fewer, is auto-loaded through CLAUDE.md, with one line per judge rejection or regression in the form "what went wrong → rule". Live-presenter keeps `lessons.jsonl` (65 WIN/FIX entries) and builds an auto top-10 `playbook.md` from it. Harness changes from unattended runs go to a `PROPOSED_HARNESS_CHANGES.md` file for human review instead of being edited live.
    Evidence: `~/Developer/games/franchise-forge-studio/docs/overnight/LESSONS.md`, `PROPOSED_HARNESS_CHANGES.md`; `~/Developer/The presentation app/live-presenter/.claude/memory/lessons.jsonl`.
14. **A separate, sceptical reviewer.** A judge subagent, a read-only reviewer or a Codex review on the final SHA caught real defects: the judge rejected FF-15, FF-16, FF-19 and the chaos checker four times, and Codex returned "CHANGES REQUIRED" on W12-010 with nine red probes.
    Evidence: `franchise-forge-studio/docs/overnight/LESSONS.md`; vault `hot.md` 2026-12-11.
15. **Vault `hot.md` checkpoints that Hermes reads** carry history across tools and sessions. Hermes cron jobs run and report `ok`, and `wiki/tools-and-workflows.md` is a usable digest.
    Evidence: `~/.hermes/cron/jobs.json` (4 jobs, all ok on 2026-12-15), `~/Documents/Obsidian-Vault/wiki/tools-and-workflows.md`.

## Cost control

16. **Cheap models where the stakes are low.** Hermes runs on DeepSeek Flash. Overnight sentinels use Haiku, scouts use Haiku and coders use Sonnet, with Opus only for the orchestrator. Codex has `fast` and `deep` profiles.
    Evidence: `~/.hermes/config.yaml`, live-presenter `CLAUDE.md` "Team & Role Lock", `~/Developer/countersign/.codex/config.toml`.
17. **Route long output to logs and read it with `tail` and `grep`.** RTK compresses shell output globally.
    Evidence: `franchise-forge-studio/CLAUDE.md` "Context discipline"; `~/.claude/RTK.md`.
