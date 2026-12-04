### What Ships {#sec:what-ships}

**Installer** (`installer/Install-ArenaMCP.ps1`; extended):

| Piece | Status |
|---|---|
| Arena MCP | **Own repository** (DECIDED). Gains the opt-in write permit and call log, and reads its state from `ARENA_HOME`. Packaged as a Python package; this repo pins a released version (`arena_mcp_version` in `manifest.json`) and the installer builds it into the venv (pending [Spike 4]; pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| `arena-workflows` MCP | New; lives in **this repo** (DECIDED: it holds the code this repo depends on). Second Claude Desktop entry, same venv (pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| Behavior skill `dilon-arena-workflows`, shipped in the existing `dilon-arena-skills` plugin from this repo's marketplace (Owner adds it as an org marketplace, Required, auto-sync); carries a `skill_version`; no definitions | New (pending [Spike 5], deferred (developer's decision 2026-12-03)) |
| Server instructions (short fallback: call `list_workflows` first; relay notices) | New (pending [Spike 1]) |
| Tools: `list_workflows`, `get_workflow`, `save_workflow`, `validate_workflow`, `import_definition`, `export_definition`, `get_sop_revision_text`, `start_run` (incl. dry-run), `claim_run`, `pause_run`, `log_step`, `end_run`, `list_open_runs`, `build_submission`, `check_update`, `apply_update`, `acknowledge_workflow_change`, `compile_document`, `download_documents`, `find_items`, `find_sops`, `refresh_sop_index` | New (`check_update` and `apply_update`: pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| MCP prompts: Run, Browse, Define, Refine, Validate, Export, Import, Send, Update, Download, Search, SOPs | New (pending [Spike 1]) |
| Document handler (standard document interaction; reaches Arena only through the Arena MCP), from `dilon-arena-eco-creator/scripts/` | Moved (pending [Spike 7]) |
| Permit-file JSON Schema | Owned by the Arena MCP repo; this repo keeps a pinned copy and validates what it writes against it; no shared code (pending [Spike 4]) |
| Document compiler, vendored from `dilon-tools@2.0.3`; records `vendored_from` | Vendored |
| Compiler dependencies: `pandoc`; `python-docx`, `docxcompose`, `pyyaml`, `jinja2`; Word for docx->pdf; post-install `check_deps` | New in installer |
| Outlook COM dependency (`pywin32`) | New in installer (pending [Spike 3]) |
| Workflow schema | New |
| Initial shipped workflows | New; the installer zip includes the current release's `shipped\` (pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| Setup: `%USERPROFILE%\.dilon-arena\`, `config.yaml` (including the Arena MCP launch command and `permit_check`), enabling the permit check and audit trail | New (pending [Spike 4]; pending [Spike 7]) |

**Developer-only (repo):** release tooling, tests, this spec history.

**Plugin dependencies (checked 2026-12-03):** `plugin.json` and marketplace
entries can declare plugin-level `dependencies` (name, optional semver
range, cross-marketplace targets allow-listed with
`allowCrossMarketplaceDependenciesOn`; versions resolve against git tags
`<plugin>--v<version>`). A skill cannot declare a dependency, and the docs
describe the behavior for **Claude Code only**; nothing documents it for
the Desktop Chat tab or Cowork. This design therefore **does not rely on
plugin dependencies**: the document compiler stays vendored in the MCP.
A developer-side Claude Code setup may declare `dilon-tools` as a
dependency without affecting end users.

**What is versioned, and where**

| Thing | Version | Lives in | Changed by |
|---|---|---|---|
| A workflow | `version` (integer revision) | the workflow file | every change ([Refinement](#sec:refinement)) |
| A shipped workflow | its `version` at release; `base: <id>@<version>` on refinements | `shipped\` | the developer, at release |
| A release | release version and definitions version in `manifest.json` | GitHub release (pending [Spike 6], deferred (developer's decision 2026-12-03)) | the developer |
| Server code | `VERSION.txt`; `requires_server` in workflow files | repo | the developer |
| The plugin | `plugin.json` version, kept equal to `VERSION.txt` (`tests/test_version_sync.py`) | repo | the developer |
| The behavior skill | `skill_version`, compared by `list_workflows` (pending [Spike 5], deferred (developer's decision 2026-12-03)) | the skill | the developer |
| Claim file, `run.json`, workflow file | `schema` | each file | when its format changes |
