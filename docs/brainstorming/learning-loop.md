# Brainstorm: Arena workflow learning loop

Started 2026-11-25. Running ideas doc — not a spec. Settled points are marked
**DECIDED**; everything else is a proposal or an **OPEN QUESTION**. When an
idea graduates into an actual design, it moves to a spec and this doc links
to it.

## Why

The skills today encode one engineer's view of Arena (ECO creation, document
standards). Floor operators and reviewers use Arena differently, and their
workflows aren't known to the developer. SOPs will also change over time, and
the skills need to notice when the SOP they implement has moved on.

The goal is a loop: people define and refine workflows locally as they work,
and mature workflows get reviewed and shipped to everyone as defaults.

## Model: regulation -> SOP -> workflow

- **Regulations** are the basis.
- **SOPs** implement regulations within Dilon's tooling and past practice.
  SOPs live in Arena as controlled items (e.g. `SOP-00004 Change Management`,
  category "Standard Operating Procedure").
- **Workflows / forms** implement SOPs — the concrete steps someone actually
  performs in Arena. A workflow should trace back to the SOP clauses it
  carries out.

## Decided so far

- **DECIDED:** Ship *references* to SOPs, never copies. A copy goes stale the
  moment a new revision goes effective (SOP-00004 had Rev 27 in WORKING while
  Rev 26 was effective, as of 2026-11-25).
- **DECIDED:** each SOP a workflow uses pins the revision it was validated
  against, so drift is detectable. *(Shape below is the original sketch —
  superseded by the per-step shape under "Syntax"; kept for history.)*

  ```yaml
  sop_refs:
    - number: SOP-00004          # Arena item number — the stable lookup key
      title: Change Management   # human-readable only, not used for lookup
      validated_rev: "26"        # revision this workflow was checked against
      clauses: ["5.2", "5.4"]    # optional: which parts this workflow implements
  ```

  Lookup: `search_items(number=...)` -> `get_item_revisions` (take the
  EFFECTIVE rev, ignore WORKING) -> `get_item_files` / `get_file_content` when
  the text is actually needed.
- **DECIDED:** Shipped workflows come with the plugin; user-defined workflows
  live in a local folder on each user's machine.
- **DECIDED:** A promotion step turns a mature local workflow into a
  submission for the developer to review and ship as a default.
- **DECIDED (2026-11-25):** Floor operators and reviewers use **Claude
  Desktop only** — no Claude Code, no assumed GitHub access. Consequences:
  - Claude Code plugin marketplace, personal `~/.claude/skills/`, and `gh`
    issue filing are unavailable to them. Today's skill distribution
    (Claude Code marketplace) likely doesn't reach them at all — they get the
    MCP server from the installer but not the skills. (To verify.)
  - The one thing already running on every user's machine is the locally
    installed MCP server (Python, `%USERPROFILE%\arena-mcp`). Proposal: the
    loop's machinery lives **in the server** as tools — workflow store, run
    log, drift check, submission builder — so it works from any MCP client.
  - Settles the architecture fork below in favor of **A (workflows are
    data)**.

## Shareable definitions

**DECIDED (2026-11-25):** Workflows and item definitions are **importable
files** with a shared syntax, so people can share them with each other
without going through the developer.

### File kinds

- **`kind: workflow`** — the steps someone performs in Arena, tied to the
  SOPs they implement, **including the structure and content of the
  documents it produces** (see Documents in workflows).
- ~~`kind: item-type` as a per-document-type skill~~ — **DECIDED
  (2026-11-25): no per-document-type skills.** Most workflows use the same
  document in different ways, so specifying documents generally isn't worth
  it. A general way of interacting with Arena documents is the default; the
  workflow decides the rest.
- ~~`kind: document-types`~~ — **DECIDED (2026-11-25): no document types
  at all.** Replaced by one **standard document interaction** (see Documents
  in workflows) that every workflow uses by default.

## Documents in workflows

**DECIDED (2026-11-25):** Workflows define the document structure they
need — its sections and what should be populated in each. A general
document handler supplies default Arena behavior; the workflow's definition
takes over from there.

Sketch:

```yaml
documents:
  - id: release-wi
    item: WI-00042              # standard document interaction applies
    source: existing            # new | existing | template
    compile: narrative          # narrative | form | none
    sections:
      - id: purpose
        required: true
        populate: |
          One paragraph: what process this WI covers and why it changed.
      - id: procedure
        required: true
        from_steps: [collect-changes]   # content gathered in earlier steps
        populate: |
          Numbered steps, one action each; reference fixture numbers.
steps:
  - id: attach-wi
    documents: [release-wi]     # step uses the document handler for this doc
    ...
```

### Standard document interaction

**DECIDED (2026-11-25):** document types and the per-type
`dilon-arena-document-standard-*` skills go away. Documents are used
differently depending on the workflow, so instead there is **one standard
way the agent interacts with documents in Arena**, which every workflow
uses by default. The workflow owns structure and content.

What the standard covers (drawn from the retiring per-type skills, where
these rules are already identical across types):
- **Naming:** file `name` `<Item Number> Rev <Revision>.<ext>`; file `title`
  `<Item Number> <Item Name>`.
- **Revision scheme:** baseline / prototype (`<next>-<letter>`) /
  production.
- **Formats:** docx (non-primary) + pdf (primary), compiled from Dilon
  markdown.
- **Mechanics:** reuse existing Arena file records (Update Edition) rather
  than creating new ones; ask before creating new Arena objects; verify
  before submit.

What the workflow owns: sections, what to populate in each, which steps
supply the content, compile mode.

### The one exception to the standard

**DECIDED (2026-11-25): PL/RE is the only exception** to the standard
document flow. Instead of the usual file-edition release (same item, next
revision), once a completed report exists the next issue is a **new item**
under the same base number with a sequence suffix (`PL-00004` ->
`PL-00004-01`; `RE-00023` -> `RE-00023-02`).

Considered and ruled out as exceptions (2026-11-25):
- **RK (xlsx only) and TF (diagram source exported to pdf):** just a
  different file being uploaded. File type isn't a meaningful difference;
  the workflow declares which file(s) it produces and `compile: none` where
  there's no compile step.
- **DD-SO / DD-DI (no letter on full release):** this *is* the standard
  scheme — full releases are numeric, prototypes carry `<next>-<letter>`.
  Listed as an exception by mistake.

**Values that differ for every type** (not exceptions — a lookup):
| Prefix | File category |
|---|---|
| FO | Form |
| WI | Work Instructions |
| QCP | Quality Procedure |
| FTP | Manufacturing Procedure |
| PL | Plan |
| RE | Report |
| NTF | Regulatory |
| TF | Technical File |
| RK | Risk |
| DD-SO | Design Document (SAD/SDD), otherwise case by case |
| DD-DI | case by case, usually a requirements category |

Each prefix also maps to a change Affected-Items picklist value (several
are flagged unconfirmed in the current skills).

**DECIDED (grilling round 1):** category and picklist value are defined per
workflow, when the document is defined — not in the standard. The dissent
below is kept for the record.

### Dissent (narrowed 2026-11-25): where the prefix map lives (proposed by Claude)

File category and the change's Affected-Items picklist value aren't file
type differences — they're Arena fields every upload must set, and they
differ by prefix (table above). They have to live somewhere:
- **In the standard (proposed):** one prefix -> category/picklist table
  inside the standard document interaction; workflows can't override it.
- **In each workflow:** two workflows touching WI can end up filing WIs
  under different categories — the same inconsistency the NTF standard
  already documents for legacy NTFs, unnoticed until an audit.

The PL/RE reissue rule is in the same position: it's about the item, not
how a workflow uses it, so it belongs in the standard too.

### Trust levels (proposed)

Peer sharing without review is allowed, but it is labeled, so a vetted
workflow can't be confused with a draft:

| Level | Meaning | Reviewed by developer? |
|-------|---------|------------------------|
| `local` | Written on this machine | No |
| `shared` | Imported from a peer | No — shown as unreviewed |
| `shipped` | Released as a default with the server/plugin | Yes |

**DECIDED (2026-11-25):** Promotion (`shared` -> `shipped`) is the only
point the developer is involved. Creating and testing workflows happens
without the developer. Consequence: the run evidence attached to a promotion
submission has to be strong enough to accept a workflow *without* the
developer re-testing it — which is what makes usage data (below) necessary.

## Usage data (proposed)

Goal (from the developer): insight into how everyone uses the tool, and
easier distribution. Usage data also directly feeds the promotion criteria
(distinct users, successful runs, corrections per step).

- **DECIDED (2026-11-25): SharePoint is the central store**, not GitHub.
- **Proposed:** use a SharePoint document library **synced to each machine
  by the OneDrive client**, so the MCP server just writes files to a local
  synced path — no Graph API auth or per-user setup in the server. The same
  library can host the `shared` definitions, which also answers where people
  find each other's workflows. Suggested layout:
  `<library>\runs\` (minimal run records), `<library>\definitions\shared\`,
  `<library>\submissions\` (promotion hand-off).
- **Rejected: GitHub as the store.** Floor users have no GitHub
  accounts, so every install would need an embedded write token anyone
  could extract; and run logs would push Arena content (part numbers, ECO
  text, design details) to GitHub.
- **Proposed instead:** central collection of **minimal** run records into
  a Microsoft 365 location floor machines already reach (e.g. a SharePoint
  list or folder). Record shape: workflow id + version, trust level, step IDs
  reached, outcome (released / canceled / abandoned), correction count per
  step, pseudonymous user ID, timestamp. **No Arena content.**
- The local run log keeps full detail; only the minimal record leaves the
  machine.
- Tracking each person's usage needs to be disclosed; check with HR/quality
  before enabling.

### Syntax: step IDs + guidance text (option C), encoded as YAML

**DECIDED (2026-11-25):** Option C — every step has a stable ID plus free
guidance text for the judgment calls SOPs require. End users never read or
edit these files directly (Claude writes them via interview), so the
encoding is **pure YAML**; human readability is not a requirement.

```yaml
kind: workflow
id: floor-nc-report
description: >-          # one line: what it does, matched on meaning
  Open a nonconformance report for a failed part or lot on the floor.
triggers:                # example phrasings, not exact-match strings
  - "file an NCR"
  - "this part failed inspection"
  - "log a nonconformance for lot 1234"
not_for:                 # negative triggers, to separate look-alike workflows
  - "supplier corrective action (use scar-request)"
version: 3
trust: shared            # local | shared | shipped
author: <name>
sops:                    # one pinned revision per SOP, for the whole workflow
  SOP-00004: {validated_rev: "26"}
  SOP-00012: {validated_rev: "08"}
allowed_tools: [search_items, get_item, create_quality_process]
steps:
  - id: identify-part
    sop_refs: []         # explicitly no SOP behind this step (setup)
    guidance: |
      Ask which part number and lot. Look it up; confirm the effective rev
      with the user.
  - id: open-ncr
    sop_refs:            # a step can implement clauses from several SOPs
      - {sop: SOP-00012, clauses: ["6.1"]}
      - {sop: SOP-00004, clauses: ["5.2"]}
    guidance: |
      ...
```

**DECIDED (2026-11-25): workflow files carry trigger phrases at the top**,
so the runner can find which workflow the user wants. Proposed details:
- `triggers` are **examples**, matched by meaning alongside `description`
  (the way `SKILL.md` descriptions work), not exact strings.
- `not_for` lists look-alike requests this workflow should *not* take, with
  a pointer to the right workflow where known.
- **Collisions:** on a tie, higher trust wins (`shipped` > `shared` >
  `local`; a user's own local overlay of a shipped workflow counts as that
  workflow). `validate_workflow` warns when a workflow's triggers overlap
  another's; Define's duplicate check uses the same comparison.
- **Triggers learn:** the local run log records the phrase the user said,
  which workflow matched, and whether the user corrected the match. Those
  become proposed trigger additions during refinement. The phrases stay in
  the **local** log only (they can contain Arena details); the central
  record carries only a "match corrected" count.

**DECIDED (2026-11-25): SOP references are per step.** A workflow is a
combination of several SOPs; each step can implement clauses from zero, one,
or many of them.

- The **revision pin lives once, at workflow level** (`sops:`), not on each
  step — otherwise steps referencing the same SOP can drift out of agreement
  about which revision the workflow was checked against. (Proposed.)
- Validator rules (proposed): every step `sop_refs` entry must name an SOP
  in `sops:`; every SOP in `sops:` must be referenced by at least one step;
  `sop_refs: []` is allowed but must be explicit.
- Payoffs: the drift check flags only the steps tied to the SOP that
  changed; correction hotspots map to SOP clauses, showing which clauses
  are hard to follow in practice.

Note: going all-YAML does **not** mean option A. A's problem was a fixed
step vocabulary (one step = one tool); C keeps free guidance text per step.

Why C over the alternatives:
- **A (strict YAML, fixed step vocabulary)** — easiest to validate, but too
  rigid for the judgment calls SOPs require, and every new step type would
  need a server release.
- **B (markdown + frontmatter, free prose)** — expressive, but corrections
  and run outcomes have no step to attach to, so the refiner and promotion
  criteria have nothing concrete to count.
- **C** keeps B's readability and gives every step an ID the run log and
  refiner can point at.

### Safety rules for imported files (proposed)

An imported workflow is instructions Claude follows with Arena write access,
so the safety can't depend on Claude being careful:
- **Server-enforced tool allowlist.** While a workflow is active, the MCP
  server refuses any tool not in its `allowed_tools`. (Needs design: how the
  server knows which workflow is active.)
- **Never-allowed tools below `shipped`.** `local`/`shared` workflows may not
  list `force_approve_change`, `force_reject_change`, or `delete_*` tools at
  all; the validator rejects the file.
- **Import preview.** On import, show the user the workflow's trust level,
  author, SOP refs, and every write tool it can call, and require a yes.
- **Validator on import.** Frontmatter schema, unique step IDs, SOP refs
  resolvable in Arena.

## Early proposals (all since settled)

- Local folder outside the plugin directory -> settled as
  `%USERPROFILE%\.dilon-arena\` (see Installed layout).
- Promotion gated on correctness, not raw usage -> settled (see Promotion
  detector thresholds; "canceled" now counts as success per round 4).
- Arena routing as the backstop; no force approve/reject below `shipped` ->
  settled (see Safety rules for imported files).
- On SOP drift: warn and flag -> superseded: divert to SOP review before any
  step runs.

## Skill manifest (draft)

What the loop needs, by role in the loop. "New" = doesn't exist yet.

| # | Piece | Kind | Role in the loop | Notes |
|---|-------|------|------------------|-------|
| 1 | Definition file format | Spec + validator (new) | Defines `kind: workflow` files (YAML): id, version, trust, author, `sops`, `allowed_tools`, `outcome`, `documents`, steps with IDs and `sop_refs`, changelog | Everything else depends on this. Syntax decided: option C (see Shareable definitions). |
| 1a | Import / export | MCP tools (new) | `import_definition` (validate + preview + trust label) and `export_definition` for sharing | Enforces the safety rules for imported files. |
| 2 | `dilon-arena-workflow-runner` | Skill (new) | Finds the right workflow (shipped or local), checks its `sop_refs` against effective revisions, executes the steps, logs the outcome | Delegates to existing skills (e.g. `dilon-arena-eco-creator`) rather than duplicating them. |
| 3 | `dilon-arena-workflow-definer` | Skill (new) | Interviews a user into a new local workflow; requires SOP references | Generalizes the pattern `dilon-arena-document-standard-definer` already uses for document types. |
| 4 | `dilon-arena-workflow-refiner` | Skill or runner sub-step (new) | Captures corrections the user made during a run back into the local workflow, with a changelog entry | OPEN: explicit ("refine this workflow") vs. offered automatically at end of a run. |
| 5 | Promotion detector | Scheduled job on developer's machine (new) | Reads central run records, applies thresholds, opens a GitHub issue per candidate | Only the developer touches GitHub. See Promotion detector. |
| 6 | Validate workflow | MCP server tool (new) | Syntax + SOP currency check, once before execution | Absorbs the former SOP drift check. See Validate workflow. |
| 6a | SOP review | Behavior + server support tools (new) | Diffs SOP revisions, checks compliance (including new uncovered clauses), proposes a refinement, stores one shared review per revision change | Opens an `sop-review` issue immediately. |
| 7 | Run log | Local data store (new), written by an MCP tool | Records each run's workflow, version, user, outcome, and corrections — the evidence promotion uses | Under the local folder, e.g. `...\.dilon-arena\runs\`. |
| 8 | Developer intake | Process doc (new) | How a submission becomes a shipped workflow: review, tests, version bump, release | Extends `RELEASING.md` / `docs/requirements/README.md`. |

Given the Claude Desktop-only audience, rows 1, 1a, 6 and 7 are proposed as
**MCP server tools** (full list under What ships) rather than Claude Code
skills — tested with the existing `respx` suite. Row 5 runs on the
developer's machine. Rows 2–4 and 6a are behavior instructions delivered
through the server's instructions and MCP prompts.

Existing skills, reframed under this model:
- `dilon-arena-eco-creator` / `-eco-canceler` -> shipped workflows; their
  scripts become the general Arena plumbing the document handler and
  runner call.
- `dilon-arena-document-standard-*` -> retired. The rules common to all
  types become the standard document interaction; content/structure rules
  move into workflows; the PL/RE reissue rule and the prefix map go into the
  standard (pending the dissent in Documents in workflows).
- `dilon-arena-document-standard-definer` -> retired; the workflow definer's
  document-structure interview replaces it.

## Architecture fork: are workflows skills, or data?

**Resolved toward A** once the audience was confirmed as Claude Desktop only
(see Decided). Kept here for the record.

- **A. Workflows are data files** read by the runner skill. One skill to
  maintain; workflows are easy to validate and diff. But a local workflow
  never auto-triggers on its own — the runner's description has to catch
  everything.
- **B. Workflows are skills.** Local workflows go in the user's personal
  skills folder (`~/.claude/skills/`), which already survives plugin updates
  and triggers on its own description. Promotion = moving a skill into the
  plugin repo. But skills are prose, harder to validate, and every workflow
  re-states the SOP-check boilerplate.
- **C. Hybrid:** workflows are data, plus a thin generated skill stub per
  workflow so it can trigger. More moving parts.

## What ships (proposed)

Two release channels, because they change at different speeds:

### 1. The installer (server code — changes rarely, needs a re-run)

Delivered by `installer/Install-ArenaMCP.ps1` to `%USERPROFILE%\arena-mcp`.

| Piece | Status | Notes |
|---|---|---|
| **Arena MCP server** (`arena_mcp/` package, `arena_mcp_server.py` entrypoint) | Exists | Raw Arena REST tools, unchanged in role: no Dilon policy in the REST layer. |
| **Server instructions** | New | The Desktop entry point: tells Claude to call `list_workflows` before any Arena task, and how trust levels work. |
| **Loop tools in the server** | New | `list_workflows`, `get_workflow`, `save_workflow`, `import_definition`, `export_definition`, `validate_workflow` (syntax + SOP currency), SOP review support (`get_sop_revision_text`, `save_sop_review`), `start_run` (with a read-only dry-run mode) / `log_step` / `end_run`, central record sync. |
| **Allowlist enforcement** | New | Server-side: while a run is active, refuse tools outside the workflow's `allowed_tools`. |
| **MCP prompts** | New | One per visible entry point (Run / Browse / Define / Refine / Share / Export / Import), so they show in Desktop's prompt picker. |
| **Document handler + Arena plumbing** | Moved | Today's `skills/dilon-arena-eco-creator/scripts/` (GUID resolution, revision numbering, file-attach decision, docx->pdf conversion, document verification, submit/route) move into the server as the general document handler. |
| **Document compiler** | Vendored (new here) | **DECIDED (2026-11-25): ships with this install.** Narrative compiler from `dilon-tools` (`generate_dilon_doc.py`, `step_numbering.py`, `read_docx_sizes.py`, `check_deps.py` — vendored from `dilon-tools@2.0.3`) plus the form compiler, exposed as server tools (`compile_document`). Proposed: vendor a pinned copy and record `vendored_from: dilon-tools@<version>` so drift from the source repo is visible, since floor machines can't pull from GitHub. |
| **Compiler dependencies** | New in installer | `pandoc` on PATH (installer must install or bundle it); Python packages `python-docx`, `docxcompose`, `pyyaml`, `jinja2` into the server's venv; Microsoft Word for docx->pdf (existing `convert_docx_to_pdf.ps1` uses Word COM). Installer runs `check_deps` as a post-install check. |
| **Definition schema** | New | Schema file the validator uses for `kind: workflow`. |
| **Standard document interaction** | New (from retiring per-type skills) | Default naming, revision scheme, formats and mechanics, as code in the document handler. Includes the PL/RE reissue rule and, pending the dissent in Documents in workflows, the prefix -> category/picklist map. Ships with the server because it is code, not a definition. |
| **Seed definitions** | New | A bundled copy of the initial shipped workflows, used only if the SharePoint `shipped\` folder is unreachable. SharePoint wins whenever present. |
| **Installer setup** | Extended | Existing: venv, Arena credentials, Claude Desktop registration. New: create `%USERPROFILE%\.dilon-arena\`, write `config.yaml` with the synced SharePoint library path. |

### 2. SharePoint `definitions\shipped\` (definitions — changes often, no re-run)

| Piece | Notes |
|---|---|
| Initial shipped workflows | Port of `dilon-arena-eco-creator` (document release ECO) and `dilon-arena-eco-canceler`, the first workflows in the new format. Proves the format before anything else uses it. |
| Every later promoted workflow | Released by the developer after the GitHub review issue. |

Definitions carry their own `version`; they're decoupled from the server's
`VERSION.txt`. A definition can declare the minimum server version it needs
(proposed: `requires_server: ">=X.Y"`) so a new workflow doesn't run against
an older server missing a tool it calls.

### Not shipped

- **Per user, created on their machine:** `definitions\local\`, the full
  run log, Arena credentials (entered at install).
- **Shared between users:** `definitions\shared\` and the central run
  records. These live in SharePoint and come from users, not releases.
- **Developer-only (stays in the repo, Claude Code):** promotion detector,
  release tooling, the test suite, this brainstorm/spec history. The Claude
  Code plugin and marketplace become developer-side only, or are retired
  once the workflows have moved over.

### Compiler (resolved gap)

The compile step originally came from the separate `dilon-tools` Claude Code
plugin, which wouldn't reach Claude Desktop users. **Resolved:** the
compiler ships with this install (see table above). Remaining risk: two
copies of the compiler (here and in `dilon-tools`) drift apart — the
recorded `vendored_from` version makes it visible; deciding which repo owns
the compiler long term is an open question.

## Installed layout (proposed)

Claude Desktop has no skills (absent org provisioning), so the **MCP server
is the entry point**: its server instructions tell Claude to call
`list_workflows` before any Arena task.

```
%USERPROFILE%\arena-mcp\                    <- installer (existing): server code only
%USERPROFILE%\.dilon-arena\
    config.yaml                              <- path to the synced SharePoint library
    definitions\local\*.yaml                 <- this user's own workflows
    runs\*.jsonl                             <- full local run log; never leaves the machine
<OneDrive-synced SharePoint library>\
    definitions\shipped\*.yaml               <- released defaults; read-only except developer
    definitions\shared\*.yaml                <- peer-shared, unreviewed
    runs\*.jsonl                             <- minimal run records (no Arena content)
```

- **Lookup:** `list_workflows` merges all three definition folders and
  returns id, description, trust level; `get_workflow` returns the steps.
- **Shipped workflows are also saved locally.** **DECIDED (2026-11-25):**
  every shipped workflow gets a copy in `definitions\local\`, so users can
  refine released workflows and those refinements can be folded back into
  the shipped version.
- **Single redlined version — DECIDED (grilling round 2), supersedes the
  per-user overlay model:** refinements to a shipped workflow don't live in
  per-user local overlays. There is **one central redlined version** per
  shipped workflow, in SharePoint, and it is the version everyone uses
  (labeled unreviewed). Every further refinement edits that same redline,
  and **each change resets its approval-gate metrics**. The redline keeps
  being refined until the gates are met, then goes to the developer and
  Quality as one `shipped-refinement` issue.
  - The redline records `base: <id>@<shipped version>`.
  - "Only one version is used" must be enforced by the server, not by
    convention — see round 3 questions on concurrency and reset rules.
  - The per-user overlay model (unrefined copies refresh, refined copies
    rebase) is retired with this decision; what the local copy is now for
    is a round 3 question.
- **ID collisions:** only the single redline may carry a shipped id (with
  its `base:` pin). Other `shared` or `local` files may never reuse a
  shipped id, so a peer file can't silently replace a default.
- **Shipped definitions ship via SharePoint, not the installer.** Releasing
  a workflow = placing it in `shipped\`; it reaches everyone on next sync.
  The installer only reruns for server-code changes. Floor users won't
  re-run an installer, so definition releases must not depend on it.

**Growth paths:**
- New workflow: define (interview -> `local\`) -> refine each run (version
  bump) -> share (`shared\`) -> detector flags it (`promotion-candidate`) ->
  developer reviews -> release into `shipped\`.
- Shipped workflow: the single central redline is refined during runs
  (metrics reset on each change) -> gates met -> detector opens
  `shipped-refinement` -> developer + Quality review the diff against
  `base` -> new shipped version; the redline is cleared.

## Entry points and hidden cascade (proposed)

On Claude Desktop, "visible" means what a user can ask for — in plain words,
or as an MCP prompt the server exposes in Desktop's prompt picker. "Hidden"
means what Claude calls on its own as a consequence; the user never invokes
these directly.

### Visible entry points (end users)

| Entry point | User says something like | What it does |
|---|---|---|
| **Run a workflow** | "Create an ECO to release WI-00042 Rev 02", "File an NCR for lot 1234" | Finds the matching workflow and executes it. The main entry point; most users only ever use this. |
| **Browse workflows** | "What can you do in Arena?" | Lists workflows across shipped / shared / local, with trust level. |
| **Define a workflow** | "I need a workflow for receiving inspection" | Interviews the user into a new `local` workflow. |
| **Refine a workflow** | "That step was wrong — fix the workflow" | Edits the user's local version (or forks a shipped one). Also offered automatically at the end of a run that had corrections. |
| **Share a workflow** | "Share my receiving-inspection workflow" | Validates it and copies it to `definitions\shared\`. |
| **Export a workflow** | "Export my receiving-inspection workflow so I can send it to Sam" | **DECIDED (2026-11-25): user-callable.** Validates it and writes a single standalone file the user can email or post in Teams — the counterpart to Import. Unlike Share, nothing is placed in SharePoint. |
| **Import a workflow** | "Import this file" (received outside SharePoint) | Validates, shows the import preview, labels it `shared`. |
| **Validate a workflow** | "Is my workflow still current?" | Syntax + SOP currency check on demand (also runs automatically before every run). Diverts to SOP review on a newer SOP. |

### Developer-only (Claude Code, developer's machine)

| Entry point | What it does |
|---|---|
| **Promotion detector** (scheduled) | Reads central run records, applies thresholds, opens GitHub issues. |
| **Release a workflow** | Takes an approved issue's workflow, sets `trust: shipped`, places it in `definitions\shipped\`, records the release in the repo. |

### Hidden cascade: "Run a workflow"

**DECIDED (2026-11-25): all checking happens once, before execution.**
Once steps start running there is no per-step SOP or validity check — that
was settled by Validate workflow. (The server's tool allowlist stays on
during the run; it isn't a check Claude performs, just a refusal of
out-of-scope tool calls. Per-step *logging* also stays — it records what
happened, it doesn't check anything.)

```
User: "Create an ECO to release WI-00042 Rev 02"
  |
  1. Find workflow ............ list_workflows -> match the request against
  |                             each workflow's description, triggers and
  |                             not_for; ask the user only if ambiguous
  2. Validate workflow ........ validate_workflow (see below):
  |                               a. file syntax / schema
  |                               b. SOPs in `sops:` vs. effective revs in Arena
  |     |
  |     +-- newer effective SOP rev found --> SOP review (see below)
  |                                           then back to 2
  |
  3. Start run ................ start_run -> server activates the workflow's
  |                             tool allowlist, assigns a run ID
  4. Execute steps ............ no further validation from here on
  |     - step guidance; document handler when a step touches a document
  |     - log_step(step_id, outcome, corrections) after each step
  |
  5. End run .................. end_run(outcome) -> full local log +
  |                             minimal central record (SharePoint)
  6. Offer refinement ......... only if corrections happened
```

### Validate workflow

**DECIDED (2026-11-25):** a named, reusable capability, since it runs on
nearly every action. Checks the workflow file:
1. **Syntax** — schema, unique step IDs, every step `sop_refs` entry names
   an SOP in `sops:`, every SOP in `sops:` is used, no banned tools.
2. **SOP currency** — each SOP in `sops:` vs. its current EFFECTIVE revision
   in Arena. A newer effective revision diverts to SOP review.
   (Proposed: a newer WORKING revision is reported as information only —
   "SOP-00004 Rev 27 is in progress" — and doesn't divert.)

Proposed implementation: deterministic **code** in the MCP server
(`validate_workflow` tool), not prose instructions — it runs constantly, so
it must give the same answer every time and be testable with the `respx`
suite. Callable by the user ("validate my workflow") and by Claude.

Called from: Run (step 2), Define (before saving), Share, Export, Import,
the promotion detector (before opening an issue), and Release.

### SOP review

**DECIDED (2026-11-25):** when Validate workflow finds a newer effective
revision of a referenced SOP, execution diverts to SOP review, which:
1. Diffs the SOP between `validated_rev` and the current effective revision.
2. Checks the workflow's steps are still in compliance with the new revision.
3. If not, suggests a refinement.
4. The refinement is stored centrally so other people use it.

Proposed details:
- **Getting the text:** `get_item_revisions` -> each revision's GUID ->
  `get_item_files` -> `get_file_content`, then text extraction (docx/pdf)
  in the server.
- **Diff covers the whole SOP, not only clauses steps already reference.**
  A new revision can add a requirement no existing step implements; the
  review must flag new or changed clauses that no step covers.
- **Outcomes:**
  - No impact -> bump `validated_rev`, continue the run.
  - Impact -> show the user the affected clauses and the proposed step
    changes; on their yes, run the refined version.
- **One review per SOP revision change, shared.** Keyed by (workflow id,
  SOP number, from_rev, to_rev) and stored in SharePoint, so the first user
  to hit the new revision does the review and later users reuse it rather
  than each generating their own diff.
- **Trust:** a review-generated refinement is an AI compliance judgment on a
  regulated procedure. It's stored as a `shared` overlay labeled
  `sop-review` (unreviewed), and immediately opens an `sop-review` GitHub
  issue — no usage threshold, since an SOP change isn't a popularity
  question. Released as a new shipped version once reviewed.

### Hidden cascade: "Define a workflow" (proposed, walked through 2026-11-25)

```
User: "I need a workflow for receiving inspection"
  (or: Run finds no matching workflow -> offers to define one)
  |
  1. Duplicate check ......... list_workflows for similar shipped/shared/local
  |                            workflows -> offer to use or refine one instead
  2. Purpose + outcome ....... what it achieves, who performs it, what
  |                            triggers it, and what "done" looks like
  3. SOP basis ............... which SOPs govern it -> resolve in Arena ->
  |                            pin validated_rev -> read the SOP text
  4. Draft steps ............. from how the user does it today + SOP clauses
  5. Coverage check .......... every in-scope clause has a step;
  |                            every step has sop_refs or an explicit []
  6. Tools per step .......... inferred from guidance; write tools confirmed
  7. Documents ............... type, source, compile mode, sections + what
  |                            to populate in each
  8. Assemble + validate ..... YAML, version 1, trust local ->
  |                            validate_workflow
  9. Review in plain words ... user approves a summary, not YAML
 10. Save .................... definitions\local\
 11. Dry run (offered) ....... read-only run against real Arena data
 12. Next steps (offered) .... Share / Export, never automatic
```

**1. Duplicate check.** Before interviewing, search existing workflows by
purpose, comparing the request against their descriptions and triggers. If a close match exists, offer to run it or refine a local overlay
of it instead. Without this, ten people define ten versions of the same
process and promotion can't tell they're the same thing.

**2. Purpose and outcome.** Ask what the workflow achieves, which role
performs it, and what triggers it. Also ask what "done" looks like, phrased
as something checkable where possible: an Arena end state ("change
released", "quality process closed") or, failing that, user confirmation.
Stored as an `outcome:` block; it is what makes the success-rate promotion
gate measurable (see the open question in Promotion detector).

Also collected here: the one-line `description`, a few `triggers` ("how
would you ask for this?"), and `not_for` cases ("what sounds similar but
isn't this?"). The user's original request is always the first trigger.

**3. SOP basis.** Ask which SOPs govern the work. If the user doesn't know,
Claude searches Arena's "Standard Operating Procedure" category by topic and
proposes candidates for the user to confirm. For each confirmed SOP: resolve
it, pin `validated_rev` to its current EFFECTIVE revision in `sops:`, and
read its text. The user marks which clauses are **in scope** for this
workflow; the rest are recorded as out of scope (proposed field:
`out_of_scope_clauses`), so a later SOP review can tell "new clause, not
ours" from "new clause nobody covers".

**4. Draft steps.** Two sources, combined:
- how the user does it today ("walk me through the last time you did
  this"), which captures practice the SOP doesn't spell out;
- the in-scope SOP clauses, which capture requirements the user may skip.

Claude drafts the step list. Each step gets an ID, guidance, and
`sop_refs`.

**5. Coverage check.** Two-way:
- every in-scope clause is implemented by at least one step; a gap is
  either a missing step or a clause that's really out of scope;
- every step has `sop_refs`, or an explicit `[]` the user has confirmed (a
  setup or lookup step with no SOP behind it).

**6. Tools per step.** Claude infers the Arena tools each step needs from
its guidance and builds `allowed_tools`. Read tools are added silently.
Write tools are shown to the user in plain words ("this step will create a
change in Arena") for confirmation. Banned tools below `shipped` (force
approve/reject, `delete_*`) are rejected, with the reason given.

**7. Documents.** For each step that produces or revises a document:
- **Item** -> which Arena item (existing number, or new). Naming, revision
  and formats follow the standard document interaction; the workflow
  doesn't restate them.
- **Source** -> new, an existing item (revise), or a template.
- **Compile mode** -> narrative, form, or none.
- **Sections** -> for each: ID, required or not, what to populate, and which
  earlier steps supply the content (`from_steps`).

**8. Assemble and validate.** Write the YAML: `version: 1`, `trust: local`,
`author`. Run `validate_workflow`. SOP currency trivially passes because the
revisions were just pinned. Syntax failures are fixed before the user sees
anything.

**9. Review in plain words.** The user never reads YAML. Show:
- the steps in order;
- which SOP clauses each step implements;
- every write action it will take in Arena;
- the documents it produces and their sections;
- how "done" is detected.

The user approves or corrects; corrections loop back to the relevant stage.

**10. Save** to `definitions\local\`. A "workflow defined" event goes into
the local log (and the central record, minimal fields), so the detector
knows the workflow's age.

**11. Dry run (offered).** `start_run` in **dry-run mode**: the server
narrows the allowlist to read tools only. Claude walks every step against
real Arena data and shows each write it *would* make instead of making it.
Corrections found here update the definition before its first real run.

**12. Next steps (offered).** Share to `shared\` or Export to a file. Never
automatic; a workflow stays private until the user chooses otherwise.

### Hidden pieces, summarized

- Workflow resolver (list/get, precedence, ID-collision rule)
- Validator
- SOP drift check
- Run lifecycle + allowlist enforcement (`start_run` / `log_step` / `end_run`)
- Document handler (default Arena document behavior + workflow overrides)
- Existing Arena plumbing (GUID resolution, file attach, change routing —
  today's `dilon-arena-eco-creator` scripts)
- Refiner (proposes edits from logged corrections)
- Central record sync (writes the minimal record to the synced library)

## Promotion detector (proposed)

**DECIDED (2026-11-25):** Promotion opens a **GitHub issue** for the
developer to review, with metrics and a description; the developer makes
the release.

- Runs as a **scheduled job on the developer's machine** (synced library +
  authenticated `gh`), reading `<library>\runs\`. Floor machines never touch
  GitHub, so no token is distributed.
- One issue per (workflow id, version); never duplicates.
- **Two issue types:**
  - `promotion-candidate` — a `shared`/`local` workflow ready to become a
    shipped default.
  - `shipped-refinement` — the single redline of a shipped workflow, once
    its gates are met. Body carries the diff against `base`, which steps
    changed and why (from logged corrections, per contributing user), and
    run metrics for the redline vs. the shipped version. Released as a new
    shipped version.
  - Grouping (round 2): one issue per shipped version, listing each
    contributor's changes — automatic under the single-redline model.
  - Duplicates (round 2): two or more `shared` workflows doing the same job
    (overlapping triggers/purpose) -> **one** combined `promotion-candidate`
    issue listing all of them; the developer picks or merges at release.
- **Quality sign-off (round 2):** Quality emails approval; the developer
  pastes the response into the GitHub issue comments before releasing.

**Thresholds — DECIDED (grilling round 2) as starting values**, revisit
after the first few promotions. `shipped-refinement` uses the lighter
column; `sop-review` issues have no threshold.

| Gate | `promotion-candidate` | `shipped-refinement` |
|---|---|---|
| Distinct users | >= 2 | >= 2 |
| Completed runs, all versions | >= 10 | — |
| Runs on current version (resets on every change) | >= 5 | >= 5 |
| Success rate (verified-in-Arena count shown separately) | >= 80% | >= 80% |
| Corrections per run, last 5 runs | <= 0.5 | <= 0.5 |
| No new version for | 14 days | 14 days |
| SOP refs current, validator passes, no banned tools | required | required |

Original draft (superseded):

| Gate | Default |
|---|---|
| Distinct users | >= 3 |
| Completed runs, all versions | >= 10 |
| Runs on current version | >= 5 |
| Success rate (outcome = completed, not abandoned/canceled) | >= 80% |
| Corrections per run, last 5 runs | <= 0.5 |
| Stability: no new version for | 14 days |
| SOP refs current, validator passes, no banned tools | required |

**Issue contents:** title `Promote workflow: <id> v<n>`; description and
authors; SOP refs; allowed tools with write tools flagged; metrics table;
correction hotspots by step ID; version changelog; full YAML definition.

**OPEN QUESTION:** How "outcome = completed" is determined. For workflows
ending in an Arena state (e.g. change released), the detector can verify it
in Arena later; for others it relies on the user confirming at run end.

## Proposed build order

This is several projects, not one. Each gets its own design + plan.

1. **Definition format + validator + import/export.** Everything else reads
   these files. Includes the server-enforced `allowed_tools` allowlist.
2. **Validate workflow, then SOP review.** Validation's SOP-currency half is
   small and immediately useful; SOP review builds on it (revision text
   extraction + diff).
3. **Runner + definer** (behavior on top of 1). Port `dilon-arena-eco-creator`
   into the format as the first `shipped` workflow to prove the format.
4. **Run log + SharePoint sync** (local full log, minimal central record).
5. **Refiner + promoter** — needs run data from 4 to mean anything.

## Grilling decisions — round 1 (2026-11-25)

- **Quality scope — DECIDED: developer review + Quality sign-off** on each
  shipped release, recorded on the GitHub issue. Workflows are **not**
  released in Arena; the released, controlled pieces are the SOPs, which
  workflows read from.
- **Category / picklist — DECIDED: defined per workflow**, when a document
  is defined in the workflow, not in the standard document interaction.
  (Claude's dissent: risk of the same prefix landing in different
  categories across workflows — mitigation is a round 2 question.)
- **Tool allowlists — DECIDED:** write tools allowed per step; read tools
  allowed workflow-level.
- **Dry run — DECIDED:** required before the first real run of a new or
  changed `local` workflow; skippable for `shipped`.
- **Unverified outcomes — DECIDED:** user-confirmed outcomes count toward
  the success rate, but the promotion issue shows "N of M outcomes verified
  in Arena" separately.
- **Compiler ownership — DECIDED:** `dilon-tools` owns it; this repo vendors
  a pinned copy and records `vendored_from`.
- **Rules without an SOP — DECIDED:** `sop_refs` also accepts a practice
  reference, e.g. `{practice: "FO verification record, 2026-08", evidence:
  <item/file>}`, so rules from observed Arena practice stay traceable.
- **Run-record identity — DECIDED:** pseudonymous user ID (stable hash) in
  central records; full detail stays in the local log.

Settled by lookup / earlier decisions:
- **SOP text for review:** SOP-00004's effective revision has a pdf
  (primary) and a docx. Diff the **docx** (keeps headings and clause
  numbers); fall back to pdf only when there's no docx.
- **Where `shared` files live:** SharePoint `definitions\shared\`.
- **Refiner:** both a user-callable command and offered automatically at
  the end of a run with corrections.
- **Distribution to Desktop users:** shipped workflows via SharePoint
  `shipped\`; server code via the installer. No admin provisioning needed.

## Grilling decisions — round 2 (2026-11-25)

- **Unreviewed workflows in real work — DECIDED:** `shared`/`local`
  workflows may be used for real work, labeled "unreviewed" on every run.
- **Unreviewed SOP-review refinements — DECIDED:** other users run the
  refined version (labeled unreviewed), not the version written against a
  superseded SOP.
- **Quality sign-off record — DECIDED:** Quality emails approval; the
  developer pastes it into the GitHub issue comments.
- **Category / associations — DECIDED:**
  - **File category:** Define proposes the category other workflows already
    use for the same item prefix; `validate_workflow` warns (doesn't block)
    on a mismatch.
  - **Affected-Items picklist / associations:** defined fresh for each
    document in each workflow — no suggestion from other workflows, since
    the associations wanted differ per document. The user can also add
    extra associations at run time if they want.
- **Thresholds — DECIDED:** draft gates stand, except distinct users >= 2.
- **Shipped-refinement thresholds — DECIDED:** lighter gates (see Promotion
  detector).
- **Refinements to shipped workflows — DECIDED: single redlined version.**
  Not peer-shared copies and not per-user overlays: one central redline per
  shipped workflow that everyone uses, refined in place, with approval-gate
  metrics resetting on each change, until the gates are met.
- **Grouping — DECIDED:** one issue per shipped version (automatic with a
  single redline).
- **Duplicate new workflows — DECIDED:** one combined promotion issue;
  developer picks or merges.

## Grilling decisions — round 3 (2026-11-25)

- **Redline concurrency — DECIDED:** the redline carries a revision
  counter the server checks on every save. A save from a stale counter is
  refused; Claude re-applies that user's change on top of the latest
  redline for them to confirm. A short-lived lock file during writes stops
  OneDrive conflict copies.
- **Gate reset — DECIDED: any change** to a redline resets its gate
  metrics, including description/trigger/not_for edits, since every change
  alters how users interact with it.
- **Unstable redlines — DECIDED:** if a redline hasn't met its gates within
  60 days of its first change, the detector opens the issue anyway, flagged
  `unstable`.
- **Dry run before a refinement lands — DECIDED:** a refinement needs a
  passing dry run before it's saved to the redline.
- **Fallback — DECIDED:** a user can run the last shipped version instead of
  the redline; the fallback is **logged as a failure** against the redline.
- **Removal gate — DECIDED (concept; details in round 4):** enough failures
  remove the redline, reverting everyone to the base.
- **New workflows — DECIDED:** same single-central-version model as shipped
  workflows once shared.
- **Local copy — DECIDED:** a read-only cache of shipped workflows and
  redlines for when SharePoint is unreachable. The only editable local
  workflows are a user's private, not-yet-shared drafts.
- **Run-record fields — DECIDED:** pseudonymous user ID; workflow ID,
  version, trust level; redline revision; step IDs reached; correction
  count per step; match corrected (y/n); dry run (y/n); fell back to
  shipped (y/n); outcome (completed / abandoned / canceled); outcome
  verified in Arena (y/n); timestamp. Nothing from Arena.

## Grilling decisions — round 4 (2026-11-25)

- **Removal threshold — DECIDED:** within the redline's current revision,
  >= 3 failures from >= 2 distinct users, **or** failures in >= 50% of its
  last 6 runs.
- **What counts as a failure — DECIDED, corrected in round 5:** a
  refinement during execution is **not** a failure; it changes the workflow
  document, which resets both the approval and removal gates. Failures are
  listed under round 5. **Canceling an ECO through the workflow counts as a
  success** — the workflow did its job. Multi-day processes must not be
  miscounted as abandoned (see round 5).
- **Removed redline — DECIDED:** archived, with a `redline-removed` issue
  (diff against base + failure records); later refinements start a fresh
  redline from base. The archive is **deleted when a new official version
  is released**.
- **Never-shipped workflow at the removal gate — DECIDED:** suspended —
  archived, not offered in matching, still visible to its author.
- **SOP-review redline at the removal gate — DECIDED:** exempt from
  removal; escalated to **human review** as urgent, because it means the AI
  couldn't reconcile the SOP change into the workflow. Users who fall back
  are warned their version predates the current SOP.
- **Trigger batching — DECIDED:** learned trigger additions are applied to
  the redline at most once every 14 days, as one batched change.

## Grilling decisions — round 5 (2026-11-25)

- **Resets vs. failures — DECIDED:**
  - Any change to the **workflow document** (a refinement) creates a new
    revision and resets **both** the approval gates and the removal gate.
  - Changing the **user's inputs** midway through a run (a different part
    number, a different item) changes nothing and resets nothing.
  - **Failures** (toward the removal gate) are: falling back to the shipped
    version; the user declaring the run a failure (they can do so at any
    time); and a run the user stopped, when they confirm it was a failure.
- **Abandoned — DECIDED:** neutral — not a success or failure, excluded
  from the success rate, shown as a count in issues. **When a user stops a
  run, the agent always asks whether to count it as a failure.**
- **Run states — DECIDED:** in progress -> waiting (paused on something
  outside the run, e.g. ECO in routing) -> completed / canceled / abandoned.
  Abandoned only after 30 days with no activity, and, for workflows whose
  outcome is an Arena state, only if the Arena object hasn't moved either.
- **Scope is per user — DECIDED:** each install is on the installing user's
  own work laptop, used only by them. Runs resume by the same user only;
  before starting a new run, the runner offers to continue that user's open
  runs. (Removes the shared/kiosk-login concern for OneDrive sync.)
- **Pinning — DECIDED:** a multi-day run finishes on the workflow revision
  it started on, with a notice on resume if the redline changed or was
  removed meanwhile.
- **Crediting — DECIDED:** a run's outcome counts toward the gates of the
  revision it started on; if that revision was superseded, it appears in
  issue history only.

## Grilling decisions — round 6 (2026-11-25)

- **Build order — DEFERRED:** not decided now; a defined spec comes first.
  The "Proposed build order" section stays a proposal.
- **Existing Claude Code plugin and skills — DECIDED:** retired (content
  kept in git history) once `dilon-arena-eco-creator` is ported to a shipped
  workflow — not before. The repo stays as the server's home and the
  developer's workspace.

Facts to get from IT (not decisions): Word on floor machines; whether the
installer may install `pandoc`; whether users' work laptops
allow OneDrive sync.

## Open questions

Answered questions are recorded in the sections above and in the "Grilling
decisions" sections. Remaining (round 6 — sequencing):

- ~~Build order~~ Deferred until the spec is written.
- ~~Fate of the existing Claude Code plugin and skills~~ Retired after the port. Was: once
  `dilon-arena-eco-creator` is ported to a shipped workflow.
- **FACTS FROM IT:** Word on users' work laptops; installer may install
  `pandoc`; OneDrive sync of a SharePoint library allowed on work laptops —
  if not, the server needs Graph API auth.
- **Terminology note:** "skill" in this doc means a named, reusable
  capability. On Claude Desktop that's implemented as an MCP server tool
  (plus an MCP prompt when user-callable), not a Claude Code `SKILL.md`.
