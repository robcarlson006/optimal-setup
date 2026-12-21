# Sources consulted (December 2026)

Research date: 2026-12-15. "(snippet only)" means I saw search-result text but did not open the page. Treat those as unverified.

## Official: Anthropic / Claude Code
- [Best practices for Claude Code](https://code.claude.com/docs/en/best-practices): Tell Claude only what it can't see, give it a pass/fail check, enforce must-hold rules with hooks or deny rules, and leave defaults alone until `/usage` shows a problem. Includes a "What you can stop doing" table (no CAPS, no architecture in CLAUDE.md, no "think hard").
- [How Claude remembers your project (memory)](https://code.claude.com/docs/en/memory): Covers load order, lazy loading of subdirectory files, the 200-line target, that imports don't save tokens, native AGENTS.md reading (v2.1.277+) and the CLAUDE.local.md gotcha, `/doctor prompt-audit`, and the 200-line/25KB auto-memory index limit.
- [Extend Claude Code (features overview)](https://code.claude.com/docs/en/features-overview): Gives the context cost of each feature (CLAUDE.md every request, skill descriptions only, MCP names only, hooks zero) and the trigger-based order for adding features.
- [MCP](https://code.claude.com/docs/en/mcp): Covers scopes (local/project/user), `.mcp.json` approval, disabling servers via `/mcp`, and that tool search is on by default.
- [Sub-agents: preload skills](https://code.claude.com/docs/en/sub-agents#preload-skills-into-subagents): The `skills:` field injects full skill content into a subagent at startup.
- [Permission modes (desktop)](https://code.claude.com/docs/en/desktop#choose-a-permission-mode): Lists Manual, Accept edits, Plan, Auto and Bypass. "Start complex tasks in Plan."
- [Model config: opusplan](https://code.claude.com/docs/en/model-config#opusplan-model-setting): Uses Opus in plan mode and Sonnet for execution.
- [Steering Claude Code (blog, 2026-06-18)](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more): Explains when to use CLAUDE.md, rules, skills, subagents or hooks. "Give it an owner, and review changes to it like code." An unscoped rule is the same as putting it in CLAUDE.md.
- **2026-12-21 update — Claude Opus 5.6 & Sonnet 5.6 release**: `claude-opus-5-6` ($4/$20 per MTok) and `claude-sonnet-5-6` ($2/$10 per MTok), both 1M context / 128K max output. Adaptive thinking always on (`budget_tokens` → `400`, use `effort` with `medium` default and `low`/`medium`/`high`/`xhigh`/`max` ladder); native self-checking makes "double-check"/"be thorough" prose redundant; explain *why*, bound scope on narrow tasks, cap subagent sprawl; stricter bio/cyber/crypto (and narrow Opus AI-pretraining) safeguards may redirect or return `stop_reason: "refusal"`. Details summarized in [claude-code.md](claude-code.md).

## Official: OpenAI / Codex
- [Custom instructions with AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md): Discovery runs from root to cwd, one file per directory with override precedence, and the 32 KiB combined cap (`project_doc_max_bytes`).
- [Best practices](https://learn.chatgpt.com/guides/best-practices): Short AGENTS.md grown from repeated mistakes, plan mode, Goal/Context/Constraints/Done-when prompts, one chat per unit of work, MCP one or two tools at a time, and an avoid list.
- [Config basics](https://learn.chatgpt.com/docs/config-file/config-basic): Config layers and precedence, project config only when trusted, feature flags (hooks on, memories off).
- [Advanced config](https://learn.chatgpt.com/docs/config-file/config-advanced): Profiles moved to separate `<name>.config.toml` files in 0.134.0; also covers `notify`, `shell_environment_policy` and verbosity settings.
- [Sandboxing](https://learn.chatgpt.com/docs/sandboxing): Sandbox modes and approval policies, recommends workspace-write + on-request, and narrow rules over full access.
- [Permission modes](https://learn.chatgpt.com/docs/permission-modes): Recommends "Ask for approval" as the starting point; "Approve for me" uses auto-review.
- [Rules (execpolicy)](https://learn.chatgpt.com/docs/agent-configuration/rules): Starlark `prefix_rule` with allow/prompt/forbidden, the most restrictive match wins, and `codex execpolicy check`. Experimental.
- [Hooks](https://learn.chatgpt.com/docs/hooks): Events mirror Claude Code. Hooks must be trusted via `/hooks`. A Stop hook with `decision: block` makes Codex continue.
- [Subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents): Defined as TOML files. Best for read-heavy parallel work; they use more tokens. Default subagent model and effort can be configured.
- [Memories](https://learn.chatgpt.com/docs/customization/memories): Off by default. A recall aid, not a rulebook.
- [Skills & plugins](https://learn.chatgpt.com/docs/skills-and-plugins): Skills are invoked with `$name`. A plugin bundles skills, MCP and hooks.
- [Build skills](https://learn.chatgpt.com/docs/build-skills): Skills live in `.agents/skills` (repo) and `~/.agents/skills`. Names-only list (0.176.0+) within about 2% of context. Symlinks are followed. Uses the agentskills.io standard.
- [Pricing / usage](https://learn.chatgpt.com/docs/pricing): Plus message estimates per model per 5 hours. Fast mode costs 2–2.5x. Tips: shorten AGENTS.md and disable unused MCP.
- [Docs index (llms.txt)](https://learn.chatgpt.com/llms.txt): Map of the current Codex docs after the move to learn.chatgpt.com.

## Standard and research
- [agents.md](https://agents.md/): Open format, now under the Agentic AI Foundation (Linux Foundation). Over 60k repos. The nearest file wins.
- [Gloaguen et al., "Evaluating AGENTS.md" (arXiv 2602.11988, ICLR 2026 track)](https://arxiv.org/abs/2602.11988): Context files don't generally improve success and raise cost by over 20%. Keep them to minimal requirements.

## Community writeups
- [HumanLayer: Writing a good CLAUDE.md](https://www.humanlayer.dev/blog/writing-a-good-claude-md): Under 300 lines (theirs is under 60), an estimated budget of about 150–200 instructions, progressive disclosure via `agent_docs/`, no linting by LLM, and don't `/init`.
- [Shrivu Shankar: How I use every Claude Code feature](https://blog.sshh.io/p/how-i-use-every-claude-code-feature): Guardrails, not a manual. No `@`-embedding. Pair "never" with an alternative. Document & Clear instead of compact. Block at commit, not on write. Custom subagents are brittle. Skills over MCP.
- [Armin Ronacher: Agentic coding things that didn't work](https://lucumr.pocoo.org/2025/7/30/things-that-didnt-work/): Most custom slash commands and hooks went unused. PATH interceptor scripts work better. Automate only what you've done several times by hand.
- [Armin Ronacher: Agentic coding recommendations (via Simon Willison)](https://simonwillison.net/2025/Jun/12/agentic-coding-recommendations/): Prefer CLI tools to MCP (he uses one MCP server). Fast tools with clear errors.
- [Mario Zechner: MCP vs CLI benchmark](https://mariozechner.at/posts/2025-08-15-mcp-vs-cli/): For a stateful tool, MCP and CLI came out roughly even. A good CLI comes first and MCP is easy to add on top.
- [OpenRouter: MCP vs CLI vs Skills (2026-11-11)](https://openrouter.ai/blog/insights/mcp-vs-cli-vs-skills): On one GitHub task the CLI used 1.4k tokens, a skill 3.3k, and default MCP 59k. Tool search helps some models and hurts others. Large tool results dominate.
- [Rahul Garg: The Orchestrator's Tax (martinfowler.com, 2026-07-16)](https://martinfowler.com/articles/orchestrator-tax.html): Subagents' value is what they keep out of the main context. Use 2–4 per wave, avoid status polling, and no shared git operations.
- [Simon Willison: Embracing the parallel coding agent lifestyle](https://simonwillison.net/2025/Oct/5/parallel-coding-agents/): Several agents in separate checkouts. Suits research, maintenance and well-specified tasks.
- [HN thread: "Agents don't need memory, they need documentation"](https://news.ycombinator.com/item?id=49959080): Split opinions. Start with minimal instructions; skills and docs can be maintenance overhead; measure the cost of rediscovery.
- [InfoQ: Claude Code creator's workflow (Jan 2026)](https://www.infoq.com/news/2026/01/claude-code-creator-workflow) (secondhand): Cherny runs about 5 local and 5–10 cloud sessions, plans then auto-accepts, uses a PostToolUse formatter, and shares allowlists instead of skipping permissions.
- [dev.to: Your Claude Code subagents pay for…](https://dev.to/jgravelle/your-claude-code-subagents-pay-for-n98) (snippet only): One user's 722 subagent logs; a reviewer started at a median of about 80k tokens. Large CLAUDE.md files load into every subagent.
- [Towards AI: The effort leak](https://pub.towardsai.net/the-effort-leak-why-your-subagents-cost-as-much-as-your-main-session-5524d81b9b85) (snippet only): Secondhand claim that subagents are about 2% of cost on average and around 16% for heavy background use.
- [Claude Code issue mirror #49471](https://claudeissues.com/issue/49471-posttooluse-hook-system-reminders-include-full-file-content-consuming-excessive) (snippet only): A formatter-modified-files reminder injected full file contents. Closed as resolved in Apr 2026.
- [shanraisshan/codex-cli-best-practice](https://github.com/shanraisshan/codex-cli-best-practice) (snippet only): Community Codex config notes, including personal `AGENTS.override.md`.
- [Claude Code usage limits (DataCamp)](https://www.datacamp.com/tutorial/claude-code-usage-limits) and [allthings.how](https://allthings.how/claude-code-usage-limits-explained-pro-max-and-weekly-caps/) (snippets only): Pro has a 5-hour window plus a weekly cap, shared with chat. 2026 limit changes reported inconsistently.
- [awesome-claude-code (hesreallyhim)](https://github.com/hesreallyhim/awesome-claude-code) via [star-history](https://www.star-history.com/hesreallyhim/awesome-claude-code/) (snippet only): About 52k stars by Aug 2026. A catalog of commands, hooks and skills; useful for discovery, not as a quality signal.
- [Composio: Claude Code vs Codex, 100+ hours](https://composio.dev/blog/claude-code-vs-openai-codex) (snippet only): Generic comparison; low weight.

## Sampled repos
Fetched 2026-12-15 via `gh api`. Line counts are for the root file. "→" means CLAUDE.md is an `@AGENTS.md` import; "sym" means CLAUDE.md is byte-identical to AGENTS.md (likely a symlink).

| Repo | File(s), lines | What it contains | Notably leaves out / other setup |
|---|---|---|---|
| [anthropics/claude-code](https://github.com/anthropics/claude-code/blob/HEAD/CLAUDE.md) | CLAUDE.md 40 | Only GitHub Actions security hardening (firewall runner, egress allowlist, `--permission-mode auto`). | No commands, no architecture. A purely policy file. `.claude/commands/`. |
| [anthropics/claude-agent-sdk-python](https://github.com/anthropics/claude-agent-sdk-python/blob/HEAD/CLAUDE.md) | CLAUDE.md 80 | Lint/typecheck/test commands, a short module map, the same CI hardening block. | No style rules. Settings allow test/lint and run a PostToolUse ruff hook. Has agents, skills, approvals.yml. |
| [anthropics/claude-code-action](https://github.com/anthropics/claude-code-action/blob/HEAD/CLAUDE.md) | CLAUDE.md 58 | Commands, what it is, "Things That Will Bite You", conventions, CI hardening. | No file tree. Has agents and commands. |
| [openai/codex](https://github.com/openai/codex/commits/HEAD/AGENTS.md) | root **removed 2026-09-30** (was 320 lines/22 KB); 5 nested remain | The old root covered Rust conventions, review rules, test and snapshot guidance. Nested files are 3–12 lines (e.g. "Do not use timeouts or sleeps to synchronize tests"). | Also removed `.codex/skills`. No reason given. |
| [openai/openai-agents-python](https://github.com/openai/openai-agents-python/blob/HEAD/AGENTS.md) | AGENTS 106, sym | Mandatory skill-routing table, scope/compat, security checklist, doc verification tiers. | Procedures live in `.agents/skills/`. |
| [vercel/next.js](https://github.com/vercel/next.js/blob/HEAD/AGENTS.md) | AGENTS 535 (31 KB) | Monorepo map, build/dev/test commands, PR rules (Verification section), who may use agents for issues, a "Specialized Skills" index. | Close to Codex's 32 KiB cap. Has `.claude/skills`. |
| [microsoft/vscode](https://github.com/microsoft/vscode/blob/HEAD/AGENTS.md) | AGENTS 7 → copilot-instructions 179 | AGENTS.md is a pointer plus one rule. The real content is in `.github/copilot-instructions.md` (architecture, validation, coding guidelines). | A tool-specific file as source of truth. |
| [astral-sh/uv](https://github.com/astral-sh/uv/blob/HEAD/AGENTS.md) | AGENTS 55 | Dense ALWAYS/PREFER/NEVER bullets on tests, Rust style, lockfile, comments ("DO NOT leak our conversation… into code comments"). | No overview, no commands (points to CONTRIBUTING.md). |
| [astral-sh/ruff](https://github.com/astral-sh/ruff/blob/HEAD/AGENTS.md) | AGENTS 248, → | PR conventions, review rules, test commands, mdtests, ty-specific tips. | SessionStart hook; skills shipped as a local plugin marketplace from `.agents`. |
| [pydantic/pydantic-ai](https://github.com/pydantic/pydantic-ai/blob/HEAD/AGENTS.md) | AGENTS 180, sym | Responsibility to the project, gathering context, issue filing, philosophy, workflow, test isolation. | Long-form prose. Has skills. |
| [getsentry/sentry](https://github.com/getsentry/sentry/blob/HEAD/AGENTS.md) | AGENTS 138, → | Command guide (don't run bare pytest), context-aware routing to `src/`, `tests/` and `static/` AGENTS.md files, skills, feature flags. | Detail pushed into nested files and skills. |
| [apache/airflow](https://github.com/apache/airflow/blob/HEAD/AGENTS.md) | AGENTS 256 | Naming, env setup, commands, architecture boundaries, security model, standards, boundaries. | Has skills. |
| [huggingface/transformers](https://github.com/huggingface/transformers/blob/HEAD/AGENTS.md) | AGENTS 48, → | Commands, "this file is the only copy", PR rules, copy/modular-model rules. | Skills in `.ai/skills/`. |
| [langchain-ai/langchain](https://github.com/langchain-ai/langchain/blob/HEAD/AGENTS.md) | AGENTS 376 | Monorepo structure, commands, stable public interfaces, testing, security, documentation standards. | Long. Includes architecture. |
| [PostHog/posthog](https://github.com/PostHog/posthog/blob/HEAD/AGENTS.md) | AGENTS 273 (29 KB), sym | Commands, commit/PR rules, CI, security, a "Mandatory skill invocation" trigger list. | 15 path-scoped `.claude/rules/`, many skills, agents, SessionStart hooks, TS LSP disabled. |
| [tldraw/tldraw](https://github.com/tldraw/tldraw/blob/HEAD/AGENTS.md) | AGENTS 228, → | Core rules (pnpm only, no bare tsc), validation workflow, testing, writing style. | PreToolUse hook blocks `yarn`; Stop hook formats changed files; allowlist. |
| [zed-industries/zed](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md) | AGENTS 186 | Rust guidelines, GPUI concepts, build and PR hygiene, **Rules Hygiene** (high bar, traps not maps). | Explicitly bans architecture descriptions. |
| [microsoft/TypeScript](https://github.com/microsoft/TypeScript/blob/HEAD/AGENTS.md) | AGENTS 163 | How to run compiler tests, Go concurrency tests, PR template. | Task-specific. |
| [cloudflare/workers-sdk](https://github.com/cloudflare/workers-sdk/blob/HEAD/AGENTS.md) | AGENTS 158, CLAUDE 5 (→) | Start here, commands, repo map, conventions, dependencies/security, per-package guidance. | |
| [biomejs/biome](https://github.com/biomejs/biome/blob/HEAD/AGENTS.md) | AGENTS 87 | Communication, before editing, **Implementation Gate** (tests that fail without the fix, narrow-first), required codegen, final review. | Points to `.agents/skills/`. |
| [denoland/deno](https://github.com/denoland/deno/blob/HEAD/CLAUDE.md) | CLAUDE 433 + copilot 352 | A full dev guide with table of contents, build, commands, testing. | Two large duplicated files: an anti-pattern for multi-tool repos. |
| [excalidraw/excalidraw](https://github.com/excalidraw/excalidraw/blob/HEAD/AGENTS.md) | AGENTS 20, CLAUDE 35, copilot 45 | Structure, workflow, commands. | Three separate files that can drift. |
| [ghostty-org/ghostty](https://github.com/ghostty-org/ghostty/blob/HEAD/AGENTS.md) | AGENTS 40 | Commands with speed tips, libghostty-vt, three-line dir structure, "never create PRs". | No architecture, no style prose. |
| [sst/opencode](https://github.com/sst/opencode/blob/HEAD/AGENTS.md) | AGENTS 232 | TUI testing, branch/commit/PR rules, a detailed TS style guide (destructuring, imports, control flow). | Style prose that a linter could partly enforce. |
| [microsoft/playwright](https://github.com/microsoft/playwright/blob/HEAD/AGENTS.md) | AGENTS 195 (+copilot 10) | Packages, build, lint, test filters, DEPS, conventions, "Never git push without explicit instruction", no agent attribution. | Has `.claude/skills`. |
| [facebook/react](https://github.com/facebook/react/blob/HEAD/CLAUDE.md) | CLAUDE 13 | Monorepo split (compiler has its own file), current active work. | SessionStart hook cats instructions outside `compiler/`; allowlists yarn scripts and **denies npm/pnpm/npx/bun**; skills. |
| [mastra-ai/mastra](https://github.com/mastra-ai/mastra/blob/HEAD/AGENTS.md) | AGENTS 19, → | A dense router: most-specific AGENTS.md first, narrowest pnpm filter, which skills/commands to read. | Everything else lives in nested files and skills. |
| [rust-lang/rust-analyzer](https://github.com/rust-lang/rust-analyzer/blob/HEAD/AGENTS.md) | AGENTS 60, sym | AI policy, pointers to guides, change workflow, invariants, generated code, narrow-first validation. | Architecture by pointer only. |
| [pandas-dev/pandas](https://github.com/pandas-dev/pandas/blob/HEAD/AGENTS.md) | AGENTS 56 | No GitHub actions on the user's behalf, disclose agent use, self-review, tooling, repo map. | Has skills. |
| [steipete/CodexBar](https://github.com/steipete/CodexBar/blob/HEAD/AGENTS.md) (Swift) | AGENTS 54 (~8 KB) | SwiftPM build/test with timings, Keychain-prompt ban, modern SwiftUI (`@Observable`), release via CI only. | Long bullets, hardcoded absolute paths, incident-specific notes. |
| [steipete/Peekaboo](https://github.com/steipete/Peekaboo/blob/HEAD/AGENTS.md) (Swift) | AGENTS 46 | Reads a shared `~/Projects/agent-scripts/AGENTS.MD` first (cross-repo global rules), submodules, validate-before-handoff, release rules. | Pattern: one shared personal rules file referenced by many repos. |
| [simonw/llm](https://github.com/simonw/llm/blob/HEAD/AGENTS.md) | AGENTS 24 | Dev env setup, run tests, build docs. | Nothing else. Minimal works for a well-tested Python project. |

### Patterns across the sample
- **Single source plus pointer** (`@AGENTS.md` or a symlink): 10 of the 32 repos. Separate divergent files: deno, excalidraw, vscode.
- **Skills directories are now common** in large repos (next.js, PostHog, sentry, tldraw, ruff, biome, airflow, pandas, playwright, react, mastra, openai-agents-python). Rules files increasingly act as **routers** to skills and nested files.
- **Committed hooks** are mostly SessionStart setup and formatting (claude-agent-sdk-python PostToolUse; tldraw Stop + PreToolUse), plus tool redirection.
- **Contribution and AI policies** (no autonomous PRs, disclose AI use) appear in ghostty, rust-analyzer, pandas, next.js, playwright. Relevant to open-source work, not to private solo repos.
