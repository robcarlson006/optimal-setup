# <Project name>

<One sentence: what this is and who it's for.>

## Commands
- Install: `<cmd>`
- Dev: `<cmd>`
- Test all: `<cmd>`
- Test one: `<cmd> <path> -t "<name>"`
- Lint/format: `<cmd>`
- **Verify (definition of done):** `<cmd>`. Run it and show the output before saying a task is done.

## Everything ends on main
<!-- If a push to main deploys or publishes, change this to "ask before merging". -->
- Start from the latest `main`. Work on a short-lived branch.
- When Verify passes, merge into `main` and push in the same session. Rob has approved this for finished, checked work.
- Not finished? Push the branch and tell Rob its name and what is left. Never force-push `main`.

## Conventions
<!-- Only things an agent would get wrong; state *why*. Skip "double-check/be thorough" prose (5.6 self-checks). -->
- 

## Traps
<!-- Add a line only after an agent made the same mistake twice. -->
- Never read or edit `.env*`. Keys come from env vars.
- 

<!-- Keep this file under ~80 lines. No architecture tour, no file tree, no style rules a formatter enforces. -->
