# OpenAI Codex (CLI / app / IDE): what helps and what doesn't (as of December 2026)

Research date: 2026-12-15. The Codex docs moved from developers.openai.com/codex to **learn.chatgpt.com/docs**; old links 308-redirect. Model names (GPT-6 Luna, GPT-6.2 Sol, GPT-6.3 Astra) are as the docs give them on this date.
Legend: **[official]** = OpenAI docs; **[community]**; **[repo]**; **(unverified)**.

---

## Strong consensus

### 1. Keep AGENTS.md short and grow it from repeated mistakes
- "A short, accurate `AGENTS.md` is more useful than a long file full of vague rules." "Start with the basics, then add new rules only after you notice repeated mistakes." When Codex repeats a mistake, ask it for a retrospective and update the file. [official] ([best practices](https://learn.chatgpt.com/guides/best-practices))
- Recommended contents: repo layout, how to run the project, build/test/lint commands, conventions and PR expectations, do-not rules, and what "done" means and how to verify it. [official] (same)
- The pricing page lists "Shorten your AGENTS.md files, or nest them within your repository to limit injected context" as a way to stretch usage limits. [official] ([pricing](https://learn.chatgpt.com/docs/pricing))
- The ETH study finding (context files add over 20% cost and don't generally improve success) covered Codex too. [research] ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988))

### 2. Know the discovery rules (they differ from Claude Code)
- Global: `~/.codex/AGENTS.override.md`, else `~/.codex/AGENTS.md`. Only the first non-empty file is used. [official] ([AGENTS.md guide](https://learn.chatgpt.com/docs/agent-configuration/agents-md))
- Project: Codex walks from the git root **down to the cwd**. In each directory it takes at most **one** file: `AGENTS.override.md`, then `AGENTS.md`, then any `project_doc_fallback_filenames`. Files are concatenated root-first, so closer files win. [official] (same)
- **Cap: `project_doc_max_bytes` = 32 KiB combined.** Codex stops adding files once the combined size reaches it. Next.js (31 KB) and PostHog (29 KB) root files alone come close. [official] (same); [next.js](https://github.com/vercel/next.js/blob/HEAD/AGENTS.md), [PostHog](https://github.com/PostHog/posthog/blob/HEAD/AGENTS.md) [repo]
- Unlike Claude Code, subdirectory files *below* the cwd aren't loaded lazily. Discovery stops at the cwd, so "put overrides as close to specialized work as possible". [official] (same)
- Codex does **not** read CLAUDE.md unless you add it to `project_doc_fallback_filenames`. [official] (same; inferred from "Filenames not on this list are ignored")

### 3. Default to workspace-write + on-request; loosen narrowly with rules, not full access
- `sandbox_mode`: `read-only` | `workspace-write` (the "default low-friction mode for local work") | `danger-full-access`. `approval_policy`: `on-request` | `never`; `untrusted` is retired. [official] ([sandboxing](https://learn.chatgpt.com/docs/sandboxing), [config basics](https://learn.chatgpt.com/docs/config-file/config-basic))
- "Keep approval and sandboxing tight by default", and loosen only for trusted repos. "Avoid `danger-full-access` with `never` unless you intend full access." [official] ([best practices](https://learn.chatgpt.com/guides/best-practices), [sandboxing](https://learn.chatgpt.com/docs/sandboxing))
- For specific exceptions, use **Rules** (Starlark `prefix_rule(pattern=[...], decision="allow"|"prompt"|"forbidden")` in `~/.codex/rules/*.rules`; the most restrictive match wins). The docs call this "often better than broadly expanding access". Test with `codex execpolicy check`. Rules are marked experimental. [official] ([rules](https://learn.chatgpt.com/docs/agent-configuration/rules))
- `approvals_reviewer = "auto_review"` ("Approve for me") routes eligible prompts to a reviewer agent without widening the sandbox. It's only available in some versions and orgs. [official] ([sandboxing](https://learn.chatgpt.com/docs/sandboxing), [permission modes](https://learn.chatgpt.com/docs/permission-modes))
- Extra writable directories: `sandbox_workspace_write.writable_roots`, rather than full access. [official] ([sandboxing](https://learn.chatgpt.com/docs/sandboxing))

### 4. Plan first on hard tasks; one chat per coherent unit of work
- Plan mode (`/plan` or Shift+Tab) is "the easiest and most effective option for most users" on difficult or ambiguous tasks. Ask Codex to interview you. Use a `PLANS.md` for multi-step work. [official] ([best practices](https://learn.chatgpt.com/guides/best-practices))
- Using one chat for a whole project "leads to bloated context and worse results over time". Use `/fork` when work truly branches; `/compact` and auto-compaction exist. [official] (same)
- Every prompt should state its **Goal, Context, Constraints, and Done when**. [official] (same)

### 5. Verification is your job to specify
- Have Codex write or update tests, run the relevant suites, check lint/format/types, and review the diff. "Put the definition of 'good' in the prompt or AGENTS.md." `/review` reviews against the base branch, uncommitted changes, or a commit. [official] ([best practices](https://learn.chatgpt.com/guides/best-practices))
- A `Stop` hook returning `"decision": "block"` makes Codex **continue**, using the hook's `reason` as a new prompt. This is the same "check before finishing" loop as Claude Code's Stop hook. [official] ([hooks](https://learn.chatgpt.com/docs/hooks))

### 6. MCP sparingly, and disable what you don't use
- "Start with one or two tools that clearly remove a manual loop you already do often." [official] ([best practices](https://learn.chatgpt.com/guides/best-practices))
- "Disable MCP servers you aren't using, since each adds context." [official] ([pricing](https://learn.chatgpt.com/docs/pricing))
- On GPT-6 Luna, the 46 GitHub MCP tools added about 8.9k tokens per request. Tool Search (deferred loading) cut whole-task input from 116k to 25.5k. [community] ([OpenRouter](https://openrouter.ai/blog/insights/mcp-vs-cli-vs-skills))

---

## Situational

| Practice | When it pays | Evidence |
|---|---|---|
| **Profiles** (`~/.codex/<name>.config.toml`, `--profile name`) | Different defaults per work type, e.g. a `cheap` profile with a small model and low effort, or a `deep` one. **Breaking change in 0.134.0:** `[profiles.x]` tables in config.toml and the top-level `profile =` no longer work; migrate them. Not supported in the IDE extension (unverified, from a search snippet). | [config basics](https://learn.chatgpt.com/docs/config-file/config-basic), [advanced](https://learn.chatgpt.com/docs/config-file/config-advanced) |
| **Project `.codex/config.toml`** | Repo-specific model, sandbox or MCP settings. It loads **only for trusted projects**, and so do project hooks and rules. | [config basics](https://learn.chatgpt.com/docs/config-file/config-basic) |
| **Skills** (`.agents/skills/<name>/SKILL.md` in the repo; `~/.agents/skills` personal; `$name` to invoke) | Repeated workflows. Progressive disclosure: from CLI 0.176.0 the initial list carries **names and locations only**, and the list is capped at about 2% of the context window. Codex **follows symlinked skill folders** and uses the open Agent Skills standard (agentskills.io). | [build skills](https://learn.chatgpt.com/docs/build-skills), [skills & plugins](https://learn.chatgpt.com/docs/skills-and-plugins) |
| **Hooks** (`~/.codex/hooks.json`, `.codex/hooks.json`, or `[hooks]` in config) | Enabled by default. Non-managed hooks must be reviewed and trusted via `/hooks` before they run. Events mirror Claude Code (`PreToolUse`, `PostToolUse`, `Stop`, `SessionStart`, `PreCompact`, …). The docs give no formatting example; a format-on-edit hook is plausible but unverified for Codex. | [hooks](https://learn.chatgpt.com/docs/hooks) |
| **Subagents** (`~/.codex/agents/*.toml` or `.codex/agents/*.toml`; built-ins `default`, `worker`, `explorer`) | Read-heavy parallel work: exploration, tests, triage. Write-heavy parallel work risks conflicts. They "use more tokens than comparable single-agent runs". Set `agents.default_subagent_model` / `default_subagent_reasoning_effort` to something cheaper. | [subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents) |
| **Worktrees** | Running live tasks on the same files at once, and scheduled tasks. | [best practices](https://learn.chatgpt.com/guides/best-practices) |
| **Scheduled tasks** (desktop app) | Only after the workflow works reliably by hand. "Skills define the method and scheduled tasks define the schedule." | [best practices](https://learn.chatgpt.com/guides/best-practices) |
| **Memories** (`[features] memories = true`; off by default) | Recall aid only. "Keep required team guidance in AGENTS.md." Generation may be skipped when your rate-limit headroom is low. | [memories](https://learn.chatgpt.com/docs/customization/memories) |
| **`AGENTS.override.md`** | A personal, uncommitted override (e.g. in `~/.codex` or a subdir) without editing the shared file. Note that Claude Code ignores it. | [AGENTS.md guide](https://learn.chatgpt.com/docs/agent-configuration/agents-md), [community repo](https://github.com/shanraisshan/codex-cli-best-practice) |
| **`notify`** | Desktop notification on `agent-turn-complete` when you run parallel sessions. | [advanced config](https://learn.chatgpt.com/docs/config-file/config-advanced) |
| **`codex exec`** (non-interactive), SDK, GitHub Action | CI and scripted batch jobs. | [docs index](https://learn.chatgpt.com/llms.txt) (pages not read in depth: unverified details) |
| **`shell_environment_policy`** | Keep secrets out of the agent's shell. Names containing KEY, SECRET or TOKEN are excluded by default. | [advanced config](https://learn.chatgpt.com/docs/config-file/config-advanced) |

---

## Overrated / avoid

| Practice | Why | Evidence |
|---|---|---|
| **One long chat per project** | Bloated context, worse results. | [official](https://learn.chatgpt.com/guides/best-practices) |
| **Durable rules typed into prompts** | Put them in AGENTS.md or a skill instead. | [official](https://learn.chatgpt.com/guides/best-practices) |
| **Full access before you understand the workflow** | Listed under "what to avoid". | [official](https://learn.chatgpt.com/guides/best-practices) |
| **Scheduling tasks before they work by hand** | Listed under "what to avoid". | [official](https://learn.chatgpt.com/guides/best-practices) |
| **Fast / Ultrafast mode on a Plus plan** | Fast uses about 2–2.5x the included usage; Ultrafast about 6–8x. | [pricing](https://learn.chatgpt.com/docs/pricing) |
| **Defaulting to the biggest model** | Plus estimates per 5-hour window: GPT-6 Luna 350–3,000 local messages vs GPT-6.2 Sol 17–180 and GPT-6.3 Astra 18–150. | [pricing](https://learn.chatgpt.com/docs/pricing) |
| **Treating memories as rules** | They aren't reliable and can be skipped. | [memories](https://learn.chatgpt.com/docs/customization/memories) |
| **Root AGENTS.md near the 32 KiB cap** | Nested files get silently dropped once the combined size is reached. | [AGENTS.md guide](https://learn.chatgpt.com/docs/agent-configuration/agents-md) |
| **Old `[profiles.*]` tables** | Ignored since 0.134.0. | [advanced config](https://learn.chatgpt.com/docs/config-file/config-advanced) |
| **Custom prompts** (`~/.codex/prompts`) | Deprecated in favor of skills. | [docs index](https://learn.chatgpt.com/llms.txt) |

---

## Limited-plan (Plus) cost levers
From the official pricing page ([pricing](https://learn.chatgpt.com/docs/pricing)) unless noted:
1. Choose the model deliberately. The smaller model gives roughly 10x or more messages per window.
2. Set reasoning effort deliberately. Start GPT-6 Astra at `low` and raise it only for complex debugging ([best practices](https://learn.chatgpt.com/guides/best-practices)).
3. Keep AGENTS.md short and nested. Disable idle MCP servers.
4. Narrow the scope: name the relevant files, and separate required work from optional polish.
5. Cloud tasks may consume more than local ones. Avoid fast modes on Plus.
6. Check `/status` in the CLI. Plus has 5-hour windows and weekly limits may also apply.
7. Token trims, not labeled as such by OpenAI: `model_verbosity = "low"`, `model_reasoning_summary = "none"` ([advanced config](https://learn.chatgpt.com/docs/config-file/config-advanced)).

## What OpenAI's own repo does (observed)
- `openai/codex` **deleted its root AGENTS.md (320 lines, 22 KB), its `.codex/skills/`, and its environment config on 2026-09-30** (commit "Remove repository-local Codex guidance, skills, and environment config", #49713, no reason given). It kept only tiny nested AGENTS.md files, such as a 3-line `codex-rs/code-mode-host/AGENTS.md`: "Do not use timeouts or sleeps to synchronize tests." Whether the guidance moved internal is unknown (unverified). [repo] ([commit history](https://github.com/openai/codex/commits/HEAD/AGENTS.md), [nested example](https://github.com/openai/codex/blob/HEAD/codex-rs/code-mode-host/AGENTS.md))
- `openai/openai-agents-python` keeps a 106-line AGENTS.md (symlinked as CLAUDE.md) that is mostly a **mandatory skill-routing table** pointing to `.agents/skills/`. [repo] ([AGENTS.md](https://github.com/openai/openai-agents-python/blob/HEAD/AGENTS.md))
