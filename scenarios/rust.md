# Rust (including Tauri)

**Pull in**
- `AGENTS.md` commands: `cargo check`, `cargo test`, `cargo test name`, `cargo clippy -- -D warnings`, `cargo fmt`. For Tauri, also the frontend commands and `cargo tauri dev`.
- A verify script: `cargo fmt --check && cargo clippy -- -D warnings && cargo test`.
- rust-analyzer LSP plugin (already installed globally).
- Optional: `cargo fmt` hook on edited `.rs` files.

**Skip**
- MCP servers. The CLI covers everything.

**Traps seen before**
- Parallel agents sharing one `CARGO_TARGET_DIR` ran another branch's tests. Give each worktree its own target dir.
- Orchestrator agents editing source directly. live-presenter guards this with a PreToolUse hook (`guard-orchestrator-edits.py`). Copy that if using an orchestrator.
