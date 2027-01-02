# AGENTS.md: how to use this repo

You are an AI agent and you've been pointed here to set up or tune a project. **The goal is the smallest setup that works.**

## To set up a project
1. Read `best-practices/README.md` and the one file in `scenarios/` that matches the project.
2. Copy `templates/AGENTS.md` and `templates/claude-settings.json`, and fill in only what's specific to the project.
3. Add anything more only if the project has already hit the problem it solves. Check `history/what-didnt.md` first.
4. Check for finished work that isn't on `main` (`git fetch`, then `git branch -r --no-merged origin/main`) and tell the user.
5. Tell the user what you added and what you left out, in a short list.

## To tune an existing project
Cut first. Count the lines and words an agent loads at the start, including files it is told to read. Remove what fails `best-practices/README.md` §2, show the user the before and after, and add nothing in the same change.

## Rules for this repo itself
- This repo follows its own advice: to add a rule to `best-practices/`, remove or merge one. Keep that README to about one screen.
- Any change to `best-practices/` or `scenarios/` gets a dated line in `history/timeline.md` saying why.
- Don't install anything globally from here.
- No secrets, API keys, emails or tokens. This repo is public.
