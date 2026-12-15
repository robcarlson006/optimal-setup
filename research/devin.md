# Devin (Cognition): configuring it well

Researched 2026-12-15. Devin changes fast: Knowledge and Playbooks are both being folded into Skills right now, so recheck the linked pages before acting on anything marked **[moving]**.

## 1. The shape of Devin today

Devin is now three surfaces that share config:

- **Cloud Devin** (the web app, Slack, API): sessions run in a VM booted from a snapshot that your blueprints build. Configured mostly in the web app (Skills, Knowledge, blueprints, MCP marketplace).
- **Devin CLI / "Devin for Terminal"**: a local agent like Claude Code. It reads repo files and can `/handoff` work to a cloud session ([when-to-use](https://docs.devin.ai/essential-guidelines/when-to-use-devin.md)).
- **Devin Desktop** (the Windsurf lineage): AGENTS.md is fed into the same rules engine as `.devin/rules/` ([Desktop AGENTS.md](https://docs.devin.ai/desktop/cascade/agents-md.md)).

Pricing as of April 14, 2026: Free, Pro $20/mo, Max $200/mo, Teams (usage-based, $80/mo minimum), and Enterprise. Self-serve overage is billed in dollars. ACUs remain only on Enterprise. The old Core and Team plans were retired ([Cognition blog](https://cognition.com/blog/new-self-serve-plans-for-devin)). The post doesn't give the quota sizes. **Older blogs that quote "$2.25/ACU" or a "$500 Team" plan are outdated.**

## 2. Rules: AGENTS.md and what Devin reads

- Devin reads `AGENTS.md` in the project root or anywhere in the repo before it starts coding. **Only the first 16 KiB of each file is auto-included.** Past that it gets a truncation notice and has to read the rest on demand. Keep critical rules near the top ([agents-md](https://docs.devin.ai/onboard-devin/agents-md.md)).
- The Devin CLI reads a **lot** of files ([CLI rules](https://docs.devin.ai/cli/extensibility/rules.md)):
  - `AGENTS.md`, `AGENTS.local.md` (personal, gitignored), and `AGENT.md`
  - `CLAUDE.md` and `~/.claude/CLAUDE.md`
  - `.devin/rules/*.md` and `.devin/global_rules.md`
  - `~/.config/devin/AGENTS.md` and `~/.devin/rules/*.md`
  - `.windsurf/rules/*.md`, `.windsurfrules`, and `.cursor/rules/*.md|*.mdc`
- Global and project rules are all active together. Root rules load at session start and subdirectory rules load lazily. **The CLI docs define no precedence for conflicting rules** ([CLI rules](https://docs.devin.ai/cli/extensibility/rules.md)).
- `read_config_from` in `.devin/config.json` toggles importing from other tools: `agents_standard`, `claude`, `cursor`, `windsurf`, `codex`, `copilot`, `kiro`, `opencode`, `zed`, and `cloud`. **All default to true.** The `claude` import covers `CLAUDE.md`, `.claude/skills/**`, and MCP servers from `.mcp.json`, `~/.claude.json`, and `~/.claude/settings*.json`. **Gemini/Antigravity files are not imported** ([read-config-from](https://docs.devin.ai/cli/reference/configuration/read-config-from.md)).

**Duplication risk for this user.** Suppose a repo has both `AGENTS.md` and a `CLAUDE.md` that imports it. Claude dedupes that case, but Devin loads both files as separate rules, and nothing in the docs says it expands `@AGENTS.md` imports (**unverified**). The same applies globally: `~/.claude/CLAUDE.md` plus `~/.config/devin/AGENTS.md` both load. Run `devin rules list` in a repo to see what's actually active.

### The repo-level `.devin/` folder

From the CLI and blueprint docs:

```
.devin/
  config.json          # project config, incl. read_config_from toggles (committed)
  config.local.json    # personal overrides (not committed)
  mcp_config.json      # project MCP servers (v3000.3+; older: mcpServers in config.json, auto-migrated)
  rules/*.md           # one rule per file
  global_rules.md      # single always-on rules file (wins over .windsurf/global_rules.md)
  skills/<name>/SKILL.md
  blueprint.yaml       # repo blueprint, synced via API/UI, optional auto-build on push to default branch
```

Sources: [CLI rules](https://docs.devin.ai/cli/extensibility/rules.md), [MCP config](https://docs.devin.ai/cli/extensibility/mcp/configuration.md), [blueprints](https://docs.devin.ai/onboard-devin/environment/blueprints.md).
`.devin/playbooks/` is **not a documented path** in any page I found. If repos keep `.devin/playbooks/*.md`, treat those files as plain docs and convert them to skills.

## 3. Knowledge, Playbooks, Skills **[moving]**

- **Knowledge is deprecated.** It's being migrated automatically into Skills in Plugins, gradually. Use Skills for new instructions. Knowledge still auto-imports from `.rules`, `.mdc`, `.cursorrules`, `.windsurf`, `CLAUDE.md`, and `AGENTS.md`, but not from general `.md` files. Specific triggers and repo pinning make retrieval better ([knowledge-onboarding](https://docs.devin.ai/onboard-devin/knowledge-onboarding.md)).
- **Playbooks are becoming Skills.** Each playbook becomes a skill with the same instructions, playbook pages go read-only, and the Playbooks API reads and writes skills. Accounts created from **October 24, 2026** start with Skills only ([skills](https://docs.devin.ai/product-guides/skills.md)).
- **Skill discovery.** Cloud Devin scans 10 repo paths, with `.agents/skills/` recommended. It also scans `.devin/`, `.claude/`, `.codex/`, `.cursor/`, `.windsurf/`, `.github/`, `.cognition/`, `.codeium/`, and `.kiro/` `skills/<name>/SKILL.md` ([skills](https://docs.devin.ai/product-guides/skills.md)). The CLI's global skills live in `~/.agents/skills/` and `~/.config/devin/skills/` ([CLI skills](https://docs.devin.ai/cli/extensibility/skills.md)).
- **Skill frontmatter.** `name`, `description`, and `allowed-tools`, plus Devin-specific `argument-hint`, `triggers` (`["user"]` disables auto-invocation), `disable-model-invocation`, and `permissions` (allow/deny/ask, e.g. `Exec(git)`). Invoke with `@skills:<name>` from the prompt, Slack, the API, Jira/Linear labels, or schedules. Several skills can be active at once, and each stays in context for the rest of the session ([skills](https://docs.devin.ai/product-guides/skills.md)). *Some translated pages still say "one skill at a time". The English page is newer.*
- **Plugins** bundle skills at personal, org, or enterprise scope. A built-in System Skills plugin ships `implement`, `plan`, `triage`, and `review` ([skills](https://docs.devin.ai/product-guides/skills.md)).
- **Cognition's tips** ([skills](https://docs.devin.ai/product-guides/skills.md)):
  - Write each skill as instructions for a new teammate: procedure, success criteria, forbidden actions.
  - Fold mid-session corrections back into the skill.
  - Test a new skill by running two parallel sessions.
  - Check Settings > Analytics for skill usage.

**Implication:** a repo's `.agents/skills/` folder is read by cloud Devin, the Devin CLI, Codex, and Antigravity. That makes it the best cross-tool skill location (see cross-tool-sync.md).

## 4. Blueprints (environment setup)

From [blueprints](https://docs.devin.ai/onboard-devin/environment/blueprints.md) and the [reference](https://docs.devin.ai/onboard-devin/environment/blueprint-reference):

- YAML sections:
  - `initialize`: one-time installs, baked into the snapshot.
  - `maintenance`: dependency installs. Runs at build time and is surfaced to the agent, but isn't auto-run at session start.
  - `knowledge`: short lint/test/build command references, loaded into context.
  - `post-build`: validation, org/enterprise only.
  - `clone`: ref, path, filter. Repo only.
- Scope is enterprise, then org, then repo. Levels are additive and lower ones can't override higher ones. Each org has one active snapshot per platform, and every session boots a fresh copy. Builds run on save, roughly every 24h, and on other triggers. Each step times out after 3 hours.
- **Store the repo blueprint as `.devin/blueprint.yaml`** so it gets code review. Sync it via the API/UI, or turn on "Run on every commit to default branch" (GitHub.com).
- Practices:
  - Keep `maintenance` incremental (`npm install` rather than `npm ci`).
  - Write credentials in `maintenance`, not `initialize`, because `initialize` output persists in the snapshot.
  - Use non-interactive commands and prefer prebuilt binaries.
  - Put shared runtimes in the org blueprint.
  - Put architecture and conventions in Skills, not in `knowledge`.
- There's a [template library](https://docs.devin.ai/onboard-devin/environment/templates) for Python, Node, Go, Rust, and others.
- From inside Claude Code, the `devin` MCP's `devin_blueprint_test` tool runs initialize → fix → clean re-run → maintenance in an authoring VM. That's the cheapest way to iterate on a blueprint without burning full sessions.

## 5. MCP in Devin

- Devin CLI MCP lives in `.devin/mcp_config.json` (project) and `~/.config/devin/mcp_config.json` (user), from v3000.3 on. It **auto-imports Claude Code's MCP servers**, but OAuth sessions are per client, so run `devin mcp login` separately ([MCP config](https://docs.devin.ai/cli/extensibility/mcp/configuration.md)).
- Cloud Devin MCP servers are installed at org level from the marketplace (web app, or the `devin_mcp_server_manage` tool).
- **Don't** also add the same servers to `~/.config/devin/mcp_config.json`. The `claude` import already brings them in, and you'd get duplicates.

## 6. When Devin is worth it vs local agents

What the docs say:

- Good fits are tasks with clear, verifiable success criteria (tests, CI, an existing pattern to match) and enough context. The rule of thumb is that **if you could do it in ~3 hours, Devin can likely do it**. Split larger work into focused parallel sessions ([when-to-use](https://docs.devin.ai/essential-guidelines/when-to-use-devin.md)). The enterprise guide says under 90 minutes of engineer time ([enterprise best practices](https://docs.devin.ai/enterprise/best-Practices)).
- Avoid open-ended goals like "improve DB performance". Point Devin at reference files instead ([instructing Devin](https://docs.devin.ai/essential-guidelines/instructing-devin-effectively.md)).

My synthesis (opinion, not sourced):

| Use Devin (cloud) | Use Claude Code / Codex / agy locally |
|---|---|
| Async, well-scoped tickets you'd otherwise queue (bug with a repro, dependency bump, test backfill, migration slices) | Interactive design, exploration, anything that needs your taste turn by turn |
| Parallel fan-out of 3–10 independent PRs | Work needing local hardware or apps (Xcode, simulators, Blender, macOS GUI) |
| Repos with a working blueprint + test command | Repos with no tests or a flaky setup (Devin wastes paid time setting up) |
| Scheduled or automated jobs (Linear/Jira label → skill, cron sessions) | Quick edits where spin-up and review cost more than the task |
| PR review (Devin Review) on repos you push to often | Anything with secrets only on your Mac |

**For this user:** the Pro plan's Claude quota is the binding limit, so Devin Max ($200/mo) earns its place only if it absorbs a steady stream of async, testable tickets each week. If most Devin use goes through the `devin` MCP from Claude for DeepWiki questions, the free DeepWiki tier and Ask Devin's non-Deep mode cover that ([Cognition blog](https://cognition.com/blog/new-self-serve-plans-for-devin)). Decide before the renewal date already noted in the vault.

## 7. Recommended Devin setup checklist

1. Make the repo root `AGENTS.md` the canonical rules file, with critical rules in the first 16 KiB. Avoid a parallel `CLAUDE.md` in the same repo (see the duplication note in section 2).
2. Put repo skills in `.agents/skills/<name>/SKILL.md`, not `.devin/skills/`, so Codex and Antigravity get them too. Convert any `.devin/playbooks/*.md` into skills.
3. Commit `.devin/blueprint.yaml` for every repo you hand to cloud Devin, and test it with `devin_blueprint_test`.
4. Use `.devin/config.json` `read_config_from` only to turn **off** imports that cause duplicates, e.g. `"cursor": false` if old `.cursor/rules` linger.
5. In the web app, migrate any remaining Knowledge into Skills, then pin and scope them by repo.
