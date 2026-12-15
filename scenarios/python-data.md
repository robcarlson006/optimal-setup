# Python: data, finance, analysis, bots

**Pull in**
- `uv` for env and deps. `AGENTS.md` commands: `uv sync`, `uv run pytest`, `uv run pytest -k name`, `uv run ruff check --fix`, and how to run the main script or notebook.
- Data rules in Traps: where raw data lives (read-only), where outputs go, never commit data dumps or API keys, and which numbers must be cited to a source.
- Deny `.env*` in settings. API keys come from env vars.
- For finance/forecast work, a "show your sources and assumptions" rule. Agents state the date range and data source of every figure.

**Skip**
- Jupyter MCPs unless the project is notebook-first.
- Global docx/xlsx/pdf skills. The built-in app skills handle documents.

**Traps seen before**
- Large outputs and datasets bloating repos (several repos are 17–45 MB). Gitignore `data/`, `outputs/`, `*.parquet`.
