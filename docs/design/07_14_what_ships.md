### What Ships {#sec:what-ships}

**Installer** (a `setup.exe` built from `installer/Install-ArenaMCP.ps1`; extended):

| Piece | Status |
|---|---|
| Arena MCP | **Own repository** (DECIDED). Gains the opt-in write permit and call log, and reads its state from `ARENA_HOME`. Packaged as a Python package; this repo pins a released version (`arena_mcp_version`, which CI copies into `manifest.json`) and the installer builds it into the venv (pending [Spike 4]; pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| `arena-workflows` MCP | New; lives in **this repo** (DECIDED: it holds the code this repo depends on). Second Claude Desktop entry, same venv (pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| Behavior skill `dilon-arena-workflows`, shipped in the existing `dilon-arena-skills` plugin from this repo's marketplace (Owner adds it as an org marketplace, Required, auto-sync); carries a `skill_version`; no definitions | New (pending [Spike 5], deferred (developer's decision 2026-12-03)) |
| Server instructions (short fallback: call `list_workflows` first; relay notices) | New (pending [Spike 1]) |
| Tools: `list_workflows`, `get_workflow`, `save_workflow`, `validate_workflow`, `import_definition`, `export_definition`, `get_sop_revision_text`, `start_run` (incl. dry-run), `claim_run`, `pause_run`, `log_step`, `end_run`, `list_open_runs`, `build_submission`, `send_submission`, `check_update`, `apply_update`, `acknowledge_workflow_change`, `compile_document`, `download_documents`, `find_items`, `find_sops`, `refresh_sop_index`, `health_check` (name not settled) | New (`check_update` and `apply_update`: pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| MCP prompts: Run, Browse, Define, Refine, Validate, Export, Import, Send, Update, Download, Search, SOPs, Health check | New (pending [Spike 1]) |
| Document handler (standard document interaction; reaches Arena only through the Arena MCP), from `dilon-arena-eco-creator/scripts/` | Moved (pending [Spike 7]) |
| Permit-file JSON Schema | Owned by the Arena MCP repo; this repo keeps a pinned copy and validates what it writes against it; no shared code (pending [Spike 4]) |
| Document compiler, vendored from `dilon-tools@2.0.3`; records `vendored_from` | Vendored |
| Compiler dependencies: `pandoc` (the bundled `pandoc.exe`); `python-docx`, `docxcompose`, `pyyaml`, `jinja2`; Word for docx->pdf; post-install `check_deps` | New in installer |
| Outlook COM dependency (`pywin32`) | New in installer (pending [Spike 3]) |
| Workflow schema | New |
| Initial shipped workflows | New; the `setup.exe` includes the current release's `shipped\` (pending [Spike 6], deferred (developer's decision 2026-12-03)) |
| Setup: `%USERPROFILE%\.dilon-arena\`, `config.yaml` (including the Arena MCP launch command, `permit_check` and the path to the bundled `pandoc.exe`), enabling the permit check and audit trail | New (pending [Spike 4]; pending [Spike 7]) |

**How the installer works.** All of it is pending [Spike 6], deferred (developer's decision 2026-12-03):
if the plugin can carry the servers, the installer shrinks to a one-time
setup ([](#sec:plugin-install-test-plan)).

- **Form and who runs it.** A per-user `setup.exe`, built with Inno Setup
  as part of each release. Each user runs it on their own laptop; it needs no
  administrator rights. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Distribution and trust.** The exe is unsigned, so Windows shows
  "Unknown publisher" once. "Dilon Technologies" appears in the installer's
  own wizard and in Add/Remove Programs; the trust signal is that the
  developer sent it. A signing step joins the release if a certificate is
  ever obtained. The release still attaches the exe as an asset, which the
  update notice points at ([](#sec:updates)); in practice the developer sends
  it directly. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Where it installs.** `%LOCALAPPDATA%\Programs\DilonArena\`, with no spaces
  in the path, holds the servers, the venv, the bundled Python, `pandoc.exe`
  and the compiler. An old `%USERPROFILE%\arena-mcp\` is left alone.
  *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **What it bundles.** The full per-user Python installer, run silently
  into a private folder under the install folder with no change to `PATH`.
  Python is always the bundled one: everything the MCP runs (both servers,
  the child Arena MCP, the document compiler, `check_deps`) uses the venv
  built from it, and the laptop's own Python is never searched for or used.
  Every Python package ships as a pinned, hash-checked wheel that CI builds
  into the `setup.exe` (a wheelhouse), so the install needs no internet
  access. The portable `pandoc.exe` comes with its licence text, and its path
  is recorded in `config.yaml`. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **What it checks first.** It stops before copying anything if Claude
  Desktop is not installed, and it handles both the standard and the Microsoft
  Store location of Claude Desktop's config. It supports x64 Windows 10 and 11
  only; ARM is unsupported at first. Word and classic Outlook cannot be
  bundled: a missing one is a warning, not a stop, and the feature that needs
  it (docx to pdf, or the email draft, pending [Spike 3]) says what is missing
  when first used. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Credentials.** A Windows form (built-in Windows Forms, nothing extra
  installed) takes the three Arena values and the user's name, with the secret
  masked. Each user has their own credentials, issued by the Arena
  administrator; the installer never creates or fetches them. They are stored
  in Windows Credential Manager, one entry per Arena environment
  ([](#sec:how-pieces-fit)), never in a file and never through the
  conversation. A **Test login** button explains a failure in plain words: a
  400 means a wrong value; a 401 means the workspace is not Access-Policies
  enabled. A failed test does not stop the install. The installer sets up
  exactly one environment, the production one named in `config.yaml`, and the
  login test uses it; other environments, a sandbox for example, are added
  later by an engineer. When credentials already exist, a "Change Arena
  credentials" box, unticked by default, opens the form with the current
  values and a blank secret meaning "keep". *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Engineering install.** `/NoPermitCheck`, a switch on the same `setup.exe`,
  turns the permit check off, and the installer never asks about it
  interactively. It says that runs on such an install will not count toward
  gates. There are no unattended or silent installs in the first version,
  because the credentials form needs a person. *(DECIDED, pending [Spike 4]; pending [Spike 6], deferred (developer's decision 2026-12-03).)*

**Installer steps** *(provisional, Claude's call: the order changes as the
installer is built; pending [Spike 6], deferred (developer's decision 2026-12-03).)*:

#. Create `%USERPROFILE%\.dilon-arena\logs\` and start `install.log`, which
   never records credentials.
#. Check Claude Desktop and the machine, and check for Word and Outlook
   (warnings only).
#. Copy the code, the wheelhouse and the release's `shipped\` definitions;
   install the bundled Python and put `pandoc.exe` in place.
#. Build the venv from the wheelhouse.
#. Collect the Arena credentials into Credential Manager, or keep the
   existing ones.
#. Run the login test.
#. Create the rest of `%USERPROFILE%\.dilon-arena\` ([](#sec:storage-layout))
   and write `config.yaml`.
#. Register both servers with Claude Desktop (pending [Spike 7]).
#. Run `check_deps`, and ask the user to close and restart Claude Desktop.

**Re-running, upgrading, failing, uninstalling.**
*(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*

- **Re-run** (this is how server code updates, [](#sec:updates)): replaces the
  code, the venv and the packages, and writes the new definitions into
  `shipped\`; keeps the existing credentials; never touches the rest of
  `.dilon-arena\`, so the user's local workflows, runs and claims survive. The
  installer carries no workflow logic. At its next start the server sees that
  `shipped\` changed and runs the apply-time rules in [](#sec:updates)
  (archive the local version, keep `acknowledged\`, offer a submission).
  *(DECIDED.)*
- **Upgrade from an older install.** If `%USERPROFILE%\arena-mcp\` exists and
  `ARENA_HOME` does not, the installer reads the old `.env` and
  `environments.local\*.json`, stores their secrets in Credential Manager, and
  copies only the non-secret fields to `ARENA_HOME`. After a successful login
  test it offers to delete the old plaintext files, with the default yes.
  Until then the old folder stays, so a failed upgrade leaves the old install
  working. *(DECIDED.)*
- **Failure.** There is no rollback. The installer is safe to run again and
  writes a plain-language `install.log` in `.dilon-arena\logs\`, created first
  so that a failure in the earliest steps is still recorded. It says which
  step failed and what to do. Registration is the last step that changes
  Claude Desktop, so a failed install never leaves servers registered that
  cannot start. *(Claude's call.)*
- **Uninstall** (Add/Remove Programs): removes the program files, the venv,
  the bundled Python and its own Add/Remove entry, `pandoc.exe`, and only the
  two Claude Desktop entries the installer added (`arena` and
  `arena-workflows`), leaving other servers alone, then asks for a restart.
  Two boxes: one deletes the Credential Manager secrets and is ticked by
  default; the other deletes the user's workflows, run records and other data
  in `.dilon-arena\` and `.arena-mcp\` and is unticked by default.
  *(DECIDED.)*

**Open item (not decided):** the release is public, so shipping `pandoc.exe`
in it redistributes a GPL-licensed program. Whoever signs off the first
release confirms the licence notice that goes with it. *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*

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
