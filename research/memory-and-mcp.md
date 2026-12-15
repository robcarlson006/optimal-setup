# Memory across sessions, and MCP hygiene

Researched 2026-12-15.

## Part A: Memory

### A1. What each memory system is

| System | Where it lives | What loads automatically | Who writes it |
|---|---|---|---|
| **Claude Code auto memory** | `~/.claude/projects/<repo>/memory/MEMORY.md` + topic files, per git repo (shared by worktrees), machine-local | first **200 lines or 25 KB** of MEMORY.md at session start; topic files read on demand | Claude ([docs](https://code.claude.com/docs/en/memory)) |
| **Codex memories** | `$CODEX_HOME/memories_v2/` (or `memories/` if it already exists) | injected when `memories.use_memories`; size not documented | background extraction from eligible idle chats; off by default (`[features] memories = true`), not available in EEA/UK/CH ([docs](https://learn.chatgpt.com/docs/customization/memories.md?surface=app)) |
| **Hermes Agent** | `~/.hermes/memories/MEMORY.md` (2,200 chars) + `USER.md` (1,375 chars); sessions in SQLite FTS5 `~/.hermes/state.db`; skills in `~/.hermes/skills/` | frozen snapshot of the two files at session start; `session_search` on demand | Hermes ([memory docs](https://hermesagent.com/docs/user-guide/features/memory)) |
| **Obsidian vault + hot.md** | `hot.md` (newest-first log) + `wiki/` (distilled) | only what the agent is told to read (CLAUDE.md rule) | the user's rule + Hermes cron distill |
| **MemPalace** | local ChromaDB + "palace" metadata | via MCP tools on demand | the agent, through MCP ([repo](https://github.com/MemPalace/mempalace)) |
| **MCP memory servers** | varies: reference `server-memory` (local KG), Basic Memory (markdown files, Obsidian-compatible), mem0 (hosted) | on-demand tool calls (plus tool-schema cost) | the agent ([comparison](https://hjarni.com/blog/best-mcp-memory-server)) |

Notes:

- **Codex memories:**
  - Configurable with `memories.generate_memories`, `memories.use_memories`, `memories.disable_on_external_context` (keeps chats that used MCP or web search out of generation), `extract_model` and `consolidation_model`.
  - OpenAI's stated rule: required guidance belongs in AGENTS.md, and memories are "a helpful recall layer". Don't hand-edit them as your main control ([docs](https://learn.chatgpt.com/docs/customization/memories.md?surface=app)).
- **Claude auto memory:**
  - Over-limit content past 200 lines or 25 KB is silently dropped on the next load. Claude gets a reminder to rewrite the index.
  - `autoMemoryDirectory` can relocate it.
  - `CLAUDE_CODE_DISABLE_AUTO_MEMORY=1` turns it off.
  - Memory files are excluded from transcript cleanup ([docs](https://code.claude.com/docs/en/memory)).
- **Hermes:**
  - Rejects exact duplicates and says not to store "information already in context files" (AGENTS.md, SOUL.md).
  - Consolidate once it's past 80% capacity.
  - External providers (Honcho, Mem0, Hindsight, Supermemory…) run *alongside* the built-in files and never replace them ([memory docs](https://hermesagent.com/docs/user-guide/features/memory)).
  - `hermes import-agent claude-code|codex` maps CLAUDE.md, Codex AGENTS.md and `memories/*.md` into Hermes MEMORY.md, and MCP and skills into Hermes config. `--sync` re-imports changed sources (suggested as a daily cron) ([import docs](https://hermesagent.com/docs/user-guide/import-from-other-agents)). **This copies rules into memory. Don't combine it with also loading AGENTS.md as a context file, or the same rules appear twice.**
- **MemPalace:**
  - Claims 96.6% R@5 on LongMemEval (raw mode).
  - An independent paper attributes this to verbatim storage plus ChromaDB's default embeddings, not the palace structure. Its AAAK compression mode regresses to 84.2% ([arXiv 2604.21284](https://arxiv.org/abs/2604.21284), [repo](https://github.com/MemPalace/mempalace)).
  - Many clone repos exist. The official sources are the GitHub org, PyPI and mempalaceofficial.com ([PyPI](https://pypi.org/project/mempalace/)).

### A2. What works and what bloats context

**Works:**

- **Small, always-loaded indexes plus on-demand detail.** Claude's MEMORY.md index → topic files, Hermes's tiny capped files + `session_search`, and the claude-obsidian "hot.md → index.md → bounded pages" read path ([zby review](https://zby.github.io/commonplace/agent-memory-systems/reviews/claude-obsidian/)) all follow this pattern.
- **Rules in rules files, recall in memory.** Both OpenAI and Hermes say this explicitly (links above).
- **Plain markdown you can read and diff:** Basic Memory, Obsidian, Claude auto memory. You can audit and prune it.

**Bloats or misleads:**

- **Long always-loaded files.** Claude truncates MEMORY.md at 200 lines. The AGENTS.md study found more context raised cost by more than 20% without helping ([arXiv 2602.11988](https://arxiv.org/abs/2602.11988)).
- **Memory injected by default.** A vendor-run benchmark summarised by Unblocked found that 11 of 12 memory+agent pairings **failed to beat the memory-off baseline** ([Unblocked](https://getunblocked.com/blog/memory-mcp-servers-compared/); vendor-biased, and its dates are inconsistent).
- **Several memory MCP servers at once.** Each adds tool schemas, and they disagree with each other.
- **Stale facts.** Most systems have no invalidation. Zep's temporal edges are the exception. The rest rely on you pruning (same Unblocked source).

### A3. Avoiding duplicate or conflicting memory between tools

The principle is **one owner per kind of fact.**

| Kind of fact | Single owner | Everyone else |
|---|---|---|
| How to behave (rules, preferences that are really rules) | `~/.agents/AGENTS.md` + repo `AGENTS.md` | read it; never copy into memory |
| Durable cross-tool knowledge about the user and projects | **Obsidian vault `wiki/`** (Hermes-distilled) | read on demand; don't mirror into tool memories |
| Recent work log / handoff | vault `hot.md` (newest first) | tools append one checkpoint; read only the top |
| Tool-local, repo-local learnings (build quirks, test commands) | that tool's auto memory (Claude, Codex) | if it's important for every tool, promote it to the repo `AGENTS.md` |
| Session transcripts / search | each tool's own logs; Hermes `state.db` ingests Claude sessions | don't add a second transcript index |

Concrete rules for this setup:

1. **Pick one semantic memory index or none.**
   - The vault + Hermes is the system of record.
   - `mempalace` (an MCP server in agy) is a second, parallel store, so remove it or make it index only the vault, read-only.
   - Don't add mem0, Basic Memory or `server-memory` on top.
2. **Don't run `hermes import-agent --sync` from Claude or Codex.**
   - It copies CLAUDE.md and AGENTS.md into Hermes MEMORY.md, which then sits beside the same rules in context files and wastes Hermes's 2,200-character budget.
   - Hermes's session-ingestion cron already does the useful part.
3. **Prune Claude auto memory now and then.**
   - The inventory notes that `vault_system` and `project_context` are stale (old vault path).
   - Stale memory is worse than none because it conflicts with the rules.
   - `/memory` opens the folder.
4. **Codex memories:**
   - Leave them off, or enable with `memories.disable_on_external_context = true`.
   - Treat them as Codex-local.
   - Anything that matters goes in AGENTS.md or the vault.
5. **Keep `hot.md` reads bounded.** The user's CLAUDE.md already says "read the newest entries, don't read the whole file", which matches the hot-cache pattern. Give the other tools the same one-line rule through the shared global AGENTS.md, so Codex, agy and Devin also checkpoint to the vault rather than to their own memories.
6. **Keep each memory index under its hard cap:** Claude MEMORY.md ≤200 lines, Hermes ≤80% full, and hot.md trimmed or archived when it grows (only its top section is read).

## Part B: MCP hygiene

### B1. What MCP actually costs

- **Tool schemas.** Measured costs vary a lot by server version and toolset:
  - GitHub MCP: about 55k tokens for 93 tools in Aug 2025 ([Simon Willison](https://simonwillison.net/2025/Aug/22/too-many-mcps/)).
  - About 10.9k for the 43-tool default toolset and about 20.4k with everything enabled, measured with `count_tokens` ([dev.to](https://dev.to/paveltkachenk0/the-real-mcp-context-tax-isnt-the-schemas-its-the-responses-20g1)).
  - 11 servers came to about 22.9k ([dev.to](https://dev.to/0coceo/i-audited-11-mcp-servers-22945-tokens-before-a-single-message-31e)).
  - These are individual measurements, not benchmarks.
- **Tool responses** are often the bigger tax (same Tkachenko post). Claude caps MCP output at 25k tokens by default (`MAX_MCP_OUTPUT_TOKENS`), warns above 10k, and spills text results over 50k characters to a file ([Claude MCP docs](https://code.claude.com/docs/en/mcp)).

### B2. Deferred loading, per tool

| Tool | Deferred by default? | Controls |
|---|---|---|
| **Claude Code** | **Yes.** Tool search is on by default and MCP tools are deferred and discovered via ToolSearch. | `ENABLE_TOOL_SEARCH` = unset/`true`/`false`/`auto`/`auto:N` (threshold % of context); per-server `"alwaysLoad": true` for the few tools needed every turn; off when `CLAUDE_CODE_DISABLE_EXPERIMENTAL_BETAS` is set or behind some gateways ([MCP docs](https://code.claude.com/docs/en/mcp)) |
| **Antigravity** | **Yes**, lazy by default | per-tool `eager` flag, `enabledTools`/`disabledTools`, `disabled`; shares the 20k-token customization budget ([MCP docs](https://antigravity.google/docs/mcp.md)) |
| **Codex** | **No documented tool search.** Only lazy *startup* of optional stdio servers that have a cached tool list | `enabled_tools`/`disabled_tools`, `enabled = false` ([Codex MCP](https://learn.chatgpt.com/docs/extend/mcp.md?surface=cli)) |
| **Devin CLI** | not documented | imports Claude's servers; `.devin/mcp_config.json` ([Devin MCP](https://docs.devin.ai/cli/extensibility/mcp/configuration.md)) |

**Codex is where MCP sprawl costs the most, so keep its list the shortest.**

### B3. Global vs per-project (recommendation)

Rule of thumb: a server goes global only if it's (a) useful in most repos, (b) cheap in schema, and (c) has no repo-specific credentials.

| Server (from the user's inventory) | Where | Why |
|---|---|---|
| context7 | **global** (all tools) | library docs everywhere; small; Trail of Bits recommends it globally ([DeepWiki](https://deepwiki.com/search/4bc6b221-8978-456e-85ac-ba42fe7b660c)) |
| deepwiki | **global** (all tools) | read-only GitHub Q&A, 3 tools |
| devin | global in **Claude only** (deferred there); not in Codex | many tools; Codex can't defer them |
| xcode, XcodeBuildMCP | **per project** (iOS/macOS repos) | heavy, platform-specific |
| blender | **per project** | only for 3D work |
| github-mcp-server | **per project**, or drop for `gh` CLI | big schema; `gh` covers most of it at zero schema cost |
| mempalace | **remove** (see A3) | duplicate memory store |
| walletmcppass (Codex) | review / per project | unclear value; credentials |
| claude.ai connectors (Gmail, Drive, etc.) | leave as account connectors | deferred in Claude; don't replicate into other tools |

### B4. Auth and timeouts

- **Secrets:**
  - Never inline them in config. Claude's `.mcp.json` supports `${VAR}` and `${VAR:-default}` ([Claude MCP](https://code.claude.com/docs/en/mcp)), Codex has `bearer_token_env_var` ([Codex MCP](https://learn.chatgpt.com/docs/extend/mcp.md?surface=cli)), and agy has `env`/`headers` ([agy MCP](https://antigravity.google/docs/mcp.md)).
  - The user's agy `mcp_config.json` has an inline GitHub token. Move it.
- **OAuth is per client**, so a server you've logged into in one tool still needs logging into in each of the others:
  - Claude: `/mcp` or `claude mcp login <name>`
  - Codex: `codex mcp login <name>`
  - Devin: `devin mcp login`
  - agy: automatic PKCE, tokens in `~/.gemini/antigravity/mcp_oauth_tokens.json`
- **Timeouts:**

  | Tool | Startup | Per tool call |
  |---|---|---|
  | Claude | `MCP_TIMEOUT` (HTTP default 60s) | `MCP_TOOL_TIMEOUT` (unset ≈ 28h); per-server `timeout` in ms |
  | Codex | `startup_timeout_sec` 10s | `tool_timeout_sec` 60s |
  | agy | 5 min to connect | 3 min; `timeoutSeconds` overrides both |

  Raise Codex's 10s startup for `npx`/`uvx` servers that download on first run, or they'll fail intermittently.
- **Supply chain:** Trail of Bits warns that auto-enabling a repo's `.mcp.json` lets a cloned repo run arbitrary servers. Keep project MCP approval manual ([DeepWiki](https://deepwiki.com/search/4bc6b221-8978-456e-85ac-ba42fe7b660c)).

### B5. Checklist

1. Keep one MCP manifest (`~/.agents/mcp/servers.txt`) and register it via each CLI's `mcp add` (see cross-tool-sync.md). Devin inherits from Claude.
2. Make only context7 and deepwiki global, everywhere. Everything else goes per project.
3. In Codex, set `enabled_tools` on any server with more than about 10 tools.
4. Check `/context` in Claude now and then. Tools should show as deferred.
5. Put all secrets in env vars, and log each tool in separately with OAuth.
