# Multi-agent and long-running work

Use only when the work truly splits into independent lanes, or runs unattended for hours. It costs much more quota.

**Pull in (the proven pattern, from foundation / countersign / franchise-forge)**
- **One source for agent config:** an `agents/` folder with roles and playbooks, generated into each tool's format by a sync script with `--check` in CI (foundation: `pnpm sync-agents`, ADR `docs/adr/0003-agent-config-sync.md`).
- **Lanes:** each agent owns directories, and AGENTS.md lists who owns what.
- **Coordination through files:** a board/inbox CLI with claim and release of paths (`scripts/board.ts`, `Writing/scripts/board.py`).
- **One git worktree per agent**, branched from a *committed* base, each with its own build/target dirs.
- **State recall:** a short `PLAN.md`/state file, recalled by a SessionStart + PreCompact hook (`countersign/.claude/hooks/context-recall.py`).
- **Guard hooks:** lock eval/test files, block test skips and pushes (franchise-forge `guard.py`); block the orchestrator from editing source.
- **Lessons loop:** a short `LESSONS.md` auto-loaded; harness changes proposed to `PROPOSED_HARNESS_CHANGES.md` for Rob to review.
- **An independent judge/reviewer** on the final commit before merge.
- **5.6 model routing:** Opus 5.6 (`high`/`xhigh`) for lead/architect or long-horizon lanes; Sonnet 5.6 (`medium`) for scoped implementation/review lanes. Keep explicit subagent and turn caps (5.6 spawns more eagerly than 5.5).

**Skip**
- More than 4 parallel agents.
- Writes inside `.claude/` during unattended runs (they stall on permission prompts).

**Traps seen before** → [history/what-didnt.md](../history/what-didnt.md): shared target dirs, tests collected from worktrees, wrong base branches, guard regexes that block read-only commands.
