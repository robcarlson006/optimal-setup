# AGENTS.md: how to use this repo

You are an AI agent (Claude Code, Codex, Devin, Antigravity or another) and you've been pointed here to set up or tune a project.

## To set up a project

1. Read `best-practices/README.md`. Its rules apply to every project.
2. Look at the target project (language, size, what it's for) and pick the matching file(s) in `scenarios/`. Usually one, at most two.
3. Skim `history/what-didnt.md` so you don't re-introduce something that already failed.
4. Copy from `templates/` into the project and fill in only what's specific to it. **Pull in only what the scenario says this project needs.** Leaving things out is the default.
5. Check that `main` holds all the finished work (`git fetch`, then `git branch -r --no-merged origin/main`). If not, sort that out first: see `best-practices/README.md` §7.
6. Tell the user what you added, what you skipped, and why. Use a short list.

## Rules for this repo itself

- Don't install global skills, plugins or MCP servers from here. Everything is per-project unless `best-practices/` says otherwise.
- Keep every file short. If a best-practice needs more than about a screen, link to `research/` for the detail.
- Any change to `best-practices/` or `scenarios/` gets a dated line in `history/timeline.md` saying why.
- No secrets, API keys, emails or tokens anywhere in this repo.
