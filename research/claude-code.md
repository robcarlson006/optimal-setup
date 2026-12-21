# Claude Code: what helps and what doesn't (as of December 2026)

Research date: 2026-12-21 (updated for Claude Opus 5.6 / Sonnet 5.6 release; original sweep 2026-12-15). Official docs are at code.claude.com/docs. Version-specific behavior comes from the docs as of this date (Claude Code v2.1.28x–2.1.31x, Opus 5.6 / Sonnet 5.6).
Legend: **[official]** = Anthropic docs/blog; **[community]** = practitioner writeup; **[repo]** = observed in a public repo; **(unverified)** = only secondhand or snippet-level evidence.

---

## Claude Opus 5.6 & Sonnet 5.6 (released 2026-12-21)
- **Models, pricing, windows:** `claude-opus-5-6` ($4/$20 per MTok) and `claude-sonnet-5-6` ($2/$10 per MTok); both 1M context / 128K max output (pricing flat vs 5.5).
- **Model split:**
  - **Opus 5.6:** long-running autonomous coding (30m+/multi-hour), large refactors, complex systems engineering, root-cause audits, and vision/spatial work (UI layout, dynamic simulations, 3D/CAD, dense charts). Ground with a reference system or test baseline to prevent drift on long runs.
  - **Sonnet 5.6:** everyday workhorse for well-scoped coding, bug fixes, targeted generation, reviews, and high-volume tasks. Point at existing components/files first. In Claude Code, Sonnet 5.6 can spend slightly more tokens than 5.5 on tool-heavy runs due to tighter background self-checking.
- **Adaptive thinking & effort ladder:** Adaptive thinking is always on; legacy API `thinking.budget_tokens` throws a `400` error on 5.6 — use `effort` instead. Default effort on both models is `medium` (shift from 5.5). Ladder: `low`/`medium` (everyday/well-scoped), `high` (complex bugs/architecture), `xhigh` (30m+ long-horizon agentic runs), `max` (ultra-hard single problems only; overthinks on routine tasks). Lowering effort does **not** cleanly shorten visible prose — prompt explicitly for concision when brevity is wanted.
- **Prompting & setup shifts:**
  - Drop over-verification prose ("double-check your work", "verify twice", "be thorough"): 5.6 self-checks natively, so redundant audit prompts trigger extra loops and burn tokens without raising accuracy. Keep concrete pass/fail verify *commands* and evidence requirements.
  - Explain *why*, not step-by-step handcuffs: 5.6 reads prompts literally and generalizes rationale to edge cases.
  - Bound scope on narrow tasks: 5.6 scans broadly and can over-expand small asks with unrequested changes; state explicit boundaries for tight diffs.
  - Cap subagent spawning: 5.6 reaches for subagents/tools more eagerly than 5.5 — keep subagent use explicit and bounded on limited plans.
- **Stricter safeguards:** Tighter classifiers on biology, cybersecurity, cryptography (incl. number theory/algebraic geometry), and (on Opus 5.6) narrow AI pretraining research; prompts hitting them may redirect to an earlier model or return `stop_reason: "refusal"` in API wrappers.

---

## Strong consensus

### 1. Keep the always-loaded rules file short, and only say what the agent can't learn from the code
- Anthropic's own test before writing something down: "Could it find this by reading the code? Would it actually go and look? If both are yes, leave it out." [official] ([best practices](https://code.claude.com/docs/en/best-practices#tell-claude-what-it-cant-see))
- Target: under 200 lines per CLAUDE.md. "Longer files consume more context and reduce adherence." `@imports` organize a file but **don't** reduce its cost, because imported files load along with it. [official] ([memory](https://code.claude.com/docs/en/memory#write-effective-instructions))
- What belongs: exact test/typecheck/lint commands (including how to run a single test), places where the code is misleading, decisions that aren't in the repo, and anything you've corrected twice. [official] ([best practices](https://code.claude.com/docs/en/best-practices#keep-claude-md-short))
- Anthropic now lists "Describe your architecture and file layout in CLAUDE.md" as **advice you can stop following**. [official] ([best practices, "What you can stop doing"](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing))
- HumanLayer: their root file is under 60 lines, and "< 300 lines is best, and shorter is even better". [community] ([HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md))
- An ETH Zurich study of context files (AGENTbench, 138 tasks) found they "do not generally improve task success rates, while increasing inference cost by over 20% on average", for both LLM-generated and developer-written files. The authors conclude human-written files should "describe only minimal requirements". [research] ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)). A secondary summary says developer-written files gave small but consistent gains (unverified; the abstract doesn't break this out).
- Zed puts it well: rules should be "**traps to avoid**, not **maps to follow**". [repo] ([zed AGENTS.md](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md))

### 2. Give the agent a pass/fail check. Verification matters more than anything else you configure
- "If your repo already has one of these, the single most useful line in your CLAUDE.md is the command that runs it." [official] ([best practices](https://code.claude.com/docs/en/best-practices#give-claude-a-check-to-run))
- Ask for *evidence*: the command it ran and its output. "All tests pass" on its own tells you very little. [official] (same page)
- Options from soft to enforced: ask in the prompt → `/goal <condition>` → a `Stop` hook that exits 2 → `/code-review` in a fresh subagent. [official] (same page)
- Boris Cherny (creator of Claude Code) reportedly calls verification loops non-negotiable and uses a dedicated verify-app subagent. [community, secondhand] ([InfoQ summary](https://www.infoq.com/news/2026/01/claude-code-creator-workflow))

### 3. Rules that must always hold go in hooks or permission deny rules, not in prose
- "If something has to happen every time, make it a hook, a deny rule, or a managed setting. CLAUDE.md is for guidelines, and Claude is allowed to decide a guideline doesn't apply." [official] ([best practices](https://code.claude.com/docs/en/best-practices#enforce-the-rules-that-cant-have-exceptions))
- "If you keep adding emphasis to a CLAUDE.md line and Claude still misses it, that's a sign the line belongs in a hook." The reverse also holds: delete hooks that only encode preferences. [official] (same page)
- Adding IMPORTANT or ALL CAPS is listed as obsolete. Piling on emphasis "mostly makes Claude over-apply the rule". [official] ([what you can stop doing](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing))
- `deny` rules hold in every mode, including auto and bypass. Put `Read(./.env)` there. They match tool calls, not intent: a script that opens the file isn't blocked unless the sandbox is on. [official] ([best practices](https://code.claude.com/docs/en/best-practices#limit-access-with-permission-rules-and-the-sandbox))
- "Keep the enforced set small… If you ever find yourself at forty of them, most are probably preferences." [official] (same page)
- "Never send an LLM to do a linter's job." [community] ([HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md))

### 4. Clear context between unrelated tasks, and restart rather than correcting a third time
- `/clear` between unrelated tasks "costs nothing", and the next task stops paying for the previous one's history. [official] ([best practices](https://code.claude.com/docs/en/best-practices#keep-cost-and-context-down))
- "After two failed corrections run `/clear` and write a better prompt instead of a third." [official] ([steer the session](https://code.claude.com/docs/en/best-practices#steer-the-session))
- `/compact` is itself a big request on a long session, and bigger still once the cache has expired. The prompt cache lasts about 1 hour on subscriptions and 5 minutes on API keys. [official] ([best practices](https://code.claude.com/docs/en/best-practices#keep-cost-and-context-down))
- Shrivu Shankar avoids `/compact` ("opaque, error-prone") and uses "Document & Clear": write the plan and progress to a .md file, `/clear`, then resume from it. [community] ([sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature))
- Only the project-root CLAUDE.md is re-injected after compaction. Instructions given only in chat can disappear. [official] ([memory troubleshooting](https://code.claude.com/docs/en/memory#instructions-seem-lost-after-compact))

### 5. Prefer CLIs over MCP servers when a good CLI exists; turn off servers you don't use
- "If that system has a CLI, that's usually the easiest way in… With `gh` installed… Claude will open pull requests… without any explanation." Connected MCP servers "add their tool names and instructions to the context even when you're not using them". [official] ([best practices](https://code.claude.com/docs/en/best-practices#connect-the-tools-claude-needs))
- Tool search is on by default: only tool names load, and full schemas are deferred. [official] ([features overview](https://code.claude.com/docs/en/features-overview#understand-context-costs))
- OpenRouter measured one GitHub task (Nov 2026). `gh` CLI used 1,421 input tokens. A skill wrapping `gh` used 3,315. GitHub MCP used 59,417 with 46 default tools, about 42x the CLI. Deferring tools via Tool Search cut that to about 30k on Sonnet 5.5 but made Haiku 5.5 *worse* (154k, from retries). One large tool *result* (about 20k tokens) cost more than all the tool definitions combined. [community] ([OpenRouter](https://openrouter.ai/blog/insights/mcp-vs-cli-vs-skills))
- Counterpoint: Mario Zechner's 2025 benchmark of a stateful terminal tool found MCP and CLI "roughly even", and noted that "stateful tools are easier to implement as MCPs". [community] ([mariozechner.at](https://mariozechner.at/posts/2025-08-15-mcp-vs-cli/))
- Armin Ronacher and Shrivu Shankar each keep only one MCP server (Playwright) and moved everything else to CLIs. [community] ([sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature); [Ronacher via Simon Willison](https://simonwillison.net/2025/Jun/12/agentic-coding-recommendations/))

### 6. Procedures go in skills, which load on demand, not in CLAUDE.md
- A model-invocable skill costs only its name and description per session; the full body loads when used. Skills with `disable-model-invocation: true` cost **zero** until you type `/name`. Use that for anything with side effects (release, deploy). [official] ([features overview](https://code.claude.com/docs/en/features-overview#context-cost-by-feature), [best practices](https://code.claude.com/docs/en/best-practices#put-team-procedures-in-skills))
- Growth order Anthropic recommends: a repeated mistake goes in CLAUDE.md; a repeated prompt becomes a skill; a playbook pasted a third time becomes a skill; a "must happen every time" step becomes a hook; a second repo that needs the same setup gets a plugin. [official] ([build your setup over time](https://code.claude.com/docs/en/features-overview#build-your-setup-over-time))
- Shrivu Shankar: "Skills are the right abstraction." [community] ([sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature))

### 7. Plan first for ambiguous or multi-file work
- Plan mode: `Shift+Tab`, `/plan <task>`, or `--permission-mode plan`. Desktop docs: "Start complex tasks in Plan… Once you approve the plan, switch to Accept edits." [official] ([desktop permission modes](https://code.claude.com/docs/en/desktop#choose-a-permission-mode))
- For fuzzy ideas: "Interview me until you could write the spec, then write it to SPEC.md." Then start a **fresh session** to build from SPEC.md. [official] ([best practices](https://code.claude.com/docs/en/best-practices#brainstorm-with-claude-first))
- Cherny reportedly starts most PR-sized work in plan mode, then switches to auto-accept. [community, secondhand] ([InfoQ](https://www.infoq.com/news/2026/01/claude-code-creator-workflow))

### 8. Use effort, not prompt incantations
- "think hard", "be thorough", "double-check your work" and "loop until done" are obsolete on 5.6; effort level is the control (and legacy API `thinking.budget_tokens` throws a `400` error). Default is `medium` on both Opus 5.6 and Sonnet 5.6. Ladder: `low`/`medium` for everyday work, `high` for complex bugs/architecture, `xhigh` for 30m+ agentic runs. Avoid `max` on ordinary tasks, where it "tends to overthink". Lowering effort doesn't shorten prose — ask for concision directly. [official] ([best practices](https://code.claude.com/docs/en/best-practices#change-the-model-and-effort))
- "be ambitious" still helps, because it tells Claude about scope, not effort. [official] (same page)

---

## Situational (worth it in the right conditions)

| Practice | When it pays | Evidence |
|---|---|---|
| **Path-scoped rules** (`.claude/rules/*.md` with `paths:`) | A rule only matters in one area (migrations, API dir). An unscoped rule is "mechanically identical to putting the content in CLAUDE.md". | [official memory](https://code.claude.com/docs/en/memory#organize-rules-with-claude/rules/), [steering blog](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more); PostHog has 15 such rules, e.g. `posthog/migrations/**` → "invoke /django-migrations" [repo](https://github.com/PostHog/posthog/tree/HEAD/.claude/rules) |
| **Nested CLAUDE.md / AGENTS.md** | Monorepos and subprojects with different toolchains. Subdirectory files load lazily, when Claude touches a file there. Over 40k characters (200k window), only the start is loaded. | [official memory](https://code.claude.com/docs/en/memory#how-claude-md-files-load), [size limit](https://code.claude.com/docs/en/memory#claude-ignores-the-end-of-my-subdirectory-claude-md) |
| **Format hook** (`PostToolUse` on Edit/Write runs prettier/ruff on that one file) | Repos with a formatter. Removes the "last 10%" formatting noise. Run it on the edited file, not the whole repo. | [official example](https://code.claude.com/docs/en/best-practices#enforce-steps-with-hooks); used by [claude-agent-sdk-python](https://github.com/anthropics/claude-agent-sdk-python/blob/HEAD/.claude/settings.json); Cherny (secondhand) |
| **Format/lint at `Stop` or commit time instead of per edit** | Slow tools, or when per-edit blocking derails the agent mid-plan. tldraw formats changed files in a `Stop` hook. Shrivu Shankar blocks `git commit` until tests pass and rejects "block-at-write". | [tldraw settings](https://github.com/tldraw/tldraw/blob/HEAD/.claude/settings.json), [sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature) |
| **`Stop` hook running typecheck/tests** | Unattended or long runs. It gives up after 8 blocked stops in a row. | [official](https://code.claude.com/docs/en/best-practices#enforce-the-check-with-a-stop-hook) |
| **`PreToolUse` hook that redirects a wrong tool** | A repeated mistake with a clear alternative. tldraw blocks `yarn` and tells the agent to use `pnpm`. Ronacher uses PATH "interceptor" scripts to the same effect. | [tldraw](https://github.com/tldraw/tldraw/blob/HEAD/.claude/settings.json), [Ronacher](https://lucumr.pocoo.org/2025/7/30/things-that-didnt-work/) |
| **Committed `permissions.allow` for safe commands** (test, lint, typecheck) | Fewer prompts when not in auto mode. React allows its yarn scripts and *denies* `npm`/`pnpm`/`npx`/`bun`. | [react settings](https://github.com/facebook/react/blob/HEAD/.claude/settings.json); `/fewer-permission-prompts` [official](https://code.claude.com/docs/en/best-practices#change-the-permission-mode) |
| **Subagents** | Parallel independent work, noisy output (full test run, wide search), or a fresh reviewer. Not for "a better answer": "Handing the same task to a subagent doesn't make the answer any better." | [official](https://code.claude.com/docs/en/best-practices#know-what-subagents-cost) |
| **Cheap read-only reviewer subagent** (`tools: Read, Grep, Glob`, `model: haiku` for simple jobs) | Spec-vs-diff review. Keep "skip style" in the prompt, or the reviewer will always find *something*. | [official](https://code.claude.com/docs/en/best-practices#review-against-your-spec) |
| **Worktrees for parallel sessions** (`claude -w name`, `.worktreeinclude` for `.env`) | Two or more simultaneous tasks in one repo. Worktrees are fresh checkouts, so dependencies aren't installed. | [official](https://code.claude.com/docs/en/best-practices#run-sessions-in-parallel); Simon Willison uses fresh `/tmp` checkouts instead [community](https://simonwillison.net/2025/Oct/5/parallel-coding-agents/) |
| **2–4 agents per parallel wave, no repo-wide git ops in concurrent agents** | Multi-agent fan-out. Rahul Garg found the main cost was orchestrator context pollution from status checks, plus a `git stash` collision. | [martinfowler.com "Orchestrator's Tax"](https://martinfowler.com/articles/orchestrator-tax.html) |
| **Code-intelligence (LSP) plugin** | Typed languages (TS, Swift, Rust). Symbol lookups replace broad file reads. Note PostHog explicitly *disables* `typescript-lsp`. | [official](https://code.claude.com/docs/en/features-overview#understand-how-features-load), [PostHog settings](https://github.com/PostHog/posthog/blob/HEAD/.claude/settings.json) |
| **`SessionStart` hook for environment setup** | Cloud/web sessions, or tool installs. Ruff and PostHog use it to install tool versions. | [ruff](https://github.com/astral-sh/ruff/blob/HEAD/.claude/settings.json), [PostHog](https://github.com/PostHog/posthog/blob/HEAD/.claude/settings.json) |
| **`opusplan` model** | Plan on Opus 5.6, execute on Sonnet 5.6, to save quota on long implementation phases. | [official](https://code.claude.com/docs/en/model-config#opusplan-model-setting) |
| **Headless `claude -p`** | Scripted batch migrations and CI. Add `--max-turns`, `--allowedTools`, `--permission-mode dontAsk`, `--output-format json`. `--bare` skips CLAUDE.md, hooks and MCP but needs an API key. Try 3 files first. | [official](https://code.claude.com/docs/en/best-practices#run-claude-from-a-script) |
| **Auto memory** | Personal learnings per repo. Only the first 200 lines or 25KB of `MEMORY.md` load. Must-follow rules still go in CLAUDE.md. | [official](https://code.claude.com/docs/en/memory#auto-memory) |

---

## Overrated / avoid

| Practice | Why | Evidence |
|---|---|---|
| **Long `/init`-generated CLAUDE.md left as-is** | Generated files restate docs and add cost without improving success. Anthropic: after `/init`, "the work is mostly removing lines". HumanLayer: don't use `/init` at all. | [arXiv 2602.11988](https://arxiv.org/abs/2602.11988), [official](https://code.claude.com/docs/en/best-practices#keep-claude-md-short), [HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md) |
| **Architecture and file-tree descriptions** | Claude reads the repo itself, and these go stale. | [official](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing), [zed](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md) |
| **`@`-importing big docs into CLAUDE.md** | Loads the whole file every session. Say *when* to read a doc instead. | [official](https://code.claude.com/docs/en/memory#write-effective-instructions), [sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature) |
| **IMPORTANT / MUST / ALL CAPS escalation** | Over-application. Use a hook or deny rule instead. | [official](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing) |
| **"Double-check your work" / "be thorough" prose** | 5.6 self-checks natively; redundant audit prompts trigger extra loops and burn tokens without raising accuracy. Keep concrete pass/fail verify *commands* instead. | 5.6 release notes (2026-12-21) |
| **Legacy API `thinking.budget_tokens`** | Adaptive thinking is always on in 5.6; `budget_tokens` throws a `400` error. Use `effort` instead. | 5.6 release notes (2026-12-21) |
| **Reordering a rules file to make a rule "more prominent"** | PostHog notes "instruction position has no measured effect on whether an agent follows it". This is their own claim; no study is cited. | [PostHog rule](https://github.com/PostHog/posthog/blob/HEAD/.claude/rules/agents-md.md) |
| **Large libraries of custom slash commands or subagents** | Ronacher: most custom commands went unused. Shankar calls a long command list "an anti-pattern" and custom subagents "brittle"; he lets the main agent spawn clones of itself. HN 2026: "Don't make skills for every little thing." | [Ronacher](https://lucumr.pocoo.org/2025/7/30/things-that-didnt-work/), [sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature), [HN](https://news.ycombinator.com/item?id=49959080) |
| **Subagents "to protect the context window" or "for a better answer"** | Context is 1M tokens with auto-compaction, and every subagent costs tokens against the same quota. A fresh subagent also has to rebuild context. One user's 722 logs showed a reviewer starting at a median of about 80k tokens (unverified single-user data). | [official](https://code.claude.com/docs/en/best-practices#know-what-subagents-cost), [dev.to](https://dev.to/jgravelle/your-claude-code-subagents-pay-for-n98) |
| **Installing many MCP servers "just in case"** | Each adds names and instructions every request, and results can be huge. | [official](https://code.claude.com/docs/en/best-practices#connect-the-tools-claude-needs), [OpenRouter](https://openrouter.ai/blog/insights/mcp-vs-cli-vs-skills) |
| **Hooks for preferences** ("prefer named exports") | Maintenance burden and false fires. | [official](https://code.claude.com/docs/en/best-practices#enforce-steps-with-hooks) |
| **"Never X" lines with no alternative** | Pair every prohibition with what to do instead. | [sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature) |
| **`--dangerously-skip-permissions` / bypass on your real machine** | Only for disposable containers. Auto mode is now the default middle ground. Put hard "never" rules in deny rules, because the auto classifier "can be wrong". | [official](https://code.claude.com/docs/en/best-practices#change-the-permission-mode) |
| **"Mega-frameworks" (superpowers-style plugin bundles)** | Disputed. One HN commenter says "superpowers are dead these days, stop using them"; others like skills for on-demand loading. Anecdotal. | [HN](https://news.ycombinator.com/item?id=49959080) (unverified beyond the thread) |
| **Format hooks that rewrite many files on every edit** | A reported bug (Apr 2026, closed as resolved) injected full contents of formatter-modified files as system reminders. Keep hooks scoped to the edited file. | [issue mirror](https://claudeissues.com/issue/49471-posttooluse-hook-system-reminders-include-full-file-content-consuming-excessive) (unverified whether fully fixed) |

---

## Limited-plan (Pro) cost levers, ranked by observed impact
1. Run `/usage`. On Pro it breaks usage down by skill, subagent, plugin and MCP server, and flags long-context or cache-miss patterns. [official](https://code.claude.com/docs/en/best-practices#keep-cost-and-context-down)
2. `/clear` between tasks. One session per task. [official](https://code.claude.com/docs/en/best-practices#keep-cost-and-context-down)
3. Keep effort at `medium` (the 5.6 default) or `low` for routine work; use Sonnet 5.6 or `opusplan` (Opus 5.6 plan + Sonnet 5.6 execute) for everyday implementation. Note Sonnet 5.6 can spend slightly more tool-loop tokens than 5.5 from background self-checking. [official](https://code.claude.com/docs/en/best-practices#change-the-model-and-effort), [opusplan](https://code.claude.com/docs/en/model-config#opusplan-model-setting)
4. Cap subagents explicitly — 5.6 spawns subagents/tools more eagerly than 5.5. Use Haiku for simple read-only ones and ask for short summaries. Watch background `/loop`s and `/goal` checks, which keep spending while you aren't typing. [official](https://code.claude.com/docs/en/best-practices#know-what-subagents-cost)
5. Disable unused MCP servers in `/mcp`. Prefer CLIs. [official](https://code.claude.com/docs/en/best-practices#connect-the-tools-claude-needs)
6. Keep CLAUDE.md short. It is resent every request. [official](https://code.claude.com/docs/en/memory#write-effective-instructions)
7. Avoid idle gaps longer than the cache lifetime (about 1 hour on subscriptions) in long sessions. Expired cache means full-price re-reads. [official](https://code.claude.com/docs/en/best-practices#keep-cost-and-context-down)
8. Pro limits: a rolling 5-hour window plus a weekly cap, shared with Claude chat (unverified figures; third-party reporting only: [DataCamp](https://www.datacamp.com/tutorial/claude-code-usage-limits), [allthings.how](https://allthings.how/claude-code-usage-limits-explained-pro-max-and-weekly-caps/)).

## Multi-tool note (Claude Code + Codex + others)
- Claude Code v2.1.277+ reads `AGENTS.md` natively **when no CLAUDE.md or CLAUDE.local.md exists** in the working directory or above it. If both exist, it reads only CLAUDE.md, unless that file contains `@AGENTS.md` or you set **Project instructions** to `claude-md-and-agents-md` in `/config` (user settings only). [official](https://code.claude.com/docs/en/memory#agents-md)
- Gotcha: adding a `CLAUDE.local.md` silently stops AGENTS.md from loading. [official](https://code.claude.com/docs/en/memory#when-claude-code-reads-agents-md)
- Claude Code does **not** read `AGENTS.override.md`, `AGENTS.local.md`, or anything under `.agents/` (where Codex keeps skills). [official](https://code.claude.com/docs/en/memory#when-claude-code-reads-agents-md)
- Run `/doctor prompt-audit` to find stale, contradictory, or old-model instructions across CLAUDE.md, AGENTS.md, rules, skills and agents. [official](https://code.claude.com/docs/en/memory#audit-your-instruction-files)
