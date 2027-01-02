# Multi-agent and long-running work

**Try one agent first.** Use this only when the work splits into separate parts, or runs unattended for hours. It costs far more quota, and the coordination rules pile up fast.

**Start with**
- Two or three agents at most. Add one only when the reviewer is keeping up.
- One worktree, one set of owned folders and one build folder per agent, branched from a *committed* base.
- One shared verify command, and one agent that merges to `main`.
- A fresh reviewer on the final commit, who runs a check the builder hasn't seen.
- GitHub issues and pull requests as the task board. Don't build your own.
- The goal, the "done" check and the boundaries for each task. Not how to do it.

**Where the instructions go**
- `AGENTS.md` stays about 30 lines and holds only what every agent needs.
- Put an agent's role in its start prompt, in a few lines. No shared protocol, role tables or reading lists.

**Add only if the problem shows up**
| Problem | Fix |
|---|---|
| Agents stop early when unattended | Verify Stop hook |
| Agents lose the thread after compaction | A short `PLAN.md` |
| Agents tamper with tests or locked data | Deny rules on those paths |
| Pull requests pile up | Two open per builder, then fewer agents |
| Idle agents burn quota | A shell loop that waits and starts one session per task |
| Tool configs drift apart | Generate them from one folder (foundation: `pnpm sync-agents`) |

**Traps seen before**
- A shared `CARGO_TARGET_DIR` runs another branch's code. A project `env` setting beats what the start script exports, so check from inside a session.
- Test runners pick up files in `.claude/worktrees/`. Exclude it.
- Writes inside `.claude/` stall unattended runs on a permission prompt.
- A checker that can't fail proves nothing. Plant a fault and watch it get caught.
- Work left in a lane or worktree gets lost. Bring every lane to `main` before closing it.
- When you replace a setup, delete its old prompts and the hooks that point at them in the same change.

More: [research/unattended-teams.md](../research/unattended-teams.md), [history/what-didnt.md](../history/what-didnt.md)
