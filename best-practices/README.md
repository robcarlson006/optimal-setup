# Best practices: the rules for every project

Last reviewed 2027-01-02. **Start with almost nothing. Each extra rule, hook, skill or doc has to earn its place.**

## 1. The whole default setup
1. One `AGENTS.md`, about 30 lines: commands, what "done" means, and the few traps an agent can't see in the code.
2. One verify command that passes or fails.
3. A short deny list for secrets and force-push. → [templates/claude-settings.json](../templates/claude-settings.json)

That is enough for most projects. Everything below is about keeping it that small.

## 2. Adding and removing
- **Add a rule only after the same mistake happens twice.** First try a better prompt, a test or a deny rule.
- **At 30 lines, remove one to add one.** Big mixed repos may reach 60, or use small nested `AGENTS.md` files.
- **When a project feels slow or stubborn, cut before you add.** Delete a line unless removing it would cause a real mistake. Git keeps the old version.
- Prune after every model upgrade (`/doctor prompt-audit` helps). Rules written for an older model often hold a newer one back.
- Leave out: architecture tours, file maps, lists of docs to read first, role and model tables, status logs, style a formatter handles, CAPS, "be thorough", and step-by-step methods. Say what result is needed and why, not how.
- Lessons files count too. Turn a lesson into a test, then delete it. Don't load them every session.

Why: studies found rules files add cost without clearly improving results, and our own busiest projects grew thousands of words of process. → [research/unattended-teams.md](../research/unattended-teams.md), [history/what-didnt.md](../history/what-didnt.md) 26–28

## 3. One file, every tool
- Claude Code, Codex, Devin, Antigravity and Hermes all read `AGENTS.md`. Don't add `CLAUDE.md`, `GEMINI.md` or `.cursorrules` copies: they load together and drift apart.
- Claude-only lines go in a `CLAUDE.md` that starts with `@AGENTS.md`.
- Never create `CLAUDE.local.md`. It makes Claude silently stop reading `AGENTS.md`.

## 4. Hooks, skills and MCP: none by default
- **Hooks:** add the verify Stop hook only for unattended runs. Prefer deny rules to custom command guards: ours caught real dangers overnight but also kept blocking harmless commands.
- **Skills:** none global. Add one to a repo only when the same workflow keeps repeating there, and remove it when that phase ends.
- **MCP:** `context7` and `deepwiki` globally. Otherwise prefer CLIs such as `gh`. Secrets are `${ENV_VAR}` references.

## 5. Everything ends on main
- Work on a short-lived branch. Once verify passes, merge to `main` and push in the same session. Rob has approved this for finished, checked work.
- **Ask first** if pushing to `main` deploys or publishes, if it is protected, or if the repo uses reviewed pull requests.
- Not finished, or not allowed to push to `main`? Push the branch and tell Rob its name and what is left.
- Never force-push `main`. Delete a branch only once `main` contains all of it.

## 6. Working habits
These are for Rob and for prompts. Don't paste them into a project's `AGENTS.md`.
- One chat per task. After two failed corrections, start fresh with a better prompt.
- One agent by default. Add others only for work that is truly separate. → [scenarios/multi-agent.md](../scenarios/multi-agent.md)
- Check from outside: tests, a real-world number, or a fresh reviewer before a big merge. The builder doesn't edit the checks.
- Point to one good example instead of describing the style.
- On long work, ask for the first real result early.

Memory: how to work in a repo goes in its `AGENTS.md`, history goes in the vault, and there is no second memory store.
Models, effort and per-tool quirks: [tools.md](tools.md). This Mac: [global-setup.md](global-setup.md).
