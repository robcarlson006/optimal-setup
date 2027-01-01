# Best practices: the rules for every project

Last reviewed 2026-12-22. Each rule links to the evidence behind it. If evidence changes, update the rule and log it in `history/timeline.md`.

## 1. One rules file: `AGENTS.md`
- Every repo has **one** `AGENTS.md` at the root. Claude Code (2.1.277+), Codex, Devin, Antigravity and Hermes all read it. → [research/cross-tool-sync.md](../research/cross-tool-sync.md)
- **No** `CLAUDE.md`, `GEMINI.md` or `.cursorrules` copies. They get loaded *together* with AGENTS.md, so they cost tokens twice and drift apart. Only add a `CLAUDE.md` for Claude-only lines, and then it starts with `@AGENTS.md`.
- **Never** create `CLAUDE.local.md`: its presence makes Claude silently stop reading AGENTS.md.
- Never hand-copy rules between tools. arova's find-and-replace copy broke paths and contradicted itself. → [history/what-didnt.md](../history/what-didnt.md)

## 2. Short, traps not maps
- 20–80 lines and under 14 KB. Devin only auto-loads the first ~16 KB, and the studies found long files *raise cost 20%+* with little gain. → [research/rules-files.md](../research/rules-files.md)
- Include: exact commands (install, dev, test, **one single test**, lint), what "done" means, non-obvious conventions, and traps.
- Leave out: architecture tours, file trees, style rules a formatter enforces, CAPS/"IMPORTANT", "think hard", and "double-check your work" / "be thorough" prose (5.6 self-checks natively).
- State *why* a rule exists rather than rigid step-by-step instructions (5.6 generalizes rationale to edge cases).
- Add a rule only after the agent makes the same mistake **twice**. Prune after model upgrades (run `/doctor prompt-audit`).
- Mixed repos (iOS + backend) get small nested `AGENTS.md` files per toolchain.

- Say what result is needed and how it is checked, not how to get there. → [research/unattended-teams.md](../research/unattended-teams.md)

## 3. Enforce with config, not prose
- Things that must never happen go in deny rules or hooks: `.env` reads/writes, `rm -rf`, force-push, edits to locked eval files. → [templates/claude-settings.json](../templates/claude-settings.json)
- Keep hooks few. Every repo gets **one verification check**: a command that passes or fails (typecheck plus tests). For unattended runs, put it in a Stop hook. Agents must show its output before saying "done".
- Optionally add one formatter hook per language, run on the edited file only.
- Hooks call `/usr/bin/env python3` and use repo-relative paths. Bare `python3` and absolute home paths broke before.

## 4. No global skills, few MCP servers
- **No global skills or plugins** (decided 2026-12-15; archive at `~/skills-archive-2026-12-15`). If a workflow repeats *within one project*, put it in that repo's `.agents/skills/<name>/SKILL.md`. Mark side-effecting ones `disable-model-invocation: true`.
- Prefer CLIs (`gh`, `xcodebuild`, `cargo`, `uv`) over MCP servers. One measured task used about 42x more tokens via the GitHub MCP than via `gh`. → [research/memory-and-mcp.md](../research/memory-and-mcp.md)
- Global MCP: `context7` and `deepwiki` only. Everything else (xcode, blender, …) goes in the project's `.mcp.json` / `.codex/config.toml`. Disconnect connectors that are signed out.
- Secrets in MCP config are `${ENV_VAR}` references, never inline.

## 5. Memory: one owner per kind of fact
| Fact | Lives in |
|---|---|
| How to work in a repo | that repo's `AGENTS.md` |
| Rob's preferences (all projects) | `~/.claude/CLAUDE.md` / `~/.codex/AGENTS.md`, kept under 30 lines each |
| What happened / next steps | vault `hot.md` (prepend, ≤200 lines, read the top only) |
| Durable knowledge | vault `wiki/` (Hermes distills it) |
| Long-run task state | a `PLAN.md` / state file in the repo, recalled on SessionStart/PreCompact |

Don't add a second memory store (mempalace and similar). Don't sync rules into Hermes memory. → [research/memory-and-mcp.md](../research/memory-and-mcp.md)

## 6. Working habits (quota-aware, Pro plan, Opus/Sonnet 5.6)
- One chat per task; `/clear` between unrelated tasks. After two failed corrections, restart with a better prompt.
- Model split: **Sonnet 5.6** for everyday scoped work, **Opus 5.6** for 30m+ autonomous runs/large refactors/vision-spatial UI, or `opusplan` (Opus 5.6 plan + Sonnet 5.6 execute).
- Effort ladder: keep default `medium` (or `low`) for routine tasks; `high` for complex bugs/architecture; `xhigh` only for long-horizon runs. Avoid `max` on routine work. Prompt explicitly for brevity when wanted.
- Bound scope on narrow tasks (5.6 scans broadly and can over-expand small asks).
- Cap subagents explicitly — 5.6 spawns more eagerly than 5.5, and Sonnet 5.6 spends slightly more self-checking tool tokens. Max 2–4 parallel, only for independent work, a fresh reviewer, or noisy searches.
- A **separate sceptical reviewer** (a subagent or Codex review on the final commit) catches real bugs, so use it before merging anything big. → [history/what-worked.md](../history/what-worked.md)
- **Check from outside, not by looking again.** Tests, a second solver or a real-world number. The builder never edits the checks, and the reviewer runs one the builder has not seen. → [research/ai-terms.md](../research/ai-terms.md)
- **Show one good example** ("do it like `path/file`") instead of describing the style.
- **Long work gets an early checkpoint:** the first real number next to the baseline, before the rest is built.
- **Failed twice? Start a second, independent try** in a fresh session with only the list of what failed. Do this only when a machine can pick the winner.
- Parallel agents never share state: separate worktrees, separate build dirs (`CARGO_TARGET_DIR`), test runners excluding `.claude/worktrees/`, and a fresh branch from a committed base.

## 7. Everything ends on main
- `main` is the one true copy. New sessions clone it, so work left on a side branch looks lost.
- Work on a short-lived branch. Once the verify command passes, merge it into `main` and push **in the same session**. Rob has approved this for finished, checked work. Put the rule in each repo's `AGENTS.md`, since cloud agents otherwise stop at their own branch.
- **Ask first** when a push to `main` deploys or publishes something, when `main` is protected, or when the repo uses reviewed pull requests.
- Not finished? Commit and push the branch, and tell Rob its name and what is left.
- Before ending, check for finished work that sits only on a branch, in a worktree or uncommitted.
- If `main` looks empty or old at the start, run `git fetch` and check `git branch -r` before building anything.
- Never force-push `main`. Delete a branch only once `main` contains all of it. → [history/what-didnt.md](../history/what-didnt.md)

## 8. Per-tool notes
See [tools.md](tools.md).
