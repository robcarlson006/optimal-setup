# Writing AGENTS.md / CLAUDE.md (as of December 2026)

Research date: 2026-12-15. Based on official docs from Anthropic and OpenAI, the agents.md standard, one peer-reviewed-track study, community writeups, and **32 public repos sampled with `gh api`** (full table in [sources.md](sources.md#sampled-repos)).

---

## 1. Which file, and how tools load it

| Tool | Reads | Nesting | Size behavior |
|---|---|---|---|
| **AGENTS.md standard** | `AGENTS.md`, plain Markdown, no required sections. Stewarded by the Agentic AI Foundation (Linux Foundation); "used by over 60k open-source projects". | "The closest AGENTS.md to the edited file wins; explicit user chat prompts override everything." | n/a ([agents.md](https://agents.md/)) |
| **Claude Code** | `CLAUDE.md`, `.claude/CLAUDE.md`, `CLAUDE.local.md`. **Reads `AGENTS.md` natively (v2.1.277+) only if no CLAUDE.md or CLAUDE.local.md exists** at the cwd or above, or if CLAUDE.md contains `@AGENTS.md`. | Ancestors load at launch. **Subdirectory files load lazily**, when Claude touches a file there. | Target under 200 lines. A warning appears at 40k characters per file (200k window). Lazily loaded files over the limit are truncated. ([memory](https://code.claude.com/docs/en/memory)) |
| **Codex** | `AGENTS.override.md` › `AGENTS.md` › `project_doc_fallback_filenames`, one per directory. | Walks from the git root **down to the cwd only**. Files are concatenated with the closer one last. | **32 KiB combined cap** (`project_doc_max_bytes`). ([Codex AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md)) |
| **Gemini CLI, Aider** | Need configuration to read AGENTS.md. | | ([agents.md](https://agents.md/)) |

**Multi-tool pattern used by real repos:** keep `AGENTS.md` as the single source of truth and make `CLAUDE.md` one line, `@AGENTS.md` (ruff, sentry, transformers, tldraw, mastra, workers-sdk), or a symlink (pydantic-ai, PostHog, openai-agents-python, rust-analyzer). Transformers says it outright: "This file is the only copy of the agent instructions. `CLAUDE.md` and `GEMINI.md` just import it." ([transformers](https://github.com/huggingface/transformers/blob/HEAD/AGENTS.md)). Anthropic documents both patterns, and adds that you can put Claude-only lines below the import ([memory: share one file](https://code.claude.com/docs/en/memory#share-one-file-with-other-coding-tools)).

---

## 2. Length

| Source | Guidance |
|---|---|
| Anthropic | "target under 200 lines per CLAUDE.md file. Longer files consume more context and reduce adherence." ([memory](https://code.claude.com/docs/en/memory#write-effective-instructions)) |
| OpenAI | "A short, accurate AGENTS.md is more useful than a long file full of vague rules." The pricing page says to shorten it to save quota. ([best practices](https://learn.chatgpt.com/guides/best-practices), [pricing](https://learn.chatgpt.com/docs/pricing)) |
| HumanLayer | Under 300 lines, their own under 60. "Frontier thinking LLMs can follow ~150-200 instructions", and the harness already uses about 50 of them. These figures are the author's estimate, not a measurement. ([HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md)) |
| ETH Zurich study | Context files gave no general gain in success rate and cost over 20% more. Minimal requirements only. ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)) |
| **Observed (32 repos)** | Median about **95 lines**, ranging from 7 (vscode AGENTS.md) to 535 (next.js). Small or medium projects: 13–87 lines (react 13, mastra 19, excalidraw 20, simonw/llm 24, ghostty 40, anthropics/claude-code 40, Peekaboo 46, transformers 48, CodexBar 54, uv 55, pandas 56, claude-code-action 58, rust-analyzer 60, claude-agent-sdk-python 80, biome 87). Files of 200+ lines are almost all big monorepos (next.js, deno, langchain, PostHog, airflow, ruff, opencode, tldraw), and those increasingly push detail into nested files and skills. |

**Recommendation for a solo developer:** 20–80 lines at the root. A line earns its place only if it would prevent a mistake the agent actually made, or would make.

---

## 3. Structure that works

The common skeleton across the well-regarded files ([Anthropic example](https://code.claude.com/docs/en/best-practices#keep-claude-md-short), [agents.md example](https://agents.md/), [ghostty](https://github.com/ghostty-org/ghostty/blob/HEAD/AGENTS.md), [rust-analyzer](https://github.com/rust-lang/rust-analyzer/blob/HEAD/AGENTS.md)):

1. **Commands.** Install, build, run **one** test, the full suite, lint, typecheck, format. Prefer the narrowest form, e.g. ghostty's "Prefer to run targeted tests with `-Dtest-filter` because the full test suite is slow."
2. **Verification / definition of done.** What must pass before handoff, e.g. Peekaboo: "Validate before handoff: `pnpm run lint`, `pnpm run format`… then `pnpm run test:safe`."
3. **Conventions that differ from the default.** Only the non-obvious ones, e.g. tldraw: "Use `pnpm`, not `npm` or `yarn`… Never run bare `tsc`."
4. **Gotchas / traps.** Misleading code, generated files, slow or dangerous commands, e.g. rust-analyzer: "Generated files are committed. Edit the generator rather than generated output."
5. **Boundaries.** What the agent must not do (push, open PRs, publish, touch secrets), *with the alternative*.
6. **Pointers.** "Read X before doing Y" for deeper docs, skills, or nested AGENTS.md files.

Style rules from the docs: be concrete and verifiable ("Use 2-space indentation", not "Format code properly"). Use headers and bullets. Remove contradictions. Plain wording beats CAPS ([memory](https://code.claude.com/docs/en/memory#write-effective-instructions), [best practices](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing)).

---

## 4. What belongs in the rules file vs elsewhere

| Content | Put it in | Why |
|---|---|---|
| Build/test/lint commands, verification steps | **Rules file** | The single most useful line. ([Anthropic](https://code.claude.com/docs/en/best-practices#give-claude-a-check-to-run)) |
| Non-obvious conventions, traps, decisions that aren't in the code | **Rules file** | Can't be discovered by reading the code. |
| Architecture overview, file tree, module descriptions | **Nowhere**, or human docs | "Claude reads the repo itself." Zed: "These go stale fast… Rules should be traps to avoid, not maps to follow." ([Anthropic](https://code.claude.com/docs/en/best-practices#what-you-can-stop-doing), [zed](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md)) |
| Formatting and lint style | **Formatter/linter config + hook** | "Never send an LLM to do a linter's job." ([HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md)) |
| Rules that must never be broken (secrets, protected dirs, no push) | **Permission deny rules / hooks / Codex `.rules`** | Prose is a request, not a guarantee. ([Anthropic](https://code.claude.com/docs/en/best-practices#enforce-the-rules-that-cant-have-exceptions), [Codex rules](https://learn.chatgpt.com/docs/agent-configuration/rules)) |
| Multi-step procedures (release, migration, review checklist) | **Skill** | Loads on demand. ([Anthropic](https://code.claude.com/docs/en/best-practices#put-team-procedures-in-skills), [Codex skills](https://learn.chatgpt.com/docs/build-skills)) |
| Rules for one directory or file type | **Nested AGENTS.md** or Claude's `.claude/rules/` with `paths:` | Loads only when relevant. |
| Personal preferences | `~/.claude/CLAUDE.md`, `~/.codex/AGENTS.md`, `CLAUDE.local.md` (gitignored), `AGENTS.override.md` | Keeps the shared file clean. (Remember that CLAUDE.local.md disables AGENTS.md loading in Claude Code.) |
| Long reference docs | `docs/` plus a pointer that says **when** to read them | `@import` loads the whole file every time. A bare path is "often ignored"; say when and why to read it. ([sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature)) |
| Code snippets | `file:line` pointers | "Prefer pointers to copies"; snippets go stale. ([HumanLayer](https://www.humanlayer.dev/blog/writing-a-good-claude-md)) |
| Notes for human maintainers | `<!-- HTML comments -->` | Claude Code strips block comments before injection, so they cost no tokens. ([memory](https://code.claude.com/docs/en/memory#how-claude-md-files-load)). Not verified for Codex. |

---

## 5. Nesting

- **Use it for** monorepos and mixed-language repos: one folder per toolchain (e.g. `ios/`, `web/`, `crates/`). Sentry routes by path: "Backend (`src/**/*.py`) → `src/AGENTS.md`… Tests → `tests/AGENTS.md`… Frontend → `static/AGENTS.md`" ([sentry](https://github.com/getsentry/sentry/blob/HEAD/AGENTS.md)). Mastra: "Use the most-specific `AGENTS.md`; for package work, read `packages/<name>/AGENTS.md` first" ([mastra](https://github.com/mastra-ai/mastra/blob/HEAD/AGENTS.md)).
- **The loading difference matters.** Claude Code loads subdirectory files lazily as it touches files. Codex loads only the root→cwd chain, so if you start Codex at the repo root, nested files below aren't auto-loaded. Either start Codex in the subfolder, or keep a pointer in the root file. ([Claude memory](https://code.claude.com/docs/en/memory#how-claude-md-files-load), [Codex](https://learn.chatgpt.com/docs/agent-configuration/agents-md))
- Zed: "Rules that apply to a single crate belong in that crate's own `AGENTS.md` file, not the repo root." ([zed](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md))
- For a small single-language project, nesting is unnecessary overhead.

---

## 6. Maintaining it

- Add a rule only after a repeated mistake. Anthropic: "Claude makes the same mistake a second time." OpenAI: "add new rules only after you notice repeated mistakes." ([memory](https://code.claude.com/docs/en/memory#when-to-add-to-claude-md), [Codex](https://learn.chatgpt.com/guides/best-practices))
- Zed's three-part bar for a new rule: **Non-obvious**, **Repeatedly encountered**, **Specific enough to act on**. Agents propose additions in the PR description rather than editing the file inline ([zed](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md)).
- "Give it an owner, and review changes to it like code." ([Anthropic steering blog](https://claude.com/blog/steering-claude-code-skills-hooks-rules-subagents-and-more))
- Audit regularly: `/doctor prompt-audit` (Claude Code) flags stale, contradictory, or old-model instructions ([memory](https://code.claude.com/docs/en/memory#audit-your-instruction-files)).
- Pair every "never" with an alternative ([sshh.io](https://blog.sshh.io/p/how-i-use-every-claude-code-feature)).
- When a rule keeps being ignored, the file is too long or the rule should be a hook ([best practices](https://code.claude.com/docs/en/best-practices#keep-claude-md-short)).

---

## 7. Annotated excerpts from real repos

### A. ghostty: commands-first and minimal (40 lines) — [ghostty-org/ghostty/AGENTS.md](https://github.com/ghostty-org/ghostty/blob/HEAD/AGENTS.md)
```markdown
## Commands
- **Build:** `zig build`
  - If you're on macOS and don't need to build the macOS app, use
    `-Demit-macos-app=false` to skip building the app bundle and speed up compilation.
- **Test (Zig):** `zig build test`
  - Prefer to run targeted tests with `-Dtest-filter` because the full
    test suite is slow to run.
...
## Issue and PR Guidelines
- Never create an issue.
- Never create a PR.
```
*Why it works:* almost every line is a command or a cost-saving tip the agent couldn't infer (the macOS flag, the filter flag). The directory section is three lines. *Leaves out:* architecture, style rules (formatters are listed as commands instead), and testing philosophy. *Caveat:* the "Never" lines have no alternative. They work here because the policy really is "don't" (the file's joke penalty line is omitted here).

### B. rust-analyzer: pointers instead of copies (60 lines) — [rust-lang/rust-analyzer/AGENTS.md](https://github.com/rust-lang/rust-analyzer/blob/HEAD/AGENTS.md)
```markdown
## Repository Guides
- Architecture and crate ownership: `docs/book/src/contributing/architecture.md`
- Testing conventions and fixture syntax: `docs/book/src/contributing/testing.md`

Read the relevant sections before making architectural, generated-code, protocol, or test-harness changes.
...
## Generated Code
- Generated files are committed. Edit the generator rather than generated output.
- Run `cargo xtask codegen` after changing grammar, generated AST definitions, ...
## Validation
- Start with the narrowest relevant test: `cargo test -p <crate> <test-name>`
- When updating snapshots with `UPDATE_EXPECT=1`, inspect the expectation diff rather than accepting it blindly.
```
*Why it works:* architecture lives in human docs, and the agent is told *when* to read them (progressive disclosure). The rest is traps (generated code, snapshot updates) and the narrowest-first validation ladder. A good Rust template.

### C. Anthropic's claude-code-action: "Things That Will Bite You" (58 lines) — [anthropics/claude-code-action/CLAUDE.md](https://github.com/anthropics/claude-code-action/blob/HEAD/CLAUDE.md)
```markdown
## Things That Will Bite You
- **Strict TypeScript**: `noUnusedLocals` and `noUnusedParameters` are enabled. Typecheck will fail on unused variables.
- **Token lifecycle matters**: The GitHub App token is obtained early and revoked in a separate `always()` step
  in `action.yml`. If you move token revocation into `run.ts`, it won't run if the process crashes.
- **Integration testing** happens in a separate repo (`install-test`), not here.
## Code Conventions
- Runtime is Bun, not Node. Use `bun test`, not `jest`.
```
*Why it works:* each gotcha states the consequence ("won't run if the process crashes"), which lets the model judge edge cases. Its "How It Runs" section is a deliberate exception to "no architecture": it describes a non-obvious control flow, not a file tree. The repo also commits `.claude/settings.json` with test/lint allowlists. Its sibling, claude-agent-sdk-python, adds a `PostToolUse` ruff-format hook ([settings](https://github.com/anthropics/claude-agent-sdk-python/blob/HEAD/.claude/settings.json)).

### D. zed: rules about the rules file — [zed-industries/zed/AGENTS.md](https://github.com/zed-industries/zed/blob/HEAD/AGENTS.md)
```markdown
## High bar for new rules
Editing or clarifying existing rules is always welcome. New rules must meet **all three** criteria:
1. **Non-obvious** — someone familiar with the codebase would still get it wrong without the rule.
2. **Repeatedly encountered** — it came up more than once (multiple hits in one session counts).
3. **Specific enough to act on** — a concrete instruction, not a vague principle.
## What NOT to put in `AGENTS.md`
Avoid architectural descriptions of a crate (module layout, data flow, key types). These go stale fast
and the agent can gather them by reading the code. Rules should be **traps to avoid**, not **maps to follow**.
```
*Why it works:* it is self-governing and stops the drift toward 500-line files. Worth copying nearly verbatim into any repo where agents are allowed to suggest rule edits.

### Counter-example to learn from: CodexBar (Swift, 54 lines, about 8 KB) — [steipete/CodexBar/AGENTS.md](https://github.com/steipete/CodexBar/blob/HEAD/AGENTS.md)
Good Swift-specific traps ("Never run tests… that can display macOS Keychain prompts"; "`./Scripts/test.sh --direct-workers 8` (~10 min) instead of serial `make test` (~45 min)"; "never block on [the full suite] in the foreground"). But the bullets are very long, it hardcodes an absolute home path, and a few entries read like one-off incident notes (e.g. a cookie-import policy paragraph). Those would fit better in a skill or a nested file. Line count understates its size: about 2,000 tokens.

---

## 8. Checklist (for templates/)
- [ ] Under about 80 lines for a single project; nothing the agent can learn from `ls` and reading the code.
- [ ] Exact commands: install, run one test, full test, lint, typecheck, format, run app.
- [ ] "Done means" line: what must pass, and that the agent shows the output.
- [ ] Only non-default conventions, each phrased concretely.
- [ ] Traps: generated files, slow or dangerous commands, misleading legacy code.
- [ ] Boundaries, each with an alternative; the hard ones duplicated as deny rules or hooks.
- [ ] "Read X when doing Y" pointers instead of `@imports` of long docs.
- [ ] `CLAUDE.md` = `@AGENTS.md` (+ Claude-only lines); no `CLAUDE.local.md` unless the AGENTS.md setting is changed.
- [ ] Root plus nested files stay well under Codex's 32 KiB combined cap.
- [ ] Dated review; `/doctor prompt-audit` after model upgrades.
