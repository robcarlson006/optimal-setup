# What didn't work

Each item has evidence. Read this before adding anything to a new project.

## Rules files

1. **"Constitution"-style global files.** The old global CLAUDE.md cast the agent as "the active foreground execution engine of a tripartite autonomous system". It carried protocols, $240/mo routing and budget splits, and loaded into every session and subagent. It was replaced on 2026-12-15. The Codex copy (`~/.codex/AGENTS.md`, 2026-10-20) is **still live** and still says this.
   Evidence: `~/.claude/CLAUDE.md.bak-2026-12-15`, `~/.codex/AGENTS.md`.
2. **Instructions that point at things that no longer exist.** Global files told agents to run `~/Documents/Obsidian-Vault/.raw/wiki-ingest.py` (missing since 2026-09, and nearly every `hot.md` entry notes it is absent). They also pointed at `index.md` at the vault root (missing), Ruflo MCP tools (a vault session reports "Ruflo tools unavailable") and `~/.agents/skills/ios-simulator-development` (archived). Agents spent turns on these dead steps.
   Evidence: `~/.codex/AGENTS.md`; vault `hot.md` 2026-12-08, 2026-12-12; `wiki/tools-and-workflows.md` "Known environment pitfalls".
3. **Status logs inside rules files.** Arova's CLAUDE.md is 12.5 KB, and one line is a single huge paragraph of phase progress, test counts and TODOs. That is state, not rules, and it goes stale.
   Evidence: `~/Developer/apps/arova/CLAUDE.md` line 52.
4. **Rules a tool can't follow, kept "for the other tool".** Franchise Forge's CLAUDE.md has to say "AGENTS.md was written for Codex. Ignore its model names… budget notes and the `--dangerously-bypass` flag".
   Evidence: `~/Developer/games/franchise-forge-studio/CLAUDE.md`.

## Duplicate configs drifting

5. **Hand-maintained copies per tool.** Arova's AGENTS.md was made from CLAUDE.md by find-and-replace, which produced broken paths (`.Codex/rules/security.md`, `/private/tmp/Codex-501/…`). The two files also now disagree on a product decision (ADR-0013 "no accounts" vs ADR-0008 "accounts").
   Evidence: `diff ~/Developer/apps/arova/CLAUDE.md ~/Developer/apps/arova/AGENTS.md`.
6. **Byte-for-byte copies** of AGENTS.md as GEMINI.md (Writing) and of CLAUDE.md as AGENTS.md (Neuron2.0). They are fine today, but every edit has to be made twice. The foundation repo fixed this with a thin pointer plus generation.
   Evidence: `cmp` of those pairs; `~/Developer/Workout folder/GEMINI.md` (pointer-only).
7. **Repo copies, and the configs inside them, multiplying.** `apple/Workout app` vs `apple/workout-app` (their CLAUDE.md files differ), `apps/Monarch Financial` vs `monarch-financial`, `sandbox/Wood designs` vs `wood-designs`, `alfrd-hackathon` vs `alfrd-practice`, three copies of the nvda-live-pitch CLAUDE.md, and archived Neuron duplicates.
   Evidence: `per-repo-setups.md`; `find ~/Developer -maxdepth 4 -name .git`.
8. **Project-specific rules in global config.** Global `~/.claude/settings.json` `autoMode.soft_deny` and `environment` hold live-presenter-only rules ("`rm` in …/live-presenter", "writes to ./.env in this repo", that repo's visibility), so they apply to every project.
   Evidence: `~/.claude/settings.json` key `autoMode`.

## Skill sprawl

9. **Hundreds of global skills shared across tools through symlinks.** Antigravity's disabled-skills folder held 259 symlinks into `~/.agents/skills`, `~/.claude/skills` and plugin marketplaces, and 230 of them were broken at archive time. Antigravity's `skills.json` also reads `~/.agents/skills` and `~/.claude/skills`, so one install leaked into every tool. Marketing, SEO, Remotion and LinkedIn packs sat next to coding skills.
   Evidence: `~/skills-archive-2026-12-15/gemini-disabled/` (`find -L … -type l` count), `~/.gemini/config/skills.json`.
10. **Auto-generated skills and patterns that were never promoted.** Hermes `pattern_discovery.py` emits `patterns/*.md` candidates. Every one is still `status: candidate` after weeks, and the wiki logs their re-emits line after line, so tools-and-workflows.md lines 21–41 are mostly churn. Thirteen Hermes skills sit in `~/.hermes/hermes-agent/skills/staging/` without being promoted.
    Evidence: `~/Documents/Obsidian-Vault/wiki/tools-and-workflows.md`, `patterns/`, `~/.hermes/hermes-agent/skills/staging/`.
11. **Project-specific skills installed globally** (neuron-feature-builder, sports-gm-simulator, dissertation-research-scout) load for every project. They were archived on 2026-12-15, and the user now wants no global skills.
    Evidence: `~/skills-archive-2026-12-15/claude/`, memory `no-global-skills.md`.

## MCP servers and plugins

12. **MCP servers and tools that were absent or unavailable when needed.** Vault sessions record "Ruflo tools unavailable", "XcodeBuildMCP/Apple Xcode MCP tools absent from current catalog" and an Appetize MCP device switch that "remained stuck". In this session (2026-12-15) the Claude tool list shows several connectors (Notion, Atlassian, Linear, Slack, Monday, ClickUp, Indeed) exposing only `authenticate` tools, meaning they are loaded but not signed in.
    Evidence: vault `sessions/` (grep "Ruflo tools unavailable", "XcodeBuildMCP"); `wiki/tools-and-workflows.md` line on Appetize.
13. **Tool-specific MCP left behind after a cleanup.** The mempalace plugin was removed from Claude on 2026-12-15, but Antigravity's `mcp_config.json` still launches `mempalace.mcp_server`. Antigravity also keeps a Docker GitHub MCP with a token stored inline in the config file.
    Evidence: `~/.gemini/config/mcp_config.json` (token redacted here).

## Hooks and harness

14. **Over-broad guard hooks.** Franchise Forge's `guard.py` blocks any shell command that names a locked path and contains any write-like token. It blocked read-only `cat`, the sentinel's feature check, the judge's held-out run and doc writes that only mentioned a locked path.
    Evidence: `~/Developer/games/franchise-forge-studio/docs/overnight/PROPOSED_HARNESS_CHANGES.md`.
15. **Hooks that rewrite commands collide with auto mode.** In this session the RTK PreToolUse hook rewrote `ls` and `find` to `rtk ls` and `rtk find`, and the auto-mode classifier returned "no verdict" because the input changed after review. Batches failed until the call was re-issued.
    Evidence: this research session, 2026-12-15; `~/.claude/settings.json` hook `rtk hook claude`.
16. **Hooks with absolute or home-specific paths.** Live-presenter's `.codex/hooks.json` hard-codes the full home path, while the Claude hooks use `$CLAUDE_PROJECT_DIR`. Global hooks call bare `python3`, and on this Mac interactive zsh aliases `python3` to an empty string (documented `python3` commands failed in agent shells; `/usr/bin/env python3` works).
    Evidence: `~/Developer/The presentation app/live-presenter/.codex/hooks.json`; `PROPOSED_HARNESS_CHANGES.md` "python3 alias"; `wiki/tools-and-workflows.md` pitfalls.
17. **A hook that overwrites shared memory.** The old `session-end.sh` (claude-flow) does `cat > hot.md`, replacing the file. That conflicts with the later prepend-only rule. It is no longer wired, but it is still on disk.
    Evidence: `~/.claude/hooks/session-end.sh`.
18. **Shared build and test state between parallel agents.** One `CARGO_TARGET_DIR` for all worktrees ran another branch's tests. Vitest on main collected tests from `.claude/worktrees/`. Worker worktrees branched from an uncommitted or wrong base. Writes inside `.claude/` paused for approval and would stall an unattended run.
    Evidence: `franchise-forge-studio/docs/overnight/LESSONS.md` (2026-11-22 entries).

## Memory

19. **Memory files that go stale and contradict each other.** Claude auto-memory `vault_system.md` and `project_context.md` still describe an old vault (`~/Second brain /`) and old projects, while CLAUDE.md names `~/Documents/Obsidian-Vault`.
    Evidence: `~/.claude/projects/-Users-robmcarlson/memory/vault_system.md`, `project_context.md`.
20. **Caps in `hot.md` that no one enforces.** The vault's AGENTS.md says to keep it under 200 lines over 14 days, but it is 320 lines. One prepend landed inside the header's rule blockquote and split it.
    Evidence: `~/Documents/Obsidian-Vault/hot.md` lines 144–149; vault `AGENTS.md`.
21. **iCloud-synced vault and repos.** Vault files went "dataless" and reads failed with EDEADLK on at least six dates. iCloud also evicted `node_modules` and Rust caches, leaving tests stalled, and left `* 2.md` conflict copies.
    Evidence: `wiki/tools-and-workflows.md` "Known environment pitfalls"; `00_inbox/_resolved-conflicts/tools-and-workflows 2.md`.
22. **Leftover worktrees.** `franchise-forge-studio/.claude/worktrees/` still holds 4 agent worktrees from the overnight runs.
    Evidence: that folder.

## Headless and cloud agents

23. **Devin can't act headless on shell commands.** In headless mode (`devin -p`) it needs approval, so it didn't post in the smoke test. It also imports `.claude/` copies that say "you are claude".
    Evidence: `~/Developer/Workout folder/docs/adr/0003-agent-config-sync.md`.
24. **A declared policy is not an enforced one.** In the head orchestrator, the Devin model allow-list was declared but not enforced by dispatch.
    Evidence: vault `hot.md` 2026-12-09 ("Devin allowed_models not enforced").

## Finished work left off main

25. **Finished work stranded on side branches.** Cloud agents push to their own branch and stop. In one project `main` held a single commit while 220 sat on a side branch, so a new session saw an empty repo. Two studies there were merged before their agents finished, so their results sat only on a temporary cloud machine. Rob reports the same stranding in many projects.
    Evidence: NBA-Data cleanup, 2027-01-01.

## Too much setup

26. **Process that outgrew the rules file.** On 2027-01-02 Franchise Forge's `AGENTS.md` was 45 lines, but it pointed to about 4,700 more words: team, protocol, cloud, goal and lessons files, plus a prompt per role. Writing's is 60 lines and makes agents read a 1,600-word craft guide, a state file and a message board before drafting. Half of Cycle's 52 lines are about coordinating five agents. Golf Game, also large and busy, runs on 19 lines plus a README, though it carries 11 project skills.
    Rob reports that too many rules made setups worse. That is experience, not a measurement: these projects were never compared with and without their rules.
    Evidence: those repos' `main` branches, 2027-01-02.
27. **A custom guard hook that kept misfiring.** After the false blocks in item 14, Franchise Forge's `guard.py` was still logged blocking harmless commands on 2026-12-19 and three more times on 2026-12-21, including a plain push with a `+` elsewhere in the command and a note that only quoted a push.
    Evidence: `franchise-forge-studio/docs/plan/HARNESS_PROPOSALS.md`.
28. **This repo's own advice grew.** `best-practices/README.md` passed 1,000 words in 17 days, because each review added habits and removed none. The template shipped the Stop hook switched on, though its own notes said small projects should drop it.
    Evidence: `git log -p best-practices/README.md`.
