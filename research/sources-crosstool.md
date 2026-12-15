# Sources: cross-tool research (Devin, Antigravity, sync, memory, MCP, setup repos)

Collected 2026-12-15. Each line gives the link and a one-line takeaway.

## Devin
- [Devin: AGENTS.md](https://docs.devin.ai/onboard-devin/agents-md.md): Devin auto-includes only the first 16 KiB of each AGENTS.md.
- [Devin: Knowledge onboarding](https://docs.devin.ai/onboard-devin/knowledge-onboarding.md): Knowledge is deprecated and migrating to Skills. It auto-imports from CLAUDE.md, AGENTS.md and .cursorrules.
- [Devin: Skills](https://docs.devin.ai/product-guides/skills.md): scans 10 repo skill paths (.agents/skills recommended). Playbooks become skills, and new accounts are skills-only from Oct 24, 2026.
- [Devin CLI: rules](https://docs.devin.ai/cli/extensibility/rules.md): reads AGENTS.md, CLAUDE.md, .devin/rules, .cursor and .windsurf all at once, with no precedence defined. Documents the .devin/ layout.
- [Devin CLI: read_config_from](https://docs.devin.ai/cli/reference/configuration/read-config-from.md): imports Claude rules, skills and MCP by default. Doesn't import Gemini.
- [Devin CLI: skills](https://docs.devin.ai/cli/extensibility/skills.md): global skills live in ~/.agents/skills and ~/.config/devin/skills.
- [Devin CLI: MCP config](https://docs.devin.ai/cli/extensibility/mcp/configuration.md): .devin/mcp_config.json (v3000.3+). OAuth is per client, via `devin mcp login`.
- [Devin: Blueprints](https://docs.devin.ai/onboard-devin/environment/blueprints.md): initialize/maintenance/knowledge sections. The repo blueprint can live in .devin/blueprint.yaml.
- [Devin: Blueprint templates](https://docs.devin.ai/onboard-devin/environment/templates): copy-paste blueprints for each language.
- [Devin: When to use Devin](https://docs.devin.ai/essential-guidelines/when-to-use-devin.md): rule of thumb is that an under-3-hour task with clear success criteria is a fit. Split work and parallelize.
- [Devin: Instructing effectively](https://docs.devin.ai/essential-guidelines/instructing-devin-effectively.md): avoid open-ended design asks and point Devin at reference files.
- [Devin: Enterprise best practices](https://docs.devin.ai/enterprise/best-Practices): scope tasks to under 90 minutes of engineer time.
- [Cognition: New self-serve plans](https://cognition.com/blog/new-self-serve-plans-for-devin): as of Apr 14, 2026 the plans are Free/Pro $20/Max $200/Teams. Core and Team are retired, and ACUs remain only on Enterprise.

## Antigravity / Gemini CLI
- [Google: Transitioning Gemini CLI to Antigravity CLI](https://developers.googleblog.com/an-important-update-transitioning-gemini-cli-to-antigravity-cli/): Gemini CLI stopped serving consumer tiers on Jun 18, 2026, and extensions became plugins.
- [The Register on the Gemini CLI sunset](https://www.theregister.com/ai-ml/2026/05/20/bye-bye-gemini-cli-google-nudges-devs-toward-antigravity/5243605): press confirmation of the move.
- [Flutter: Antigravity CLI](https://docs.flutter.dev/ai/antigravity-cli): agy imports the local Gemini config on its first run.
- [Antigravity: Rules](https://antigravity.google/docs/rules.md): AGENTS.md/GEMINI.md/.agents/rules are cumulative. 24 KB per file, with a 20k-token always-on budget.
- [Antigravity: Customization discovery](https://antigravity.google/docs/customization-discovery/): the .agents/ layout, and ~/.agents/skills is read globally. Workflows are deprecated in favour of skills.
- [Antigravity: Skills](https://antigravity.google/docs/skills.md): frontmatter, progressive disclosure, and a 20k-token budget shared with MCP and subagents.
- [Antigravity: MCP](https://antigravity.google/docs/mcp.md): mcp_config.json, serverUrl, lazy tools by default, enabledTools, and 5 min/3 min timeouts.
- [Antigravity: CLI best practices](https://antigravity.google/docs/cli/best-practices): verification loops, toolPermission modes, and /rewind, /fork, -p.
- [Google codelab: Antigravity skills](https://codelabs.developers.google.com/getting-started-with-antigravity-skills): official skill-authoring walkthrough.
- [Google codelab: agents.md + skills pipelines](https://codelabs.developers.google.com/autonomous-ai-developer-pipelines-antigravity): shows the older workflows model, which is likely outdated.
- [dev.to: rules, skills and workflows](https://dev.to/malloc72p/antigravity-getting-the-most-out-of-agentic-coding-with-rules-skills-and-workflows-54pb): community guide. Its 12k-character rule cap is outdated.

## Claude Code and Codex (for the sync matrix)
- [Claude Code: Memory](https://code.claude.com/docs/en/memory): reads AGENTS.md only when there's no CLAUDE.md or CLAUDE.local.md. Has 4 project-instruction modes. Auto memory loads 200 lines/25 KB.
- [Claude changelog: reads AGENTS.md](https://claude.com/changelog/claude-code-reads-agents-md): GA on Sep 18, 2026 in v2.1.277+.
- [Claude Code: Skills](https://code.claude.com/docs/en/skills): skills load only from .claude/skills paths. Each listed skill costs context every turn.
- [Claude Code: MCP](https://code.claude.com/docs/en/mcp): tool search is on by default (ENABLE_TOOL_SEARCH, alwaysLoad). 25k output cap, ${VAR} expansion, and timeouts.
- [Codex: AGENTS.md](https://learn.chatgpt.com/docs/agent-configuration/agents-md): override > AGENTS.md > fallbacks, one file per directory, 32 KiB total.
- [Codex: Skills](https://developers.openai.com/codex/skills): .agents/skills from repo to root, plus ~/.agents/skills. Same-name skills aren't merged.
- [Codex: MCP](https://learn.chatgpt.com/docs/extend/mcp.md?surface=cli): startup 10s and tool 60s defaults, enabled_tools, `codex mcp login`. No tool search.
- [Codex: Memories](https://learn.chatgpt.com/docs/customization/memories.md?surface=app): off by default, generated in the background. Rules belong in AGENTS.md.
- [OpenAI forum: ~/.agents/skills not discovered](https://community.openai.com/t/local-skills-in-agents-skills-are-no-longer-discovered-in-new-codex-sessions/1379522): a single April 2026 regression report, unconfirmed.
- [claudeissues: user-level .agents/skills request](https://claudeissues.com/issue/66352-feature-support-user-level-agents-skills-discovery-for-cross-agent-single-source): closed, but unclear whether it shipped.

## Cross-tool sync tools and standards
- [agents.md](https://agents.md/): open spec now under the Agentic AI Foundation. The nearest file wins.
- [rulesync](https://github.com/dyoshikawa/rulesync): about 82 targets including Devin, Antigravity and Hermes. Covers rules, MCP, skills, hooks and permissions, with a global mode.
- [rulesync on DeepWiki](https://deepwiki.com/search/6090a185-21d4-4bcf-ab80-08a11aa4d075): feature matrix and caveats, such as `--delete` removing unowned skills.
- [Ruler](https://github.com/intellectronica/ruler): concatenates .ruler/*.md for 30+ agents. No Devin, and uses legacy .agent/ paths for Antigravity.
- [Ruler on DeepWiki](https://deepwiki.com/search/52875409-0c3c-4244-9866-1831d34816e9): MCP merge, revert, and nested mode is experimental.
- [developertoolkit: AGENTS.md, Ruler and rulesync](https://developertoolkit.ai/en/ecosystem/frameworks/rules-sync/): third-party comparison. Ruler for many agents with simple rules.
- [dev.to: syncing rules without drift](https://dev.to/pederaa/how-to-sync-cursor-rules-claudemd-and-agentsmd-across-projects-without-config-drift-23f8): a community write-up on drift.
- [vercel-labs/skills on DeepWiki](https://deepwiki.com/search/480a72bc-33a0-45d5-b2c7-f913f6914cf7): one canonical .agents/skills with symlinks, a lockfile, and per-agent paths.
- [vercel-labs/skills issue 693](https://github.com/vercel-labs/skills/issues/693): reports that Claude doesn't find ~/.agents/skills.
- [Spec Kit integrations](https://github.github.com/spec-kit/reference/integrations.html): about 30 agents. Installing several integrations in one project needs `--force`.
- [Spec Kit on DeepWiki](https://deepwiki.com/search/c85f2f21-3c39-4aca-9f66-750ed798e737): per-agent output paths. Codex and agy share .agents/skills.

## Evidence on context files
- [Evaluating AGENTS.md (arXiv 2602.11988)](https://arxiv.org/abs/2602.11988): context files raised cost by more than 20%. LLM-written ones slightly hurt, human-written ones gave about +4%. Keep them minimal.
- [AGENTS.md efficiency study (arXiv 2601.20404)](https://arxiv.org/html/2601.20404v2): measures runtime and token effects on real PRs. Numbers not extracted.

## Setup and dotfiles repos
- [cypher0n3/dotagents](https://github.com/cypher0n3/dotagents): ~/.agents canonical, symlinks into 7 tools, and Hermes external_dirs.
- [faruzzy/ai-dotfiles](https://github.com/faruzzy/ai-dotfiles): Claude, Codex and agy from one AGENTS.md. Merges configs and registers MCP via the CLIs.
- [pnwilly/dotfiles](https://github.com/pnwilly/dotfiles): a safe installer with dry-run, uninstall and ownership tracking.
- [lujoki/dotfiles](https://github.com/lujoki/dotfiles): one AGENTS.md linked into 6 tools. Returned 404 when fetched.
- [gabriel-rodin/dotfiles](https://github.com/gabriel-rodin/dotfiles): links into ~/.claude, ~/.codex and ~/.agents. Not fetched.
- [kristalynn-devv/dotfiles](https://github.com/kristalynn-devv/dotfiles): Claude-centric. Keeps rationale outside the loaded context.
- [freekmurze/dotfiles](https://github.com/freekmurze/dotfiles): a link-agent-skills helper for Codex. Not fetched.
- [FerroxLabs/agents-md](https://github.com/FerroxLabs/agents-md): a drop-in, tool-neutral AGENTS.md. Its symlink advice is dated.
- [obra/superpowers on DeepWiki](https://deepwiki.com/search/a5d7b859-e8cf-42c8-abe1-19bb6126d4b9): native plugins for each harness. The session-start bootstrap costs tokens.
- [BMAD-METHOD on DeepWiki](https://deepwiki.com/search/aeb40fbd-1fd8-4797-a901-028a0883b160): per-tool skill install plus _bmad/. Heavy for solo projects.
- [claude-code-templates on DeepWiki](https://deepwiki.com/search/6d298768-675e-4885-80ea-ab676a3ef7de): large catalog, Claude-centric, so review the hooks.
- [wshobson/agents on DeepWiki](https://deepwiki.com/search/5a64d08a-050c-4f5c-bb5d-bb1d16ac0f61): about 80 granular Claude plugins, so you load only what you install.
- [trailofbits/claude-code-config on DeepWiki](https://deepwiki.com/search/4bc6b221-8978-456e-85ac-ba42fe7b660c): security defaults. Only Context7 and Exa are global, and it warns about repo .mcp.json files.

## Memory
- [Hermes: Persistent memory](https://hermesagent.com/docs/user-guide/features/memory): MEMORY.md 2,200 and USER.md 1,375 chars as a frozen snapshot. Don't store what's already in context files.
- [Hermes: Context files](https://hermesagent.com/docs/user-guide/features/context-files): first match wins (.hermes.md > AGENTS.md > CLAUDE.md). Includes an injection scan.
- [Hermes: Import from other agents](https://hermesagent.com/docs/user-guide/import-from-other-agents): `import-agent --sync` copies CLAUDE.md and AGENTS.md into memory, which risks duplication.
- [Hermes docs index](https://hermes-agent.nousresearch.com/docs/llms.txt): map of the memory, skills and MCP pages.
- [MemPalace repo](https://github.com/MemPalace/mempalace): local palace memory, 96.6% R@5 on LongMemEval in raw mode.
- [MemPalace critique (arXiv 2604.21284)](https://arxiv.org/abs/2604.21284): the score comes from verbatim storage and embeddings, not the palace structure.
- [MemPalace on PyPI](https://pypi.org/project/mempalace/): beware of clone repos.
- [Unblocked: memory for coding agents compared](https://getunblocked.com/blog/memory-mcp-servers-compared/): 11 of 12 memory+agent pairs didn't beat no-memory. Vendor-biased, with inconsistent dates.
- [hjarni: best MCP memory servers](https://hjarni.com/blog/best-mcp-memory-server): local options (server-memory, Basic Memory) vs hosted (mem0).
- [vectorize: memory MCP compared](https://vectorize.io/articles/memory-mcp): overview of 6 memory MCPs for Claude Code.
- [claude-obsidian review](https://zby.github.io/commonplace/agent-memory-systems/reviews/claude-obsidian/): hot.md → index.md → bounded pages read path.
- [mindstudio: Claude Code vs Codex on an Obsidian second brain](https://www.mindstudio.ai/blog/claude-code-vs-codex-obsidian-second-brain-agent): sharing one vault through the same MCP entry in both tools.
- [dev.to: Codex memory with Obsidian](https://dev.to/shilpamitra/how-to-set-up-persistent-memory-for-codex-using-obsidian-3-approaches-383l): three approaches, including Basic Memory.

## MCP cost
- [Simon Willison: too many MCPs](https://simonwillison.net/2025/Aug/22/too-many-mcps/): GitHub MCP was about 55k tokens in Aug 2025.
- [dev.to: the real MCP context tax](https://dev.to/paveltkachenk0/the-real-mcp-context-tax-isnt-the-schemas-its-the-responses-20g1): measured the GitHub default at about 10.9k tokens. Responses cost more than schemas.
- [dev.to: audit of 11 MCP servers](https://dev.to/0coceo/i-audited-11-mcp-servers-22945-tokens-before-a-single-message-31e): about 22.9k tokens before the first message.
- [Unblocked: GitHub MCP token cost](https://getunblocked.com/blog/github-mcp-token-cost/): allowlisting tools cuts about 90% (vendor claim).
