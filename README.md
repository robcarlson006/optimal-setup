# optimal-setup

Rob's single reference for how AI agents are set up: Claude Code, Codex, Devin, Antigravity (agy) and Hermes.
It is not a skills library and does not install anything globally. It's a reference that agents **read** when starting or tuning a project, then copy only what that project needs.

## Folders

| Folder | What's in it | When to read it |
|---|---|---|
| [`best-practices/`](best-practices/) | The smallest setup that works, and when to add to it | Always, before setting up a project |
| [`scenarios/`](scenarios/) | Playbooks by project type (web app, iOS, Rust, Python/data, writing/research, multi-agent) | Pick the one that matches the project |
| [`templates/`](templates/) | Starter files to copy: AGENTS.md and settings | When creating the files |
| [`history/`](history/) | Every past setup: what we changed, what worked, what didn't, and why | Before re-trying an idea, to check whether it already failed |
| [`research/`](research/) | Open-source research on other people's setups, with links | When updating best-practices |

## Starting a new project

Tell any agent:

> Read `~/Developer/optimal-setup/AGENTS.md` and set this project up.

If a project already has a setup that feels heavy:

> Read `~/Developer/optimal-setup/AGENTS.md` and trim this project's setup. Cut only, add nothing.

The steps it follows are in [AGENTS.md](AGENTS.md).

## Keeping it current

Every month or two (or after a setup change that worked or failed):
1. Add a line to `history/timeline.md` saying what changed and why.
2. Re-run the research (see `research/README.md`), then update `best-practices/` only where the evidence changed. Look for something to remove first.
3. Commit with a message that says *why*.
