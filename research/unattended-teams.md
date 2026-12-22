# Unattended agent teams and over-instruction (2026-12-22)

From rebuilding the Franchise Forge team (1 Claude lead, 1 Codex, 3 Devins).

## How much to instruct
- Two studies found context files do not measurably improve task success, and add cost:
  [arXiv 2602.11988v3](https://arxiv.org/abs/2602.11988) (over 20% more cost),
  [arXiv 2607.27250v1](https://arxiv.org/abs/2607.27250) (no measurable correctness change).
- Anthropic: write only what the agent cannot find in the code, under 200 lines per CLAUDE.md
  ([memory](https://code.claude.com/docs/en/memory), [best practices](https://code.claude.com/docs/en/best-practices)).
- Keep: commands, what "done" means, boundaries with their reason, traps that actually happened,
  and the specific early stops you have seen in unattended runs.
- Cut: method steps, design decisions that belong to the task owner, duplicate reading lists.
  Task acceptance says what result is needed, not how to build it.
- Not checked against official OpenAI guidance for GPT-6.2.

## Running the team (observed in one repo, not measured)
- **Wait in the shell, not in the model.** An agent told to "keep checking the board" spends quota
  while idle. A shell loop that polls and starts one fresh headless session per item does not.
- **The single reviewer is the bottleneck.** Cap open PRs per builder in the board tool (we use 2).
  If PRs still pile up, run fewer agents. Do not add rules.
- **Stacked PRs deadlock** a capped or serial queue. One branch and PR per task, from `origin/main`.
- **Retire old instructions in the same change that replaces them**, including compaction and resume
  hooks, which keep sending agents to the old files.
- Do not rename a lead prompt to `claude.md` on macOS: the case-insensitive disk loads it as `CLAUDE.md`.
- A tool config that pins one `CARGO_TARGET_DIR` (Codex `shell_environment_policy.set`) overrides
  the per-lane value.
- Skip the full verify run for docs-only PRs.
