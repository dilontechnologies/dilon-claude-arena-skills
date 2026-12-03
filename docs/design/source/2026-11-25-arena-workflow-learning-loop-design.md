# Arena Workflow Learning Loop — Design

Date: 2026-11-25. **Revised 2026-12-03** (see the revision note below).
Source discussion: `docs/brainstorming/learning-loop.md` (decision history
through grilling round 6; its SharePoint, redline, detector and GitHub-issue
sections are **superseded by this revision**).

## Revision note (2026-12-03)

The first version of this design used a shared SharePoint library, a
central redline per workflow, pseudonymous central run records, and a
promotion detector that opened GitHub issues. A review found that OneDrive
sync can't enforce "single version" (no cross-machine locking), and that at
most ten people will use this, so the machinery wasn't earning its cost.
This revision:

- **Removes** SharePoint/OneDrive, the central redline, central run records,
  pseudonymous IDs, the promotion detector, GitHub issues, the archive/
  removal gate, the `shared` trust level, trigger proposals, and the
  distinct-users gate.
- **Replaces** them with: each user has one local working version per
  workflow; when it passes its gates the user sends the developer an email
  (draft opened in Outlook) with the workflow and its run logs; the
  developer merges it and cuts a release on GitHub; users update from the
  release.
- **Splits** the work across **two local MCP servers**: the existing Arena
  MCP (talks to Arena only, plus two generic opt-in additions: a write-permit
  check and a write audit trail) and a new
  `arena-workflows` MCP (everything about workflows, runs and files).
- **Makes runs claimable**, so a conversation can resume a run and the Arena
  MCP can tell whether a write is permitted.

## 1. Intent

Dilon's Arena tooling today encodes one engineer's view of Arena: an ECO
creation skill and per-document-type standards, distributed as a Claude Code
plugin. The people who most need help with Arena — floor operators and
reviewers — work differently, use **Claude Desktop only**, and their
processes aren't known to the developer.

This design turns the tooling into a **learning loop**:

- Users define and refine **workflows** (the concrete Arena steps that
  carry out Dilon SOPs) as they work, without the developer's involvement.
- Workflows trace every step back to the SOP clauses (or documented
  practice) they implement, and detect when an SOP they depend on has a new
  effective revision.
- Usage is measured locally. When a user's workflow proves itself against
  defined gates, it is sent to the developer, who reviews it with Quality
  and releases it as a default for everyone.

The developer stays in the loop only at release. Creation, refinement and
testing happen without them.

## 2. Users and environment

- **End users:** at most ~10 floor operators, reviewers and engineers.
  Claude Desktop only — no Claude Code, no GitHub accounts.
- **Install scope:** one install per user, on that user's own work laptop,
  used only by them.
- **Arena access:** through the Arena MCP server, which is moving to its own
  repository (plain Arena communication, with opt-in permit and logging
  features and no tie to this repo). This repo pins a released version;
  `installer/Install-ArenaMCP.ps1` installs it locally and registers it with
  Claude Desktop.
- **Distribution:** this repository, which is **public** (confirmed
  2026-12-03; DECIDED by the developer that it stays public), read without
  credentials: the org plugin marketplace syncs the plugin from it (§7.12)
  and GitHub Releases carry the installer and definitions bundle. See §10
  for what may and may not go into it.
- **Developer:** Claude Code with this repo; maintains the project with AI
  assistance. Receives submissions by email.
- **Quality:** signs off releases by email; no GitHub access.

## 3. Goals, non-goals, anti-goals

**Goals**
- Any user can define, run, refine, validate, export, import and submit
  workflows from Claude Desktop.
- Every workflow step is traceable to SOP clauses or documented practice.
- A new effective SOP revision is caught before a workflow runs, and the
  workflow is reconciled to it.
- Promotion to a default is driven by measured evidence plus developer and
  Quality review.
- On a standard install (permit check on), Arena writes only happen inside
  a claimed run, within the workflow's declared tools.

**Non-goals**
- Releasing workflows as controlled documents in Arena. The controlled
  pieces are the SOPs, which workflows read.
- Sharing workflows live between peers. Peers exchange exported files.
- Guiding the performance of product-specific procedures (testing,
  assembly, inspection). Workflows cover only the Arena side (§6.1).
- Central usage analytics, dashboards, or per-user monitoring.
- Handing an in-progress run from one user to another.
- Supporting Claude Code as an end-user client.
- Defining a build order (deferred; see §11).

**Anti-goals** (failure even if it technically works)
- An unreviewed AI judgment becoming everyone's practice. (A user's own
  unreviewed AI-assisted refinement affects only that user's copy.)
- A user's local variant silently replacing a released default.
- Arena content (part numbers, ECO text, design details) leaving a laptop
  without the user seeing it first. The only path out is a submission email
  the user reviews before sending.
- Workflows that bypass Arena's own change routing and approvals.

## 4. Constraints

- An MCP server has no UI surface in Desktop and no conversation identity.
  Anything shown to the user is relayed by Claude.
- MCP servers cannot see each other's tool calls.
- Nothing on end-user laptops holds GitHub credentials.
- SOPs live in Arena as items in the "Standard Operating Procedure"
  category; revisions are `WORKING` / `EFFECTIVE` / `SUPERSEDED`. Example:
  SOP-00004 "Change Management", Rev 26 effective, Rev 27 working (as of
  2026-11-25); its effective revision carries a pdf (primary) and a docx.
- The Arena MCP stays a REST integration with no Dilon policy. It gets two
  generic opt-in knobs (a write-permit check and a write audit trail, §7.1),
  not workflow knowledge.
- Tests use `pytest` + `respx` with no live Arena access (existing suite).

## 5. Approaches considered

| Decision | Options | Chosen | Why |
|---|---|---|---|
| Where workflow logic lives | Skills (one per workflow); data files + MCP tools; hybrid (data + a thin behavior skill) | **Data files + MCP tools** (plus a thin behavior skill delivered by the plugin, §7.5; pending spike 5) | Skill code runs in a sandbox that can't reach the laptop, and end users can't author or update skills without uploading a zip; a local MCP server is the one thing that already reaches Arena, the disk, Word and Outlook. |
| One MCP or two | Add the workflow tools (§7.14) to the Arena MCP; second MCP | **Second MCP (`arena-workflows`)** | The Arena MCP's job is talking to Arena; file management, runs and compilation are a different job. |
| Enforcing allowed tools | Claude follows instructions; Arena MCP checks a permit; the workflows MCP re-hosts all write tools | **Arena MCP checks a permit file** | Servers can't see each other's calls, so enforcement has to be where the writes execute. Re-hosting 100+ write tools is a bigger change for the same result. |
| Workflow syntax | A: strict YAML with fixed step vocabulary; B: frontmatter + prose; C: step IDs + free guidance | **C, pure YAML** | A is too rigid and needs a release per step type; B gives corrections nothing to attach to. Users never read the files. |
| Sharing and promotion | SharePoint library + detector + GitHub issues; local versions + email submission | **Local versions + email submission** | OneDrive sync can't enforce a single shared version; at ≤10 users the developer can be the merge point. |
| Distribution | Installer zip by hand; SharePoint; GitHub Releases | **GitHub Releases (public repo)** | No credentials to ship; one source for code and definitions. Public exposure accepted by the developer (§10). |
| Run identity | Per-conversation tokens on every call; process-level claim | **Process-level claim file** | The server can't identify conversations. One claim per laptop is enough for one user. |
| Document rules | Per-type skills; one standard interaction + per-workflow content | **One standard interaction; workflows own content, category and associations** | Documents are used differently per workflow; only PL/RE breaks the standard flow. |

## 6. Concepts

- **SOP** — controlled procedure in Arena. Read live, never copied.
- **Workflow** — a repeatable way of changing Arena (defined in §6.1),
  stored as a YAML file: the steps performed in Arena, the SOPs and clauses
  each step implements, the documents it produces, and which Arena tools it
  may call.
- **Trust level**
  - `shipped` — released by the developer after review and Quality sign-off;
    arrives through a GitHub release.
  - `local` — anything on the user's laptop that isn't shipped: their own
    workflow, their refinement of a shipped one, or an imported file. Used
    for real work, labeled "unreviewed" on every run. May write to
    production Arena once it has been through **the interview**: Define's
    plain-words review and a passing dry run (for an imported file, the
    import preview, the coverage report and a passing dry run on this
    laptop). *(DECIDED by the developer; the imported-file condition is
    Claude's call.)*
- **Working version** — each user has at most **one** version of a workflow
  in use: the shipped version, or their single local version (which, if it
  refines a shipped workflow, carries `base: <id>@<shipped version>`).
- **Run** — one execution of one workflow revision by one user, kept in a
  durable run folder.
- **Claim** — the lock that makes one run the active run on a laptop.
- **Refinement** — any change to a workflow document. Creates a new
  revision and resets its gates.
- **Gates** — local thresholds that tell the user a workflow is ready to
  send to the developer (§7.11).
- **Submission** — an email draft carrying the workflow, its metrics and its
  run logs to the developer.

### 6.1 What a workflow is, and isn't

A workflow is a **repeatable way of changing Arena**: a defined sequence of
steps that create, update, attach, route, release or close Arena records
(changes, items, files, quality processes) and the documents attached to
them, traced to the SOPs that govern that record-keeping. A step belongs in
a workflow only if it acts on Arena or collects what an Arena action needs
(an item number, a lot, a file from the user).

**In scope** — general Arena interactions that don't depend on the product:
- create an ECO / Deviation / Admin Correction, or cancel one;
- release a controlled document revision;
- upload verification or validation evidence to an item or change;
- open or close a nonconformance record.

**Not workflows** — performing the work itself:
- running a test, an assembly or manufacturing procedure, or an inspection;
- judging whether a result passes;
- anything specific to one product.

Those procedures are described in controlled Arena documents (WI, FTP, QCP)
and carried out outside Arena. A workflow may take their **results** as
input (the completed test record to upload) but never guides how they are
performed, and Claude never decides whether a result passes — the user
states it. In this spec, "procedure" means the work done outside Arena and
"workflow" means the Arena side of it.

Consequences, enforced in the design:
- **Workflows are general across products.** Product-specific things (item
  numbers, lots, test data) are run-time inputs, never written into the
  workflow. The validator warns when guidance names a specific item number.
- **Every workflow writes to Arena and ends in an Arena state**, so its
  outcome can always be checked by code (§7.6). A request that only reads
  from Arena isn't a workflow: Claude answers it with the Arena MCP's read
  tools, with no run and no claim. Reading from Arena and saving to the
  laptop (downloading documents) is likewise not a workflow; it is a utility
  command (§7.5.1), as is searching for items (§7.5.2).
- **SOP scope** means the clauses about what is done and recorded in Arena.
  Clauses about performing the physical work are `out_of_scope_clauses`.
- **Document sections** (§7.3) describe structure that is the same across
  products, such as a form or report template. The product-specific content
  of a given document is supplied by the user at run time; the workflow
  never authors it. *(Claude's call: this narrows the earlier "workflows
  define the document structure" decision to general structure.)*

## 7. Design

### 7.1 How the pieces fit

Two local MCP servers run on each laptop, launched by Claude Desktop. The
Arena MCP lives in **its own repository** (DECIDED). `arena-workflows` lives
in **this repo**, with the skill and the installer, because it holds the code
this repo depends on (DECIDED). They share the laptop's Python environment,
which the installer builds, but **neither imports code from the other**: they
meet only through MCP tool calls and the permit file.

```
Claude Desktop
   |                                   |
   v                                   v
arena-workflows MCP (new)         Arena MCP (existing, + permit check)
 - workflow files, validator       - Arena REST tools only
 - runs, claims, logs              - write tools refuse unless the
 - SOP text + diff                   active claim permits them
 - document handler, compiler
 - import / export / submission
 - update check
   |   writes                          ^  reads
   +--> %USERPROFILE%\.dilon-arena\active-claim.json
```

**The permit file is the contract between the two servers.** The Arena MCP
defines it, generically: it knows nothing about workflows, runs or steps.
`arena-workflows` keeps its own claim state in `active-claim.json` (§7.6) and
regenerates the permit file, `%USERPROFILE%\.dilon-arena\permit.json`,
whenever the claim changes. The Arena MCP learns the file's path from the
environment variable `ARENA_PERMIT_FILE`. The schema is versioned and
**owned by the Arena MCP's repository**; this repo keeps a pinned copy and
validates what it writes against it (`vendored_from: arena-mcp@<version>`).
Fields:
- `schema`: the version;
- `allowed_tools`: the write tools permitted right now;
- `dry_run_only`: true when writes may only be previewed;
- `environment`: the Arena environment writes must target;
- `expires_at`: a UTC time after which the permit is void. The owner renews
  it on every step (default window 30 minutes), so if the owner dies the
  permit lapses by itself;
- `log_dir`: where the call log goes (below);
- `context`: opaque key/values that the Arena MCP copies into every log
  line without interpreting them (`arena-workflows` puts the run ID and
  step ID here).

**Arena MCP changes.** Two opt-in features, generic, in the same family as
the existing `dry_run` and `snapshot_first` knobs. Neither is on unless an
environment variable turns it on.

*Write permit* (`ARENA_PERMIT_FILE`). Every write tool first reads the
permit file:
- A tool is a **write** unless its name starts with `get_`, `list_`,
  `search_`, or is `whoami` — the same rule `tests/test_read_tools.py`
  already uses. The builder classifies `audit_pack_*` and snapshot tools.
- No permit file, an unreadable one, or an expired one -> refuse.
- Tool not in `allowed_tools` -> refuse.
- Arena environment differs from `environment` -> refuse.
- While a permit is live, environment-changing tools (`set_environment`,
  `switch_environment`, `delete_environment`) and `restore_from_snapshot`
  are refused.
- With `dry_run_only`, a write tool is allowed only when called with
  `dry_run=True` (the Arena MCP's existing preview), so each write a run
  *would* make is reported without being sent. *(Claude's call.)*
- Reads are never restricted by the Arena MCP. `read_tools` in the workflow
  is declared for the import preview and documentation.

*Call log* (`ARENA_CALL_LOG_DIR`, or `log_dir` in a live permit file, which
wins). It appends one JSON line per write-tool attempt, allowed or refused,
to `arena-writes.<pid>.jsonl` in that directory, copying `context` from the
permit file into each line. Reads aren't logged unless
`ARENA_CALL_LOG_LEVEL=all`. It is independent of the permit: it can be on
without one (for example, to log an engineering install's calls to a fixed
folder). The Arena MCP has **no call log today**; this adds one. *(DECIDED;
see "Where the Arena call record comes from" in §7.4.1.)*

*Decoupling from this repo.* DECIDED: the Arena MCP moves to **its own
repository**. It takes everything it needs from environment variables and its
own directory, never from this repo's layout. `ARENA_HOME` (default
`%USERPROFILE%\.arena-mcp`) holds its `.env`, `environments.local\`,
active-environment state and `snapshots\`, instead of the install root.

The installer sets `ARENA_PERMIT_FILE` for the Arena MCP entries it
registers and records `permit_check: on` in `config.yaml`. An engineering
install may leave it off (`permit_check: off`); runs on such an install are
marked `counts_toward_gates: false`, because their write record would rest on
Claude's own reports. *(Claude's call.)*

The Arena MCP does not manage workflows or talk to the `arena-workflows`
MCP. It reads the permit file and appends to the log directory it is given.

**All Arena access goes through the Arena MCP's tools** (§7.3). The
`arena-workflows` MCP reaches it as an MCP client, has no Arena REST code
or credentials of its own, and imports nothing from it. The permit file is
a versioned **data** contract (a JSON Schema owned by the Arena MCP repo),
not shared code.

### 7.2 Workflow file format

```yaml
kind: workflow
id: floor-nc-report
description: >-                       # one line, matched on meaning
  Open a nonconformance report for a failed part or lot on the floor.
triggers:                             # example phrasings, not exact strings
  - "file an NCR"
  - "this part failed inspection"
not_for:                              # look-alike requests this isn't for
  - "supplier corrective action (use scar-request)"
version: 3                            # workflow revision; bumps on every change
trust: local                          # informational; location decides (below)
base: null                            # <id>@<shipped version> when refining a shipped workflow
origin: authored                      # authored | refined | imported | sop-review
author: <name>
requires_server: ">=X.Y"              # minimum arena-workflows server version
sops:                                 # one pinned revision per SOP
  SOP-00004: {validated_rev: "26", out_of_scope_clauses: ["7.*"]}
  SOP-00012: {validated_rev: "08"}
read_tools: [search_items, get_item, get_item_revisions]   # workflow-level
outcome:                              # always an Arena state (§6.1)
  object: quality_process             # change | quality_process | item | file
  from_step: open-ncr                 # step that creates or identifies it
  target_states: ["Closed"]
documents:
  - id: ncr-report
    item: new                         # new | <existing item number>
    source: template                  # new | existing | template
    compile: form                     # narrative | form | none
    file_category: "Form"             # defined per workflow
    associations: ["Other Document(s)"]  # Affected-Items picklist; per document
    sections:
      - id: description
        required: true
        from_steps: [identify-part]
        populate: |
          What failed, how it was found, quantity affected.
steps:
  - id: identify-part
    sop_refs: []                      # explicit: no SOP behind this step
    write_tools: []
    guidance: |
      Ask which part number and lot. Look it up; confirm the effective rev.
  - id: open-ncr
    sop_refs:
      - sop: SOP-00012
        clauses: [{id: "6.1", heading: "Open the NCR"}]
      - sop: SOP-00004
        clauses: [{id: "5.2", heading: "Change classification"}]
      - {practice: "FO verification record, 2026-08", evidence: "FILE-000123"}
    write_tools: [create_quality_process]
    documents: [ncr-report]
    guidance: |
      ...
changelog:
  - {version: 3, from_run: <run id>, summary: "..."}
```

Clause references carry the clause **number and heading text**, so a later
SOP revision that renumbers clauses can be detected (§7.9). *(Claude's
call; pending the clause-extraction spike in §9.)*

Rules enforced by the validator:
- Unique step IDs; every `sop_refs` SOP entry names an SOP in `sops:`;
  every SOP in `sops:` is referenced by at least one step.
- `sop_refs` is explicit on every step; `[]` is allowed. A step may cite a
  **practice** reference (rule learned from Arena records, not an SOP
  clause) with an evidence item or file.
- Read tools are allowed workflow-level (`read_tools`); write tools per
  step (`write_tools`).
- At least one step has a write tool, and `outcome` names an Arena object
  (§6.1: a read-only request isn't a workflow).
- **Banned below `shipped`:** `force_approve_change`, `force_reject_change`
  and every `delete_*` tool. A `local` file listing one is rejected,
  **except** that a refinement (`base` set) may keep a banned tool the
  shipped base already lists in the same step, and may not add any other.
  *(Claude's call: otherwise the shipped canceler could never be refined,
  imported or submitted.)*
- Every `documents[].id` used by a step is defined; every section's
  `from_steps` names earlier steps.
- A `local` file may reuse a shipped ID only as a refinement: it must carry
  `base` equal to the installed shipped version.
- **Trust comes from where the file is loaded, not its `trust:` field.**
  A file in `shipped\` whose hash doesn't match the release `manifest.json`
  is **not loaded at all**, and the user is told to re-run Update (it is
  corrupt or altered). A `trust:` field that disagrees with where the file is
  loaded (for example `trust: shipped` in `local\`) is a validation error.

Warnings (don't block):
- A step's guidance or a document entry names a specific item number
  (workflows take items as input, §6.1). SOP numbers in `sops:` and
  `sop_refs` are exempt.
- Triggers overlap another workflow's.
- `file_category` differs from what other workflows use for the same item
  prefix.
- `base` is older than the installed shipped version.

### 7.3 Standard document interaction

The default way the agent handles any document in Arena, implemented as
code in the `arena-workflows` MCP's document handler, which reaches Arena
only through the Arena MCP (below). A workflow says *what* goes in the
document; the standard says *how* it gets into Arena.

- **Naming:** file `name` `<Item Number> Rev <Revision>.<ext>`; file
  `title` `<Item Number> <Item Name>`.
- **Revision scheme:** full releases numeric (`"00"`, `"01"`, ...);
  prototype releases `<next>-<letter>`.
- **Files:** whatever the workflow's document produces. Default
  docx (non-primary) + pdf (primary) when compiled from Dilon markdown; a
  workflow with `compile: none` uploads the files it names (e.g. xlsx,
  `.drawio` + exported pdf).
- **Mechanics:** reuse existing Arena file records (Update Edition) rather
  than creating new ones; ask the user before creating any new Arena object;
  verify documents before submission.
- **The one exception — PL/RE reissue:** once a completed report exists
  against a Test Plan, the next issue is a **new item** under the same base
  number with a sequence suffix (`PL-00004` -> `PL-00004-01`;
  `RE-00023` -> `RE-00023-02`), not a new edition.
- **Per workflow, not in the standard:** file category and Affected-Items
  associations. At run time the user may add extra associations.

**All Arena access goes through the Arena MCP — DECIDED (developer).** The
`arena-workflows` MCP contains no Arena REST code, imports nothing from the
Arena MCP's package, and holds no Arena credentials. Whenever it needs
Arena, it calls the Arena MCP's tools as an **MCP client**: it starts the
Arena MCP as a child process over stdio (the launch command comes from
`config.yaml`, written by the installer) and keeps one session open. Reads
(SOP currency, SOP text, GUID resolution, outcome checks, document
verification) and writes (document sequences) all go this way. This does two
things: the permit check sees every write, and the two servers stay
decoupled, so each can change and be tested on its own, with the Arena MCP's
tool names and result shapes as the only interface. The handler's writes are
the same tools Claude would call, so they must be in the step's
`write_tools` and the handler needs no allowlist exemption. *(Correction: an
earlier draft said one MCP server can't call another. It can, as a client.)*

The handler does the deterministic work in code: it resolves GUIDs,
computes file names, revision numbers and the file-attach decision, then
makes the writes in order through the Arena MCP (create the file record,
upload content, attach to the item, add to the change, submit), checks each
result, and verifies the finished documents by reading Arena. Each call is
recorded in the run log, so an interrupted sequence resumes at the first
call not yet done. In a dry run its write calls are made with
`dry_run=True` and nothing is sent. A validator that reads through the Arena
MCP itself, rather than trusting revisions Claude relays, stays
deterministic.

*Costs of this decision:* two Arena MCP processes run on a laptop (the one
Desktop launches and the handler's child), each with its own token and its
own in-memory copy of the active Arena environment. The claim records the
environment and the permit check refuses a write when they differ; the
`arena-workflows` MCP restarts its child at `start_run`, so it picks up any
environment switch. The Arena MCP's tool names and result shapes become a
contract: its tests must keep them stable, and `arena-workflows` is tested
against a stub Arena MCP. Because the two now live in different repos,
`contract/arena-tools-used.json` in this repo lists the Arena MCP tools and
result fields `arena-workflows` relies on. When it starts its child, it
checks the child's version and tool list against that file and refuses runs
with a clear message on a mismatch.

**The handler declares the write tools it needs.** For each document action
(create the file record, upload content, update an edition, attach to the
item, add to the change, create item connections, submit) the handler has a
fixed list of the Arena MCP write tools it will call. Define step 6 takes
the union of those lists for each document step and puts it in the step's
`write_tools` itself, showing it in plain words; Claude never infers them.
Otherwise the permit check would refuse the handler's own calls halfway
through a sequence. *(Claude's call.)*

**Documents produced by one workflow, released by another — DECIDED:**
generic workflows like the ECO don't define the documents they release. A
document's definition (category, associations, and any type-specific rules
such as "Test Plans are never prototype-released") belongs to the
**workflow that produced it**. The ECO workflow uses that producer's
definition when one exists; otherwise it falls back to the general
principles above and asks the user for whatever the principles don't cover.

How the definition travels with the document *(Claude's call)*: the
producing workflow writes a `document_definition` block — producer workflow
ID and version, file category, associations, type-specific rules — into the
Dilon markdown YAML front matter of the source it creates. The document
handler reads it at release time. Documents written outside any workflow, or
whose markdown source isn't available at release time (the ECO process
already allows that), have no block and take the fallback — expect the
fallback to be common.

In the schema, a generic workflow's document entry uses
`item: from_input` and `definition: from_producer` instead of fixed
`file_category` / `associations`.

The existing `dilon-arena-eco-creator/scripts/` become this handler's
implementation. The computing and verifying scripts (GUID resolution,
revision numbering, file-attach decision, lifecycle-phase lookup, document
verification, docx->pdf) port as they are, with their Arena reads going
through the Arena MCP. The scripts that write today (`submit_change.py`,
`sync_item_connections.py`) currently import the server module and call
Arena with their own authentication; they are rewritten to make the same
calls through the Arena MCP.

### 7.4 Storage layout

Everything is local. There is no shared store.

```
%USERPROFILE%\arena-mcp\                    installer: both servers, compiler, schema
%USERPROFILE%\.dilon-arena\
    config.yaml                              production environment name, permit_check on/off,
                                             Arena MCP launch command, release repo, developer
                                             email address, Outlook mode, download_dir,
                                             max_download_mb, refresh intervals
    active-claim.json                        arena-workflows' own claim state (§7.6)
    permit.json                              the permit file the Arena MCP reads (§7.1)
    shipped\*.yaml, manifest.json            released workflows (from GitHub releases)
    acknowledged\<id>@<ver>.yaml             the shipped version the user last acknowledged,
                                             kept so a change notice can diff against it
    local\*.yaml                             the user's single working version per ID
    archive\*.yaml                           reverted or superseded local versions (never deleted
                                             automatically)
    update-state.json                        last acknowledged shipped version per workflow ID
    sop-reviews\*.yaml                       stored SOP reviews, one per (workflow, SOP, from_rev, to_rev)
    runs\<run_id>\                           one folder per run (§7.4.1)
        run.json                             identity, status, outcome, result; replaced atomically
        workflow.yaml                        snapshot of the revision the run started on
        log.jsonl                            append-only event log (arena-workflows MCP)
        arena-writes.<pid>.jsonl             one line per Arena write attempt (each Arena MCP process)
        documents\<document-id>\             files the run compiles; local only, never submitted
    outbox\<id>-r<rev>.zip                   built submissions
    update-cache.json                        last release check
    downloads.jsonl                          one line per document downloaded (§7.5.1)
    sop-index.json                           SOP metadata cache, refreshed from Arena (§7.8.1)
```

- Run folders are **durable**, not temporary: waiting runs last weeks and the
  logs are the submission evidence. Closed run folders older than a
  configurable age may be pruned; those counted toward an unsent
  submission are kept.
- The run snapshot is what pins "a run finishes on the revision it started
  on."

### 7.4.1 The run record

**Run ID:** `<UTC date>-<UTC time>-<workflow id>-<4 random characters>`, for
example `20261203-141502-floor-nc-report-k7q2`. It sorts by time, is readable,
and contains no Arena content. A dry run gets a `-dry` suffix and
`dry_run: true`.

**Who writes what.** Each file has one writer, so no locking is needed.

| File | Written by | How |
|---|---|---|
| `workflow.yaml` | `arena-workflows` | Copied once at start; its SHA-256 is recorded in `run.json`. |
| `run.json` | `arena-workflows` | Small current-state record; written to a temp file, then replaced, so a crash can't leave half a file. Gates read only these. |
| `log.jsonl` | `arena-workflows` | Append-only, one JSON event per line. The history of the run. |
| `arena-writes.<pid>.jsonl` | each Arena MCP process | Append-only, one line per write-tool attempt, allowed or refused. One file per process, so two processes never share a file. |
| `documents\<id>\` | document handler | Compiled files and their working copies. |

**`run.json`**
```json
{
  "schema": 1,
  "run_id": "20261203-141502-floor-nc-report-k7q2",
  "workflow": {"id": "floor-nc-report", "version": 4, "trust": "local",
               "base": "floor-nc-report@2", "sha256": "..."},
  "started_at": "2026-12-03T14:15:02Z",
  "ended_at": null,
  "environment": "production",
  "dry_run": false,
  "status": "waiting",
  "current_step": "route-ncr",
  "outcome": {"object": "quality_process", "ref": "QP-00231",
              "target_states": ["Closed"], "state_seen": "In Review",
              "verified": null},
  "result": null,
  "failure": null,
  "counts_toward_gates": true,
  "corrections": 1
}
```
`status` is `in_progress`, `waiting`, `completed`, `canceled` or `abandoned`.
`result` is `success`, `failure` or `neutral`, set only at the end.
`failure` is `user_declared`, `fallback` or `stopped_confirmed`.
`counts_toward_gates` is true only for a production, non-dry run on an
install with `permit_check: on`; `corrections` is the user-confirmed count
plus any marked `unconfirmed` (§7.6).

**`log.jsonl` events.** Every line has `seq` (1, 2, 3...), `ts` (UTC), `type`
and `source`, plus `step_id` where it applies. **`source` says how much to
trust a line:** `server` means code observed it; `claude` means Claude
reported it through `log_step`; `user` means the user confirmed it through a
tool. Promotion evidence leans on `server` lines.

| `type` | `source` | Key fields |
|---|---|---|
| `run_started` | server | workflow id, version, SHA-256, environment, dry_run, matched phrase, match_corrected |
| `validation` | server | result, errors, warnings |
| `sop_check` | server | SOP, validated_rev, effective_rev, outcome (current / newer / diverted) |
| `notice_shown` | server | kind (change, update, skill_outdated, unreviewed), version |
| `claim` | server | action (taken, released, takeover, stale), owner pid |
| `step` | claude | step_id, state (entered / completed), revisit |
| `input` | claude | step_id, input name, value (truncated) |
| `correction` | claude | step_id, kind (rejected_value, changed_write, redone, reordered), text |
| `corrections_confirmed` | user | which corrections were kept or dropped at `end_run` |
| `document` | server | document id, action (compiled, uploaded, attached, verified), item number, file name, revision |
| `dry_run_result` | user | passed, writes listed, user confirmed |
| `status` | server | from, to, reason |
| `outcome_check` | server | object ref, state seen, matched, trigger (end_run / resume / startup) |
| `learned_trigger` | user | phrase, approved |
| `run_ended` | server | status, result, failure, corrections |
| `error` | server | where, message |

Example lines:
```
{"seq":1,"ts":"2026-12-03T14:15:02Z","type":"run_started","source":"server","workflow":"floor-nc-report","version":4,"environment":"production","dry_run":false,"matched_phrase":"this part failed inspection","match_corrected":false}
{"seq":7,"ts":"2026-12-03T14:16:40Z","type":"step","source":"claude","step_id":"open-ncr","state":"entered"}
{"seq":9,"ts":"2026-12-03T14:17:30Z","type":"correction","source":"claude","step_id":"open-ncr","kind":"rejected_value","text":"Severity proposed as Minor; user chose Major"}
```

**`arena-writes.<pid>.jsonl` lines** (written by the Arena MCP's permit check
whenever a permit is live; the folder is `log_dir` in the permit file, and
`context` is copied from it):
```
{"ts":"2026-12-03T14:16:55Z","pid":18244,"context":{"run_id":"20261203-141502-floor-nc-report-k7q2","step_id":"open-ncr"},"tool":"create_quality_process","decision":"allowed","dry_run":false,"args":{"template":"NCR","name":"NCR lot 1234"},"result":"ok","ids":{"quality_process":"QP-00231"}}
{"ts":"2026-12-03T14:17:02Z","pid":18244,"context":{"run_id":"20261203-141502-floor-nc-report-k7q2","step_id":"open-ncr"},"tool":"delete_item","decision":"refused","reason":"tool not allowed in step"}
```
This one file is the record of every write, whether Claude called the tool
directly or the document handler called it through its child Arena MCP, so
`log.jsonl` doesn't repeat them. Argument string values are truncated to 200
characters and upload bodies are never recorded. *(Claude's call.)*

**Where the Arena call record comes from — DECIDED (developer): option A.**
The Arena MCP is ours to extend, so it gets the call log. B, C and D are
not adopted. Options considered, for the record: the Arena MCP has no
call log today. What it has: `snapshot_first` before-images of records it
changes (not creates, and not a call record), and `get_api_usage`, which
reads **Arena's own** server-side record of API calls for the workspace
(fields and retention not yet checked). The `arena-workflows` MCP sees only
the calls its own handler makes, not the ones Claude makes directly.

| Option | What it is | Gain | Cost |
|---|---|---|---|
| **A. Call log in the Arena MCP** (the lines above) | The permit check appends one line per write attempt to the permit's `log_dir`. Framed as a generic, opt-in knob like `snapshot_first`: it knows a path, not workflows. | Complete: every write, including refused ones and Claude's direct calls; mapped to a step. | The Arena MCP gains a (small) logging feature. |
| **B. All writes via a workflows proxy** | Desktop's Arena MCP instance refuses all writes; Claude writes through one `arena-workflows` tool that forwards to its child Arena MCP and logs. | The Arena MCP stays unchanged; one log. | Users' Desktop approvals show a generic proxy tool instead of the specific tool name; Claude passes arguments with no per-tool schema. |
| **C. Reconcile from Arena's own records** | At `end_run`, read the run's Arena objects' history (`get_change_history`, `get_item_history`) and optionally `get_api_usage` for the run's time window; store as `arena-history.json` in the run folder. | Arena's own audit trail, independent of us and of Claude; no Arena MCP change. | Doesn't map to steps or show refused attempts; needs to know which objects were touched. |
| **D. Snapshots into the run folder** | While a permit is live, `snapshot_first` writes its before-images under the permit's `log_dir`. | Reuses an existing feature; tiny change. | Before-images only; no call record. |

**Chosen:** A is the record of Arena writes. Reads are not logged (they are
high-volume, and their effect shows in `document` and `outcome_check`
events). C was rejected by the developer: no Arena-side history or API-usage
cross-check at `end_run`.

**How the files come to exist**
1. **`start_run`:** validate; create the folder; copy `workflow.yaml`; write
   `run.json` (`in_progress`); append `run_started`, `validation`,
   `sop_check` and any `notice_shown`; write the claim file and the permit file (with `log_dir` and `context`);
   append `claim`.
2. **Each step:** `log_step` appends `step`, `input` and `correction` events,
   then updates `run.json` (`current_step`), the claim's step and
   heartbeat, and renews the permit (`expires_at`).
3. **Arena writes:** the Arena MCP appends to its `arena-writes` file; the
   document handler appends `document` events and writes `documents\`.
4. **`pause_run`:** `status` event, `run.json` -> `waiting`, claim released.
5. **`claim_run`** (resume or takeover): `claim` event, `run.json` ->
   `in_progress`.
6. **`end_run`:** `outcome_check`; Claude lists the corrections and the user
   confirms them (`corrections_confirmed`); the result is classified (§7.6);
   `run.json` is finalized (`ended_at`, `status`, `result`, `failure`,
   `counts_toward_gates`, `corrections`); `run_ended` is appended; the claim is
   released.
7. **Server startup:** for each open run, the abandonment and outcome checks
   (§7.6) append `outcome_check` and `status` events.

**Durability.** A log line is one write, flushed. A reader ignores an
incomplete final line. If `run.json` is missing or unreadable, it is rebuilt
by replaying `log.jsonl` and the run is marked recovered. The log is the
history; `run.json` is the current state.

**What reads it.** Gates (§7.11) scan each `run.json` for the workflow ID and
revision, so they never parse logs. `build_submission` copies, for each
counted run, `run.json`, `log.jsonl` and the `arena-writes` files, and
**never `documents\`**. The refinement flow (§7.10) reads `correction` events.

**What the files can contain** (all local until a submission is sent):
`run.json` has an Arena object reference; `log.jsonl` has the user's matched
phrase, input values and correction text; `arena-writes` has identifiers and
short values; `documents\` has product content and never leaves.

**Retention.** Closed runs, with their `documents\`, are pruned after a
configurable age (default 180 days) unless they count toward an unsent
submission. Waiting runs are never pruned.

### 7.5 Entry points

User-callable, by plain request or as an MCP prompt in Desktop's prompt
picker (served by the `arena-workflows` MCP):

| Entry point | Does |
|---|---|
| **Run** | Finds and executes the matching workflow (§7.6); offers to resume open runs first. |
| **Browse** | Lists available workflows with trust level. |
| **Define** | Interviews the user into a new local workflow (§7.7). |
| **Refine** | Changes the user's working version; also offered after a run with corrections (§7.10). Includes **revert to shipped** and **restore an archived version** (§7.12). |
| **Validate** | Syntax + SOP currency check on demand (§7.8). |
| **Export** | Writes one standalone validated file to send by email or Teams. |
| **Import** | Validates a received file, shows a preview, saves it as `local` (§7.13). |
| **Send to developer** | Builds a submission and opens the email draft (§7.11). |
| **Update** | Applies a pending definition update (§7.12). |
| **Download documents** | Fetches documents from Arena into the user's Downloads folder (§7.5.1). A utility command, not a workflow. |
| **Search items** | Finds items in Arena and shows a compact list (§7.5.2). A utility command, not a workflow. |
| **SOP index** | Lists, searches and refreshes the SOP index (§7.8.1). A utility command, not a workflow. |

Developer-only (Claude Code): **release** — merge accepted submissions,
bump versions, cut the GitHub release.

**Behavior layer: skills delivered by a plugin.** This repo is already a
plugin marketplace (`.claude-plugin/marketplace.json`, plugin
`dilon-arena-skills`). The plugin keeps that role but carries the new
behavior skill(s) instead of the per-document skills. The org Owner adds
this repo as an organization marketplace with the plugin set to
**Required**, and members receive it and its updates through the platform's
own sync (§7.12). The `arena-workflows` server's `instructions` stay as a
short fallback repeating the two essential rules. *(Claude's call, pending
spike 5.)* The skill holds the stable how-to: call `list_workflows`
(passing the skill's own `skill_version`) before any Arena task, how to run,
define and refine a workflow, how to relay `update_notice` and
`change_notice`, and the §6.1 scope rules. It holds **no workflow
definitions and no per-workflow content**; those live in the MCP's local
files (§7.4). Don't rely on plugin hooks or sub-agents: they run only in
Cowork, not in Chat.

### 7.5.1 Download documents (utility command)

Gets documents from Arena and saves them to the user's Downloads folder. It
is read-only toward Arena, so it is **not a workflow**: no run, no claim, no
run folder (§6.1).

**Where it lives.** In the `arena-workflows` MCP, as the tool
`download_documents` and an MCP prompt. The Arena MCP stays an Arena-only
integration and doesn't write to disk. `arena-workflows` calls the Arena
MCP's read tools as a client (§7.3), receives the file bytes, and writes the
file. The bytes travel between the two servers and never through Claude's
conversation, which avoids the problem `get_file_content` warns about (its
base64 payload otherwise lands in the context). *(Claude's call.)*

**What can be requested** (resolved by code, not by Claude):
- one file, by file number or GUID;
- an item, by item number: its primary file or all its files, at the
  effective revision or a named one;
- later, if wanted: the files attached to a change.

If a request matches more than one file, the tool returns the list and Claude
asks the user which.

**Rules**
- **Destination:** the Windows Downloads known folder, resolved with the
  Windows API rather than assuming `%USERPROFILE%\Downloads`, since OneDrive
  folder redirection can move it. `download_dir` in `config.yaml` overrides.
- **File name:** the Arena file's name, which already follows the standard
  `<Item Number> Rev <Revision>.<ext>`, sanitized (no path separators, no
  reserved Windows names). It never overwrites: an existing name gets
  ` (1)`, ` (2)`, and so on.
- **Revision:** effective by default. A WORKING or SUPERSEDED revision only
  when named, and the result always says which revision was fetched.
- **Size:** refuses files above `max_download_mb` (default 100), showing the
  size so the user can raise it. `get_file_content` returns base64, so about
  1.33 times the file size sits in memory in each server. Very large files
  would need a streaming download tool in the Arena MCP (not adopted).
- **Log:** each download appends one line to `.dilon-arena\downloads.jsonl`:
  time, item number, file GUID, file name, revision, size, SHA-256 and the
  saved path. Local only.
- **Plain copies.** A download is the file's content as Arena returns it
  (`get_file_content`). There is no watermarking or controlled-copy handling.
  *(DECIDED by the developer: uncontrolled copies are out of scope.)*

### 7.5.2 Search items (utility command)

Finds items in Arena and returns a compact list. It is read-only, so like
downloading it is **not a workflow**: no run, no claim, no run folder (§6.1).

**Why a command, when the Arena MCP already has `search_items`.** That tool
returns raw Arena records, up to 100 per page, and every record lands in
Claude's context. `find_items`, in the `arena-workflows` MCP, calls
`search_items` through the Arena MCP client (§7.3) and returns one short row
per item. A search then costs little context, and the rows have a stable
shape that other commands can take as input. *(Claude's call. The
alternative is a `compact` option on the Arena MCP's own `search_items`; I
chose one place that shapes results for the user-facing commands.)*

**Input:** free text, plus optional filters: an item-number pattern
(`WI-*`), name, category **name**, lifecycle phase name, revision, owner.
Code resolves category and phase names to the GUIDs Arena filters on, so
Claude never has to look them up.

**Output:** at most 25 rows (configurable; an offset pages through more).
Each row has the item number, name, category, revision, lifecycle phase, and
the last-modified date if Arena returns it (the builder confirms the
fields). It also gives the total match count when Arena provides it, and
"25 or more" when it doesn't.

**Follow-ups:** the item number in a row is the input that
`download_documents` (§7.5.1) and workflows accept, so "find it, then
download it" is two commands.

**Out of scope for now:** searching files, changes, quality processes or
suppliers. The Arena MCP already has search tools for those, and the same
wrapper can be added later.

**Not logged.** A read that changes nothing and isn't part of a run leaves
no record, unlike downloads, which write a file to the laptop (§7.5.1).

### 7.6 Run

```
1. Find ............ match request against description / triggers / not_for;
                     ask only if ambiguous; offer to continue open runs first
1b. Changes ........ first run of a shipped version the user hasn't
                     acknowledged: show what changed, get the user's go-ahead
                     (§7.12); start_run refuses until then
2. Validate ........ validate_workflow (§7.8); newer effective SOP -> SOP review
                     (§7.9), then back to 2
3. Dry-run check ... a never-run new or changed local revision requires a
                     passing dry run first (shipped may skip)
4. Claim ........... start_run (or claim_run to resume): creates/updates the
                     run folder, writes the claim and permit files
5. Execute ......... step by step; document handler for document steps;
                     log_step after each, which also updates the claim's
                     current step and heartbeat and renews the permit. No further validation.
6. End ............. end_run(outcome) releases the claim; asks about failure
                     if the user stopped it
7. Refine / submit .. offered when corrections were made or a gate is met
```

**Claims.**
- One claim per laptop at a time. It is a process-level lock (the server
  can't identify conversations), held in `active-claim.json`.
- `start_run` creates a run and takes the claim. `claim_run(run_id)`
  resumes an existing run in a new conversation.
- A claim is **live** if its owner process is running and its heartbeat is
  recent (default 30 minutes; the builder tunes it). A dead process or an old
  heartbeat makes it stale, and anyone may take it over.
- Claiming over a live claim requires the user's explicit yes, because the
  other conversation's next write will be refused with "run claimed
  elsewhere."
- `pause_run` marks a run `waiting` and releases the claim.
- **No claim -> the Arena MCP refuses all writes** (when the check is
  enabled). Ad-hoc Arena writes outside a workflow aren't possible on a
  standard install.

**Other rules**
- **Not every request is a workflow.** A read-only request is answered
  with the Arena MCP's read tools directly. A request to perform a
  product-specific procedure (§6.1) gets a plain answer that this isn't an
  Arena workflow, plus an offer to help record its results in Arena.
- **Environment:** real runs use the production environment named in
  `config.yaml`; the run records its environment. Runs in any other
  environment don't count toward gates or SOP currency. *(Claude's call.)*
- **Unreviewed label:** every run of a `local` workflow says so.
- **Fallback:** the user may run the shipped version instead of their local
  one; logged as a failure against the local version.
- **Dry run:** `start_run(dry_run=true)`; the claim carries the dry-run flag
  (§7.1). A dry run **passes** when every step is reached without errors and
  the user confirms the complete list of writes it would have made. No
  sandbox environment is involved; users don't have sandbox access.
  **OPEN, needs the developer's decision.** A preview write
  (`dry_run=True`) returns the request body but **no new identifier**
  (verified for `create_change` and `upload_file_content`), so a later step
  that needs the record an earlier step would have created has nothing real
  to point at. *Proposed:* the handler substitutes symbolic placeholders
  (`<new:change>`) for such identifiers and previews the later calls with
  them; the dry run passes when every step's writes preview without error;
  and the dry-run summary says plainly that Arena's acceptance of a
  dependent step can't be checked until the earlier record exists. The
  alternatives are a read-only preflight, or stopping the dry run at the
  first create.
- **Corrections:** a correction is the user rejecting, changing or redoing
  something the workflow's guidance produced: a proposed value, a write
  before it runs, or the order of steps. Supplying or changing the user's
  own inputs is not a correction. Claude reports each one through `log_step`;
  at `end_run` Claude lists the corrections and the user confirms them
  before they're recorded.
- Claude may go back to an earlier step; revisiting is logged.

**Run states:** `in_progress` -> `waiting` (paused on something outside the
run, e.g. ECO in routing) -> `completed` | `canceled` | `abandoned`.
- `abandoned` only after 30 days with no activity **and** no movement of
  the run's Arena object in that time. Evaluated locally at server startup.
- A run resumes only on the same laptop (so, the same user), and finishes
  on the revision it started on; on resume the user is told if a newer
  shipped version has since arrived.

**Outcome classification:**
| Outcome | Counts as |
|---|---|
| completed (incl. canceling an ECO through the workflow) | success |
| user declares failure (any time), or confirms a stopped run was a failure | failure |
| fallback to shipped | failure |
| abandoned | neutral (excluded from success rate; shown as a count) |

**Verifying outcomes** *(Claude's calls)*: every workflow ends in an Arena
state (§6.1), so every outcome is checkable. `outcome` is structured (see
§7.2); the run's `run.json` stores the object's identity. Code, not
Claude's judgment, checks the object's state at `end_run`, whenever the run
is resumed, and at server startup for open runs. There is no
user-confirmed "done" outcome.

Outcomes count toward the gates of the revision the run **started on**.

**Finishing a run nobody is present for.** When the startup or resume check
finds a waiting run's object in a target state (an ECO approved weeks later),
code finalizes the run as `completed` with no user present. Corrections that
Claude reported but the user never confirmed are counted as corrections (the
conservative direction for the gates) and marked `unconfirmed`. At the next
session Claude tells the user the run completed and offers to review them.
*(Claude's call.)*

### 7.7 Define

```
1. Duplicate + scope .... compare to existing workflows; offer to run/refine one;
                          confirm this is an Arena interaction, not a product
                          procedure (§6.1), and redirect if not
2. Purpose + outcome .... what, who, trigger, the Arena state that means
                          "done"; description, triggers (user's request
                          first), not_for
3. SOP basis ............ user names SOPs or Claude searches the SOP index
                          (§7.8.1); pin validated_rev to the current
                          EFFECTIVE revision;
                          read text; user marks in-scope (what is done and
                          recorded in Arena) vs out-of-scope clauses
4. Draft steps .......... from how the user works today + in-scope clauses
5. Coverage check ....... every in-scope clause has a step; every step has
                          sop_refs (or a confirmed [] / practice reference)
6. Tools ................ read tools inferred; write tools for document steps
                          taken from the handler (§7.3); all write tools
                          confirmed in plain words; banned tools refused
                          with the reason
7. Documents ............ item, source, compile mode, file category (suggested
                          from other workflows with the same prefix),
                          associations (fresh per document), sections with
                          populate guidance and from_steps
8. Assemble + validate .. version 1, trust local
9. Plain-words review ... steps, clauses, every Arena write, documents, "done"
10. Save ................ local\
11. Dry run ............. required before the first real run
12. Export / submit ..... offered, never automatic
```

### 7.8 Validate workflow

A tool in the `arena-workflows` MCP (`validate_workflow`), deterministic
code, called before Run, Define-save, Export, Import, refinement saves,
submission and release.

1. **Syntax:** the rules in §7.2.
2. **SOP currency:** each SOP in `sops:` against its current EFFECTIVE
   revision. Newer effective -> divert to SOP review, unless `sop-reviews\`
   holds a no-impact review for that revision. Newer WORKING ->
   informational note only.
3. **Coverage report:** every in-scope clause against the steps that cover
   it, uncovered clauses, and steps with no SOP basis. Deterministic output;
   included in every submission (§7.11).

### 7.8.1 SOP index

A cached list of the SOPs in Arena, kept current from Arena itself, so the
rest of the system can reason about SOPs without a live lookup every time.

**Where it lives, and what it is.** Not in the skill: a plugin is static
content that syncs on its own schedule, and an index that is out of date is
worse than none. It lives on each laptop (`.dilon-arena\sop-index.json`),
built by the `arena-workflows` MCP from Arena through the Arena MCP (§7.3).
The skill's instructions tell Claude to consult it. It is a cache and an
accelerator, **never the source of truth**: `validate_workflow` and SOP
review still read Arena live (§7.8, §7.9), so a stale index can delay a
warning but can't make a workflow pass. *(Claude's call.)*

**Contents, per SOP:** item number, title, item GUID, the effective revision
(revision and effective date), the working revision if there is one, the
status of each revision, and `checked_at`. That is all: the index is a list
of what exists. It never downloads SOP files or reads their text.

**How it is built.** Find the Standard Operating Procedure category by name,
page through `search_items` over it, then `get_item_revisions` per SOP to
separate the effective revision from a working one. A full refresh costs
about one call per SOP plus the search pages, which counts against Arena's
API quota; the builder paces it and refreshes incrementally where Arena's
modified times allow.

**When it refreshes**
- at server start, when it is older than 24 hours, in the background and
  never blocking;
- while the server runs, every 24 hours (configurable);
- at `start_run`, live, for the SOPs that workflow pins;
- on request ("refresh the SOP index").

Whenever the index is shown or used it states how old it is.

**What uses it**
- **Define** (step 3) searches it by topic to propose SOPs, then reads the
  chosen SOP's text live.
- **Validate** pre-checks each `sops:` pin against it and warns when a pinned
  SOP no longer exists or is no longer effective. The authoritative check is
  still live.
- **Proactive drift scan.** After each refresh the server compares every
  workflow's `sops:` pins (shipped and local) with the index. When an SOP's
  effective revision has moved, `list_workflows` returns an `sop_notice`
  ("SOP-00004 Rev 27 became effective on <date>; these workflows will need
  an SOP review: ..."), which the skill tells Claude to relay at the start
  of the conversation, like the update notice. Users hear about a change
  before a run diverts, not during it.
- **Developer-side report.** The same scan, run in Claude Code over the
  shipped workflows only, tells the developer which shipped workflows are
  behind a changed SOP, so a reconciled version can be released before each
  user runs their own review (§10).
- **Commands:** `find_sops(query)` and `refresh_sop_index`, the "SOP index"
  entry point (§7.5).

**Not in the index:** SOP files, SOP text or clause outlines (read live only
when Define or SOP review needs them, §7.7, §7.9), and anything from
workflows.

### 7.9 SOP review

Triggered when validation finds a newer effective SOP revision. Runs on the
user's laptop; its result affects only that user's working version.

1. Fetch both revisions' text (`get_item_revisions` -> revision GUID ->
   `get_item_files` -> `get_file_content`). Diff the **docx** (keeps
   headings and clause numbers); fall back to the pdf when there's no docx.
2. Map clauses between revisions by **number and heading text**, so a
   renumbered clause (e.g. 5.3 becoming 5.4) is recognised and the workflow's
   `sop_refs` are updated rather than silently pointing at a different
   clause.
3. Diff the **whole** SOP, not only referenced clauses; flag new or changed
   clauses that are neither covered by a step nor marked out of scope.
4. No impact -> store the review (step 6) and continue the run. The
   workflow file is **not** changed, so a shipped workflow stays shipped and
   no gates reset. The run shows "SOP-00004 Rev 27: AI review found no
   impact (unreviewed)."
5. Impact -> propose step changes; on the user's yes, save the result as
   the user's local version (`origin: sop-review`, labeled unreviewed),
   require its dry run, then run it.
6. Store every review, impact or not, in `sop-reviews\`, keyed by (workflow
   ID, SOP number, from_rev, to_rev), so it isn't redone. A recorded
   no-impact review counts as meeting SOP currency (§7.8) for that SOP
   revision; the pin in the workflow file stays as it was.
7. **Offer a submission immediately**, flagged `sop-review`: this is an AI
   compliance judgment on a regulated procedure, so the developer should see
   it no matter how many runs it has. No gate applies.

Each user who hits the new SOP revision gets their own independent AI
review. Divergent interpretations are expected until the developer releases
one reconciled version; §10 records this.

### 7.10 Refinement

- A refinement is any change to the workflow document. Changing a run's
  inputs (a different part number or item) is not a refinement.
- Refining a shipped workflow creates the user's single local version with
  `base` set. Refining a local workflow edits it. A user never has two
  local versions of one ID.
- Every refinement bumps `version`, adds a `changelog` entry, and **resets
  the gates** for the new revision.
- A refined revision needs a **passing dry run before its first real run**.
  Trigger-only changes are exempt (no step changes).
- **Learned triggers:** the local log records the phrase the user said,
  which workflow matched, and whether the user corrected the match. At the
  end of a run whose match was corrected, the user is shown the phrase and
  edits or approves it, and it is added to the local workflow's `triggers`.
  Phrases stay local until a submission carries them.
- **Revert to shipped:** moves the local version to `archive\`; the shipped
  version is used again.

### 7.11 Gates and submission

Gates are evaluated **by the server on the user's laptop at `end_run`**,
as plain code over that user's local runs for the current revision:

| Gate | Value |
|---|---|
| Runs on current revision (production environment, not dry-run) | >= 5 |
| Success rate (abandoned excluded) | >= 80% |
| Corrections per run, last 5 runs | <= 0.5 |
| No new revision for | 14 days |
| SOP refs current, validator passes | required |

Starting values; revisit after the first few submissions. The old
distinct-users and total-runs gates are gone: one laptop can't count other
users, and the developer sees how many people independently submit.

When every gate is met, `end_run` tells Claude to offer **Send to
developer**. The user may also send at any time below the gates; the email
is then labeled "below threshold." Nothing is sent without the user.

**The submission** is a zip in `outbox\`, plus an email draft:
- the current `workflow.yaml` and, for a refinement, the shipped base and a
  step-level diff;
- for each run counted toward the gates, its `run.json`, `log.jsonl` and
  `arena-writes` files (full local records, so they contain Arena
  identifiers and the phrases users said; never the `documents\` folder, §7.4.1);
- the metrics table, correction hotspots by step and SOP clause, and
  the Arena-verified outcome of each run;
- the validator's coverage report and the changelog;
- a plain-words summary of what changed and why. It is AI-written and
  labeled as such, so Quality can read it without reading YAML.

**Sending.** The draft is created through Outlook COM, **displayed, not
sent**, so the user reviews exactly what leaves the laptop. Classic Outlook
only (new Outlook has no COM). Fallback: a `mailto:` link with a short body
and the path to the saved zip to attach by hand.

**Release (developer).** The developer reviews the submission, merges it
with any others for the same workflow, gets Quality's approval by email,
bumps the version, sets it shipped in the repo, writes a **plain-words
changelog entry** for each changed workflow (users see it in the change
notice, §7.12), and cuts a GitHub release. Quality's sign-off and the
submitted logs are **not** recorded in the public repo or release notes;
the developer keeps them privately.

### 7.12 Updates

**Release contents** (GitHub Release of the public repo):
- `manifest.json`: release version, definitions version, minimum server
  version, the pinned Arena MCP version (`arena_mcp_version`), SHA-256 of
  every shipped file.
- A definitions bundle (the shipped workflows).
- A full installer zip (both servers, compiler, installer).

**Check.** When the `arena-workflows` server starts, it asks GitHub's
unauthenticated releases API for the latest release, in a background thread
with a short timeout; failure is silent. The result is cached in
`update-cache.json` (at most one check a day). `list_workflows` returns an
`update_notice` whenever the cache shows a newer release, and the skill
tells Claude to open every conversation with it until the user updates.
This is a reminder Claude relays, not a UI banner, and it repeats until the
update is applied.

**Three things update, by three different paths.** A skill can't update
anything: Desktop manages skills, and skill code runs off the laptop, so only
the MCP can change files on it.
- **Definitions only** (data): the **Update** entry point downloads the
  bundle, verifies it against `manifest.json`, validates every workflow, and
  writes them to `shipped\`. No restart. Refuses a bundle whose
  `requires_server` is newer than the installed server and says to run the
  installer instead.
- **Server code:** the notice tells the user to download the installer zip
  from the release, re-run the installer, and restart Claude Desktop. The
  server never replaces its own code. *(Claude's call: Desktop is running
  the code, and automatic code replacement from a GitHub account would
  mean one compromised account runs code on every laptop.)*
- **The plugin and its skills:** updated by the platform, not by anything
  we build. The Owner turns on automatic syncing for the marketplace; when
  the repo changes, the platform re-reads the manifest and replaces the
  plugin, and members get it on their next session or plugin refresh (sync
  can take up to ~30 minutes, per Anthropic's docs). The plugin version in
  `plugin.json` is the release trigger, kept in sync with `VERSION.txt` as
  today. There is no "update skill" tool: nothing on the laptop can change a
  Desktop-managed plugin. As a cheap guard against a lagging sync or a
  member who toggled the plugin off, the skill declares a `skill_version`
  and passes it to `list_workflows`; the server returns a `skill_outdated`
  notice when it's behind the minimum the server needs.

**When a shipped workflow updates** (at apply time):
- The new version is written to `shipped\`. The version the user last
  acknowledged stays in `acknowledged\` until they acknowledge the new one,
  so a diff is always available even if they skipped releases.
- A **local version** of that ID (a refinement, or the user's own workflow
  that the developer has now shipped) is **never deleted**. It moves to
  `archive\` and the shipped version becomes the working version. The
  shipped version is the one the developer and Quality reviewed, and the
  single-working-version rule holds; the archive lets the user compare and
  restore.
- Local versions that were never sent in a submission are listed, and the
  user is offered a submission first. This doesn't block the update.
- A local version whose content matches the new shipped version (ignoring
  version, trust, author and changelog) is archived with no prompt: the
  developer incorporated it as-is and nothing is lost. *(Claude's call; the
  builder defines the comparison.)*
- **Restore:** Refine can recreate an archived version as the local version.
  It counts as a refinement (revision bump, gates reset, dry run before its
  first real run), keeps `base` pointing at the version it was built on, and
  is flagged base-outdated. Automatic rebasing onto the new version is out
  of scope.

**First run after an update (change notice).** The release may not contain
what the user had, so the user is told what's different before first using
the new default.
- `update-state.json` records, per workflow ID, the last shipped version
  the user acknowledged.
- When the user runs a workflow whose current shipped version they haven't
  acknowledged (including one they've never run), `get_workflow` returns a
  `change_notice` and `start_run` refuses until
  `acknowledge_workflow_change(id, version)` is called. Claude shows the
  notice and gets the user's go-ahead first. Like the update notice, this
  relies on Claude relaying it. Dry runs are covered too.
- **The notice is computed by code, not recalled by Claude.** It contains:
  1. *New default vs. the version the user last acknowledged:* steps added,
     removed or reordered; changed guidance (before and after, per step); SOP
     pins that moved; **write tools added or removed**, called out; changed
     documents and outcome; changed description and triggers; and the
     developer's plain-words changelog entry for each version in between.
     Several skipped releases collapse into one diff.
  2. *If the user's local version was archived by this update: new default vs.
     their archived version*, what the default adds, what of theirs it
     doesn't contain, and the restore option.
  3. *For a workflow new to this user:* its description, steps and every
     write tool.
- Claude may put the notice in plain words but only from the returned diff,
  and says that it covers the workflow definition only. Changes in the
  server code (for example the document handler) are in the release notes
  behind the update notice, not here.
- A waiting run finishes on the revision it started on; on resume the user
  is told a newer default exists for their next run.

### 7.13 Import safety

- Imported files are validated, then shown as a preview: trust level,
  author, SOP refs, and every write tool. The user must say yes.
- Imports land as `local` (labeled unreviewed, `origin: imported`). An
  imported file reusing a shipped ID is accepted only as a refinement
  (`base` must match) and replaces the user's local version after
  confirmation.
- Banned tools and the permit check apply as everywhere else.
- An imported file has not been through the interview (§6). Before its first
  real run the user sees the import preview and the validator's coverage
  report, and it needs a passing dry run on this laptop. *(Claude's call.)*

### 7.14 What ships

**Installer** (`installer/Install-ArenaMCP.ps1`; extended):

| Piece | Status |
|---|---|
| Arena MCP | **Own repository** (DECIDED). Gains the opt-in write permit and call log, and reads its state from `ARENA_HOME`. Packaged as a Python package; this repo pins a released version (`arena_mcp_version` in `manifest.json`) and the installer builds it into the venv |
| `arena-workflows` MCP | New; lives in **this repo** (DECIDED: it holds the code this repo depends on). Second Claude Desktop entry, same venv |
| Behavior skill `dilon-arena-workflows`, shipped in the existing `dilon-arena-skills` plugin from this repo's marketplace (Owner adds it as an org marketplace, Required, auto-sync); carries a `skill_version`; no definitions | New |
| Server instructions (short fallback: call `list_workflows` first; relay notices) | New |
| Tools: `list_workflows`, `get_workflow`, `save_workflow`, `validate_workflow`, `import_definition`, `export_definition`, `get_sop_revision_text`, `start_run` (incl. dry-run), `claim_run`, `pause_run`, `log_step`, `end_run`, `list_open_runs`, `build_submission`, `check_update`, `apply_update`, `acknowledge_workflow_change`, `compile_document`, `download_documents`, `find_items`, `find_sops`, `refresh_sop_index` | New |
| MCP prompts: Run, Browse, Define, Refine, Validate, Export, Import, Send, Update, Download, Search, SOPs | New |
| Document handler (standard document interaction; reaches Arena only through the Arena MCP), from `dilon-arena-eco-creator/scripts/` | Moved |
| Permit-file JSON Schema | Owned by the Arena MCP repo; this repo keeps a pinned copy and validates what it writes against it; no shared code |
| Document compiler, vendored from `dilon-tools@2.0.3`; records `vendored_from` | Vendored |
| Compiler dependencies: `pandoc`; `python-docx`, `docxcompose`, `pyyaml`, `jinja2`; Word for docx->pdf; post-install `check_deps` | New in installer |
| Outlook COM dependency (`pywin32`) | New in installer |
| Workflow schema | New |
| Initial shipped workflows | New; the installer zip includes the current release's `shipped\` |
| Setup: `%USERPROFILE%\.dilon-arena\`, `config.yaml` (including the Arena MCP launch command and `permit_check`), enabling the permit check and audit trail | New |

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
| A workflow | `version` (integer revision) | the workflow file | every change (§7.10) |
| A shipped workflow | its `version` at release; `base: <id>@<version>` on refinements | `shipped\` | the developer, at release |
| A release | release version and definitions version in `manifest.json` | GitHub release | the developer |
| Server code | `VERSION.txt`; `requires_server` in workflow files | repo | the developer |
| The plugin | `plugin.json` version, kept equal to `VERSION.txt` (`tests/test_version_sync.py`) | repo | the developer |
| The behavior skill | `skill_version`, compared by `list_workflows` | the skill | the developer |
| Claim file, `run.json`, workflow file | `schema` | each file | when its format changes |

### 7.15 Migration

- **First: move the Arena MCP to its own repository** (DECIDED), keeping
  history (`git filter-repo` over `arena_mcp/` and its tests). Open: it was
  originally copied from `~/arena-mcp`; whether to seed the new repo from
  this copy (which has diverged) or from the original is undecided. Until the
  old skill scripts are retired, `skills/dilon-arena-eco-creator/scripts/
  _arena_import.py`, which imports `arena_mcp_server` by a path inside this
  repo, is changed to import the installed package so the current ECO
  process keeps working.
- `dilon-arena-eco-creator` and `dilon-arena-eco-canceler` are ported to
  shipped workflows. The ports are developer-authored, so gates are waived,
  but they go through the normal path: dry run, Quality email sign-off,
  release. *(Claude's call.)*
- Once the ECO port works, the old per-purpose skills under `skills/`
  (`dilon-arena-eco-creator`, `-eco-canceler`, the document standards) are
  retired (content stays in git history). Not before, so there is always a
  working ECO process. The **plugin and marketplace stay**: they become the
  delivery vehicle for the behavior skill(s) (§7.5), keeping the
  `VERSION.txt` / `plugin.json` sync test.
- `dilon-arena-document-standard-*` and `-definer` are retired. The
  common rules become the standard document interaction; PL/RE's reissue
  rule moves into it; category and association knowledge informs the
  ported workflows' document definitions.

### 7.16 Testing

Follows the repo's `pytest` + `respx` approach and its proportionality rules:
tests for real logic, none for wording or layout.

- **Arena MCP (in its own repo):** its existing read and write tiers move
  with it, plus the write permit (refuses without a live permit, refuses a
  tool not in `allowed_tools`, refuses an environment mismatch, allows only
  `dry_run=True` under `dry_run_only`), the call log it writes (allowed and
  refused, with `context` copied), and permit-file schema validation.
- **Contract (in this repo):** a test checks that the pinned Arena MCP
  release still provides every tool and field listed in
  `contract/arena-tools-used.json`.
- **`arena-workflows`, against a stub Arena MCP:** validator rules and SOP
  currency (including recorded reviews); gate computation from `run.json`
  files; run lifecycle, claim takeover and staleness; rebuilding `run.json`
  from the log; the change-notice diff; document-handler sequences and
  resume after interruption; `find_items` shaping; `download_documents`
  naming, sanitizing and size cap; SOP index refresh and drift scan; the
  submission zip (never contains `documents\`).
- **Not tested:** MCP prompt wording, skill text, the look of the Outlook
  draft (checked by spike 3).

## 8. Left to the builder

- Module layout of `arena-workflows` in this repo and of the Arena MCP in
  its own; tool signatures, error shapes.
- Packaging the Arena MCP as a Python package (project file, entry point, a
  wheel attached to each of its releases) and how the installer installs the
  pinned version into the venv, so no submodule is needed.
- JSON Schema (or equivalent) for the workflow file (§7.2) and the claim
  file (§7.1), with a version field on both.
- How the permit check is attached to write tools (wrapping `mcp.tool`
  registration in `server/core.py` is the likely route) and how it
  classifies `audit_pack_*` and snapshot tools.
- How `arena-workflows` starts and supervises its child Arena MCP (launch
  command from `config.yaml`, startup time, per-call timeouts, restart on
  failure and at `start_run`, stdio hygiene on Windows), using the MCP
  Python SDK's client.
- Claim heartbeat interval and staleness threshold.
- Outlook COM draft creation and the `mailto:` fallback.
- Release download, hash verification, and the definitions-bundle layout.
- Text extraction libraries for docx/pdf and the diff algorithm, as long as
  clause numbers and headings are preserved.
- How trigger overlap is measured for the validator warning and the
  duplicate check.
- Run-folder pruning policy.
- Exact MCP prompt wording.

## 9. Spikes and facts needed before building

**Spikes** (each is a throwaway test; none should produce product code):
1. **Desktop behavior:** are server `instructions` honored; do MCP prompts
   appear in the prompt picker; does Desktop run one server process shared by
   all chats or one per chat. (The claim design works either way, but the
   answer sets the heartbeat and takeover behavior.)
2. **SOP clause extraction:** pull SOP-00004 Rev 26 and Rev 27 through
   `get_file_content` and recover clause numbers and headings from the docx.
   Auto-numbered Word headings often don't appear in extracted text.
3. **Outlook COM:** create and display a draft with an attachment from a
   server process launched by Claude Desktop.
4. **Permit check:** prove a wrapped write tool refuses without a claim and
   allows `dry_run=True` under a dry-run claim; then walk a dry ECO release
   through the handler with placeholders (§7.6).
5. **[DEFERRED: not run now, developer's decision 2026-12-03] Plugin from
   an org marketplace driving the local MCP** (needs the org
   Owner): put a trivial test plugin in a **test** marketplace repo; its one
   skill says "call `whoami` on the Arena MCP and report the result." The
   Owner adds that repo as an org marketplace with auto-sync on. Confirm: it
   installs as Required; the skill appears in the Chat tab, triggers on its
   description, and calls the local tool; then push a changed version and
   time how long members take to receive it.
6. **[DEFERRED: not run now, developer's decision 2026-12-03] Installing
   the MCP servers with the plugin:** full test plan and
   decision table in §9.1. The developer reports that plugins bundle an MCP
   server properly, and this Claude Code session shows plugin-bundled
   servers working, but that isn't yet shown for Claude Desktop's Chat tab or
   for *this* server (Python; local disk, Word and Outlook COM, Arena
   credentials). **Until §9.1 passes, the design assumes the installer
   delivers the servers (Design B, §7.14).**
7. **Arena MCP as a child of `arena-workflows`** (§7.3): with the MCP Python
   SDK's stdio client, start the Arena MCP from a server process that
   Claude Desktop launched on Windows; make a read call and a `dry_run=True`
   write call; confirm the permit check and the call log see them; kill the
   child and confirm the parent restarts it; confirm two Arena MCP processes
   don't interfere through the token or the persisted environment state.

### 9.1 Test plan: install the MCP servers with the plugin (deferred)

*Deferred with spike 6: the design stays on Design B until this is run.*

**Why:** if the plugin can carry the servers, server code and shipped
definitions update through the plugin sync, the installer shrinks to a
one-time setup, and two risks (§10 "Code updates are manual", the
GitHub-release update machinery in §7.12) largely go away.

**Setup (throwaway, nothing sensitive):** a separate **test marketplace
repo** (not this one), added by the Owner as an org marketplace with
auto-sync on and the plugin set to Required. The test plugin contains:
- a `.mcp.json` declaring a trivial stdio server `probe` (Python) with one
  tool, `probe_env`, and a second server `probe-b`;
- a skill that tells Claude to call `probe_env` and report;
- a small bundled file `definitions\probe.yaml`.

`probe_env` reports: operating system and user home path; whether it can
create `%USERPROFILE%\.dilon-arena\probe.txt`; whether it can start Word and
Outlook through COM (then quit them); its own plugin directory and whether it
can read `definitions\probe.yaml`; the Python version and whether `mcp`,
`httpx` and `pyyaml` import; and whether it can read a credential-shaped
value from a user-level environment variable and from a file in
`.dilon-arena\` (never from the plugin).

Before the Owner adds the test marketplace, run the `plugin-dev`
`plugin-validator` agent on the test plugin, so structure errors don't get
mistaken for platform behavior.

**Expected mechanics** (from the `plugin-dev` plugin's MCP and structure
guidance, which describes **Claude Code**; Desktop is what this test
verifies):
- `.mcp.json` at the plugin root (or `mcpServers` in `plugin.json`). A stdio
  entry takes `command`, `args` and `env`. Paths into the plugin use
  `${CLAUDE_PLUGIN_ROOT}`; user environment variables expand as `${VAR}`.
- Servers start when the plugin is enabled; configuration changes need a
  restart.
- Bundled tools are named `mcp__plugin_<plugin>_<server>__<tool>`.
- The guidance is silent on provisioning Python dependencies (check 4).

**Code changes the plugin route would need** (found in
`arena_mcp/server/config.py` and `installer/Install-ArenaMCP.ps1`):
- `load_dotenv()` finds `.env` by searching from the server's own folder,
  which under a plugin is the directory a sync replaces. Credentials must
  come from `env` entries in `.mcp.json` (user-level environment variables)
  or from an explicit path in `.dilon-arena\`. Credentials never go in the
  repo.
- `ENVIRONMENTS_DIR` and `ACTIVE_ENV_STATE_FILE` are fixed under the install
  root with no override; `snapshots\` already honors `ARENA_SNAPSHOT_DIR`.
  All three move to `.dilon-arena\`.
- The installer writes a `claude_desktop_config.json` entry for the server.
  Under Design A it must stop doing so (or the installer-registered and
  plugin-bundled copies collide, check 9).

**Checks (record pass/fail and what was observed):**
1. **Install:** the plugin reaches a member's laptop and appears in the Chat
   tab with no manual member action.
2. **Launch location:** the server runs on the laptop, not in a Cowork VM
   (home path is the user's Windows profile; can write to `.dilon-arena\`).
3. **Local capabilities:** Word and Outlook COM start (and which Outlook:
   classic or new).
4. **Dependencies:** try (a) the system Python with a one-time venv created
   outside the plugin directory, and (b) a launcher that needs no setup
   (for example `uv run` with inline dependencies, if `uv` is allowed).
   Record which works without admin rights, and the first-launch time
   against any startup timeout.
5. **Plugin directory:** the server finds its own directory and reads the
   bundled file. A file the server writes inside the plugin directory is
   **lost** on the next sync (confirms state must live outside it).
6. **Credentials:** the server reads secrets from outside the plugin; if
   Desktop offers a per-user prompt for plugin settings, test that too.
7. **Update:** push version 2 (changed tool output and changed bundled
   file). Record: time to reach the laptop; whether a running session keeps
   the old server until Desktop restarts; whether the sync fails or
   half-applies while the server is running (Windows locks files in use);
   that `.dilon-arena\` contents survive.
8. **Two servers:** both start, and both can read and write one shared file
   in `.dilon-arena\` (the permit-file contract, §7.1).
9. **Tool names:** record how bundled tools are named to Claude (the
   installer-registered server appears as `mcp__arena__*`; plugin-bundled
   ones as `mcp__plugin_<plugin>_<server>__*`) and confirm the skill text
   and the permit check, which use bare tool names, still work. Also check
   a plugin-bundled and an installer-registered copy of the same server
   don't collide.
10. **Real server, read-only:** repeat 1–3 and 5–7 with the real Arena MCP
    in the test plugin, calling only read tools (`whoami`, `get_item`)
    against the developer's own environment. No writes, no claim.

**Decision:**
| Result | Design |
|---|---|
| Checks 1–9 pass | **Design A:** the plugin carries the skills, both servers and the shipped definitions. The installer becomes one-time setup (prerequisites, credentials). Server state moves out of the install root. The change notice (§7.12) diffs the plugin's bundled definitions against `acknowledged\`; the GitHub-API check, `apply_update` and manifest hashes are dropped. |
| Launch works, but dependencies or credentials fail (4 or 6) | **Design A′:** the plugin carries skills, server code and definitions; the installer remains for the venv, dependencies and credentials, and the plugin's `.mcp.json` points at that venv. |
| The server doesn't launch on the laptop or isn't reachable from the Chat tab (1 or 2) | **Design B (current text):** installer plus GitHub Releases deliver servers and definitions; the plugin carries the skills only. |

**Decided, pending spike 5: skills delivered by the plugin** (§7.5). They
replace MCP `instructions` as the primary entry point, since Desktop may not
honor `instructions` (spike 1). The skill does **not** carry workflow
definitions, so the public-repo exposure of shipped definitions (§10) is
**still open**: moving definitions into the plugin would split the source
of truth between the plugin (off the laptop) and the MCP's local files, and
the change notice (§7.12) needs local state a skill can't read.

**Facts from IT / the Claude admin**
- **Known (from Anthropic's docs):** Dilon is on a Team plan. Team can
  provision skills org-wide through an org **Owner**; group targeting is
  Enterprise-only, so provisioning goes to every member. Provisioned skills
  are enabled by default and appear in Desktop's Chat tab; members can
  toggle them off. An Owner must have "Cloud code execution and file
  creation" and "Skills" on in Organization settings > Plugins & skills >
  Policy (Team has code execution on by default).
- **Known (plugins):** an Owner can add a marketplace from a GitHub repo
  (`owner/repo`) with automatic syncing; each plugin gets an install setting
  (Installed by default / Available / Required / Not available); Required
  plugins install automatically and members can't edit them; changes reach
  members on their next session or refresh (up to ~30 minutes). Plugins
  appear in the Chat tab, Cowork and Claude Code. Cowork and Skills must both
  be enabled for the org to use marketplaces. Hooks and sub-agents run only
  in Cowork. Group targeting is Enterprise-only.
- **Not stated in the docs, ask the Owner / test:** whether Cowork is
  enabled for the org; what the skill
  sandbox can reach; whether a skill's instructions can drive the local
  Arena MCP tools [Likely, since a skill is instructions Claude reads, but
  untested]; and whether a plugin's `.mcp.json` reaches a local stdio server
  from the Chat tab.
- Who the org Owner is, and whether they'll add this repo as an org
  marketplace and set the plugin to Required (a one-time step, not per
  release, if auto-sync works).
- **Ask Quality (not IT):** whether this tooling counts as quality-system
  software (§10). If it does, the plan gains validation deliverables.
  (Whether local workflows may write to production is decided: yes, after
  the interview, §6.)
- Microsoft Word on users' work laptops (docx->pdf).
- Whether the installer may install `pandoc` and `pywin32`.
- Classic Outlook (COM) or new Outlook on users' laptops.
- Whether laptops can reach `api.github.com` and GitHub release downloads.

## 10. Risks

- **The repo is public, so shipped workflows are public.** DECIDED by the
  developer. The repo is already public (verified), and it already holds
  process documentation (`docs/requirements/`), SOP numbers and document
  standards; shipped workflows will add SOP-derived step guidance to that.
  Rules that follow: Quality sign-off records, submitted logs and anything
  from a user's Arena content never go in the repo, its issues or its
  release notes; no credentials or Arena workspace identifiers in
  definitions. Git history is public too. A heuristic scan of history on
  2026-12-03 found no token-shaped credential values (only code expressions
  and short placeholders); run a proper secrets scanner (for example
  gitleaks) before the first workflow release, since a leaked secret can't
  be unpublished.
- **Unreviewed workflows in real use.** DECIDED by the developer: local
  workflows may write to the production Arena environment once they have been
  through the interview (§6), labeled unreviewed. Arena's change routing is
  the backstop for change records; workflows that don't end in a routed
  change have none. Still open for Quality: whether the tool counts as
  "software used in the quality system" (ISO 13485 §4.1.6; 21 CFR
  820.70(i)). If it does, the plan gains validation deliverables.
- **Divergent SOP reviews.** Each user's AI review of a new SOP revision is
  independent and may differ. Mitigated by the immediate `sop-review`
  submission and by affecting only that user's copy; not prevented. The SOP
  index's developer-side drift report (§7.8.1) lets the developer release a
  reconciled version before users hit the change, which removes most of the
  divergence for shipped workflows.
- **The developer is the merge point.** Several users may refine the same
  shipped workflow and each submit it. Acceptable at ≤10 users.
- **The workflow/procedure boundary will be tested at the edges.** Some
  steps sit on the line (for example, recording an NCR disposition: a
  judgment made outside Arena, or an Arena sign-off). Define's scope check is
  Claude's judgment; the validator catches only the structural cases (no
  write tool, literal item numbers).
- **Gates measure satisfaction, not correctness.** A workflow that skips an
  SOP clause but works smoothly passes every gate. The coverage report and
  the developer + Quality review are the real control.
- **Any change resets gates.** A workflow refined often may never reach the
  threshold; the user can send below threshold.
- **Logs in submissions contain Arena content.** The user sees the draft
  before sending, and it goes to the developer inside Dilon's tenant.
- **Producer definitions for the ECO workflow are new territory.** Until
  most documents are produced by workflows, ECO releases mostly take the
  fallback and ask the user for category and associations.
- **A new default can silently regress a user's own improvements.** The
  change notice, the archive and Restore reduce this but don't prevent it:
  if the developer merged a submission differently than the user would
  have, the user finds out only if they read the notice.
- **Code updates are manual** (Design B). A bug in the validator, permit
  check or document handler needs an installer re-run on each laptop. Design
  A/A′ (§9.1) would remove this, at the cost of depending on the platform's
  sync: on Windows, a sync that replaces files a running server has open
  may fail or half-apply (check 7).
- **The plugin sync is the platform's, not ours.** Auto-sync can lag
  (~30 minutes per Anthropic's docs), requires Cowork and Skills to be
  enabled for the org, and members can toggle a non-Required plugin off. The
  `skill_version` handshake detects a stale or missing skill but can't
  repair it. A locally edited plugin file makes the client warn before
  overwriting; members can't edit org-managed plugins.
- **Server-side enforcement is name-level.** The permit check restricts which
  write tools run, not which items they touch.

## 11. Deferred

- Build order (a proposal exists in the brainstorm doc, written for the
  superseded design).
- Run handoff between users.
- Peer sharing beyond exported files.
