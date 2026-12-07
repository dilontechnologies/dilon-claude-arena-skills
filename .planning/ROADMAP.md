# Roadmap: Dilon Arena Workflow Learning Loop

## Overview

This roadmap takes Dilon's Arena PLM tooling from one engineer's ECO skill to a learning loop: non-developers run Arena change processes from Claude Desktop with writes controlled and traceable to the SOP, refine those workflows, and send proven refinements to the developer for release to everyone. It starts with four horizontal foundation phases (design, environment, spikes, Arena MCP repository split) that deliver no user capability, then switches to vertical slices. The first vertical phase is the thinnest end-to-end slice that works and can be demonstrated (a dry-run ECO through the workflow engine, the permit and the document handler). Every later phase adds capability on top of that working system, and the last one closes the loop once, which is the v1 done event.

**Everything after the spike phase is provisional.** The design source is a hypothesis until the spikes finish. Spikes 1, 4, 6 and 7 can overturn parts of it, and the post-spike design revision (Phase 3) revises the design, the requirements and this roadmap from their findings. Phases 1-3 are firm. Phases 4-12 are provisional; the table below shows which are most exposed to which spike.

| Phase | Most exposed to | What a finding could change |
|-------|-----------------|-----------------------------|
| 4. Arena MCP repository split | Spikes 4, 6, 7 | Permit refusal rules and call-log shape (4); package form and where state lives (6); whether two Arena MCP processes interfere through the token or persisted environment state (7) |
| 5. Thin slice | Spikes 4, 7, 1 | The dry-run placeholder design and the permit walk (4); whether the Arena MCP runs as a supervised child on Windows (7); claim heartbeat and takeover, which depend on one server process per install or per chat (1) |
| 6. ECO shipped workflows | Spikes 4, 6, 7 | Real writes depend on the permit behavior proven in 4; under Design A the manifest-hash check (ENG-03) is dropped (6); restart-after-kill behavior shapes run recovery (7) |
| 7. Validator and SOP | Spike 2 | If clause numbers and headings cannot be recovered from the SOP docx, the coverage report and the review's clause mapping change (pdf fallback or another method) |
| 8. Test harness | Spikes 1, 4 | The harness likely drives Claude through the API or Claude Code, so a pass is not evidence about Desktop until spike 1 shows how scriptable Desktop is; replay depends on the dry-run behavior proven in 4 |
| 9. Release, update, entry points | Spikes 6, 5, 1, 3 | Design A, A' or B reshapes REL-01 to REL-07 (A drops the GitHub update path, manifest hashes and `apply_update`; B keeps them); 5 decides whether the plugin installs as Required and its skill triggers in Chat; 1 decides whether MCP prompts and server `instructions` work; 3 settles which Outlook the installer must expect |
| 10. Refinement, gates, submission | Spikes 3, 1 | Whether an Outlook draft with an attachment can be created from a Desktop-launched process (3); how the Send entry point is reached (1) |
| 11. Define, import, export, utilities | Spike 1 | Whether these commands can appear in the prompt picker |
| 12. Verification and loop closure | Spike 8, 3 | Whether the developer's inbox can be read and what else can notify the developer (8); the verification trigger is decided after the spikes |

**Decisions to close before the phase that needs them**

- Which copy seeds the new Arena MCP repository (this diverged copy or the original `~/arena-mcp`): before Phase 4 starts.
- The dry-run placeholder design for writes that depend on records an earlier preview would have created: resolved by Spike 4 in Phase 3, implemented in Phase 5.
- Whether Quality treats this tooling as quality-system software (ISO 13485 4.1.6, 21 CFR 820.70(i)): ask during Phase 3 at the latest. A yes adds validation deliverables to Phase 9.
- How the harness treats free-text fields (form checks, user-supplied text, or mixed per field): before Phase 8 is planned.
- The submission-verification trigger: decided after the spikes, before Phase 12 is planned.
- Assumption to confirm: an Anthropic API key and budget exist for the verification step (Phase 12) and the harness (Phase 8).
- Outside this repo: Spikes 5 and 6 need the Claude org Owner to add a test marketplace.

## Phases

**Phase Numbering:**
- Integer phases (1, 2, 3): Planned milestone work
- Decimal phases (2.1, 2.2): Urgent insertions (marked with INSERTED)

Decimal phases appear between their surrounding integers in numeric order.

Phases 1-4 are horizontal foundations. Phases 5-12 are vertical slices.

- [x] **Phase 1: Design documentation** - The existing design extended in working sessions, every spike-dependent decision tagged in place, a folder for per-workflow design documents, and the developer's explicit approval (completed 2026-12-07)
- [ ] **Phase 2: Development environment** - Clean-checkout build, CI, stub Arena MCP and secrets scanning before deep development
- [ ] **Phase 3: Spikes and design revision** - Eight spikes answered in writing, then the design and requirements revised from the findings
- [ ] **Phase 4: Arena MCP repository split** - Arena MCP in its own repository with the opt-in write permit and call log
- [ ] **Phase 5: Thin slice - dry-run ECO end to end** - Minimal engine, claim, permit and document handler walking an ECO as a dry run
- [ ] **Phase 6: ECO creator and canceler as shipped workflows** - The real ECO processes run as shipped workflows with run recovery and resumption
- [ ] **Phase 7: Validator, SOP currency and SOP review** - On-demand validation, SOP index and notices, clause-level SOP review and coverage reports
- [ ] **Phase 8: Agent-behavior test harness** - On-demand dry-run replay of ECO scenarios checked against the Arena MCP call log
- [ ] **Phase 9: Release, update and entry points** - Another laptop installs, receives the shipped ECO workflows and updates, and runs them from Claude Desktop
- [ ] **Phase 10: Refinement, gates and submission** - Refine a shipped workflow, accumulate gate evidence, send a reviewed submission by Outlook draft
- [ ] **Phase 11: Define, import, export and utility commands** - Define from scratch, move workflows as files, find items and download documents
- [ ] **Phase 12: Developer-side verification and loop closure** - Advisory verification of a submission, a private issue, and the loop closing once

## Phase Details

### Phase 1: Design documentation
**Goal**: The detailed design in `docs/design/` is extended with the additions the developer names, every decision that waits on a spike is marked where it sits, and per-workflow design documents have a place and a build, so the developer can review the design for completeness and approve it.
**Depends on**: Nothing (first phase)
**Requirements**: TBD
**Success Criteria** (what must be TRUE):
  1. The existing sections of `docs/design/` are extended with additions the developer names in working sessions; each addition goes into the section where it fits (a new section only for a new subject), carries new information, and restates nothing; there is no new overview file. The first candidates are descriptions of the five components (Arena MCP, `arena-workflows` MCP, behavior skill and plugin, installer, release path), the three data flows (run, submission, release), and one draw.io diagram with numbered, labelled flow arrows that `compile.ps1` exports to PNG
  2. Every spike-dependent decision across all section files carries an in-place `[Spike N]` tag in the existing status-tag style, so a lookup is a search for the tag; Spikes 5 and 6 are labeled deferred, matching `09_00_spikes.md`
  3. `docs/design/workflows/` holds a stub template (Dilon front matter, then Purpose, SOP clauses traced, Steps, Write tools used, Spike dependencies), and `compile.ps1` builds the main design docx from the top-level `.md` files as before and also one docx per workflow file into `out/`, with the subfolder not leaking into the main document
  4. The developer has reviewed the design for completeness and explicitly approved it
**Plans**: 8/8 plans complete

Plans:
**Wave 1**
- [x] 01-01-PLAN.md — workflows/ folder, stub template and per-workflow docx build in compile.ps1 (criterion 3)
- [x] 01-02-PLAN.md — [Spike N] tags in place across sections 01_00 to 07_06 and 08_00 (criterion 2)
- [x] 01-03-PLAN.md — [Spike N] tags across 07_07 to 11_00, explicit spike numbering and the Spike 8 entry in 09_00 (criterion 2)

**Wave 2** *(blocked on Wave 1 completion)*
- [x] 01-04-PLAN.md — one draw.io overview diagram exported by compile.ps1, with clear draw.io failure handling (criterion 1)

**Wave 3** *(blocked on Wave 2 completion)*
- [x] 01-05-PLAN.md — developer sessions: the five component descriptions (criterion 1)

**Wave 4** *(blocked on Wave 3 completion)*
- [x] 01-06-PLAN.md — developer sessions: the three data flows, diagram aligned and placed (criterion 1)

**Wave 5** *(blocked on Wave 4 completion)*
- [x] 01-07-PLAN.md — open developer sessions for further subjects, with a gap list as an aid (criterion 1)

**Wave 6** *(blocked on Wave 5 completion)*
- [x] 01-08-PLAN.md — review packet and the developer's explicit completeness approval (criterion 4)

**Cross-cutting constraints:** <!-- gsd:generated -->
- New spike-dependent statements carry [Spike N] tags in the 01-02 convention, and no design-to-code placeholder lines are added (D-07, D-15)

Note: This phase maps no requirement IDs on purpose (`TBD` is the value GSD reads as "none"; any other text, including `None`, is parsed as an ID). Design documentation is a planning tool, not a project requirement, so the phase is defined by its success criteria. Already done (2026-12-03): the detailed spec is translated into numbered section files under `docs/design/` following the MAP_Manager layout, `compile.ps1` builds the docx without a hardcoded per-user path, and the original spec is recoverable from git history at `bb076f9`. This is the starting point the phase extends.

### Phase 2: Development environment
**Goal**: The developer can build, test and scan this repository from a clean checkout, and tests have a stub Arena MCP to run against, before deep development starts.
**Depends on**: Phase 1 (the extended design fixes the component boundaries the environment is built around)
**Requirements**: ENV-01, ENV-02, ENV-03, ENV-04
**Success Criteria** (what must be TRUE):
  1. From a clean checkout, documented commands build the Python venv and run the full test suite
  2. Opening a pull request runs the test suite in CI and reports pass or fail
  3. A test can launch the stub Arena MCP as a child process and get canned reads and dry-run write previews from it
  4. A gitleaks scan over the repository and its history has been run, and every finding is resolved or documented (this must be complete before the first workflow release in Phase 9)
**Plans**: TBD

### Phase 3: Spikes and design revision
**Goal**: The assumptions the design rests on are tested and answered in writing, and the design and requirements are revised from the findings, so every later phase builds on evidence.
**Depends on**: Phase 2 (the venv, MCP SDK and stub make the spikes repeatable)
**Requirements**: SPK-01, SPK-02, SPK-03, SPK-04, SPK-05, SPK-06, SPK-07, SPK-08, SPK-09
**Success Criteria** (what must be TRUE):
  1. A written finding answers each question for the Desktop, SOP, Outlook and permit spikes: whether Desktop honors server `instructions`, shows MCP prompts and runs one server process per install or per chat (SPK-01); whether clause numbers and headings are recoverable from SOP-00004 Rev 26 and Rev 27 (SPK-02); whether an Outlook draft with an attachment can be created and displayed from a Desktop-launched process, and which Outlook is installed (SPK-03); and whether a wrapped write refuses without a claim, allows `dry_run=True` under a dry-run claim, and lets a dry ECO release walk through the handler with placeholders (SPK-04)
  2. A written finding answers each question for the delivery spikes: the plugin-from-org-marketplace result (SPK-05), checks 1-10 of the plugin-install test plan recorded pass or fail with the result selecting Design A, A' or B (SPK-06), and whether the Arena MCP runs as a supervised stdio child that sees the permit, writes the call log, restarts after a kill and does not interfere with a second instance (SPK-07)
  3. A written finding records whether the developer's inbox can be read by Outlook COM or Microsoft Graph and what can notify the developer other than that inbox (SPK-08)
  4. Each spike leaves only a written finding in the repo; no spike code is kept as product code (SPK-09)
  5. The design documents and the requirements list are revised from the findings: each settled spike's `[Spike N]`-tagged design text is replaced and the replacement cites the spike evidence, the planning-style pages in `docs/design/` (`09_00_spikes.md`, `09_01_plugin_install_test_plan.md`, `09_02_decisions_and_open_facts.md`, `10_00_risks.md`) are revisited, the Spike 5 and 6 deferral (developer's decision 2026-12-03) is reconciled with this roadmap's scope for this phase, and any phase in this roadmap a finding invalidates is re-planned
**Plans**: TBD

### Phase 4: Arena MCP repository split
**Goal**: The Arena MCP lives in its own repository as a versioned package with an opt-in write permit and call log, and the current ECO process keeps working through the split.
**Depends on**: Phase 3 (Spikes 4, 6 and 7 shape the permit, packaging and state location); Phase 2 (CI and the stub, which this phase keeps in step with the real permit and log behavior)
**Requirements**: AMCP-01, AMCP-02, AMCP-03, AMCP-04, AMCP-05, AMCP-06, AMCP-07, AMCP-08, AMCP-09, MIG-01
**Success Criteria** (what must be TRUE):
  1. After the seed-copy decision is recorded, the Arena MCP code and tests are in a separate repository with history preserved; a tagged release installs as a Python package into the venv at a pinned version, and with `ARENA_HOME` set to a temporary folder it reads its `.env`, environments, active-environment state and snapshots from there (AMCP-01, 02, 03)
  2. With `ARENA_PERMIT_FILE` set, a write tool is refused when the permit is missing, unreadable or expired, lists a different environment, or does not list the tool; environment-changing tools and `restore_from_snapshot` are refused while a permit is live; and under `dry_run_only` a write runs only with `dry_run=True` (AMCP-04, 05, 06)
  3. Every write-tool attempt, allowed or refused, appends one JSON line to the call log with the permit's `context` copied in (AMCP-07)
  4. The permit-file JSON Schema is versioned in the Arena MCP repository and this repo's pinned copy validates a permit written for it; `contract/arena-tools-used.json` lists the tools and result fields `arena-workflows` relies on (seeded from the tools the ECO scripts call today, extended by each later phase), and a test fails if the pinned release lacks any (AMCP-08, 09)
  5. The existing ECO creator scripts import the installed Arena MCP package instead of a path inside this repo, so the current ECO process still works after the split (MIG-01)
**Plans**: TBD

### Phase 5: Thin slice - dry-run ECO end to end
**Goal**: A developer can run a minimal ECO workflow end to end as a dry run: the engine claims the run and issues the permit, the document handler works through the Arena MCP, and the user sees every write that would have been made, with nothing sent to Arena.
**Mode:** mvp
**Depends on**: Phase 4 (permit, call log and the installed Arena MCP package); Phase 3 (the revised design, including the dry-run placeholder decision)
**Spike exposure** (provisional until Phase 3 ends): Spikes 4, 7, 1. The slice is driven through Claude Code with both servers registered; the behavior skill and user entry points arrive in Phase 9.
**Requirements**: ENG-01, ENG-07, ENG-08, ENG-09, ENG-13, ENG-14, DOC-01, DOC-02, DOC-03, DOC-04, DOC-07, TST-01
**Success Criteria** (what must be TRUE):
  1. A minimal ECO workflow file validates against the versioned schema, `start_run` creates the run folder with the workflow snapshot, `run.json` and `log.jsonl`, and a dry run walks every step, shows the user the complete list of writes it would have made, and passes with nothing sent to Arena (ENG-01, 07, 13)
  2. With no claim, a write through the Arena MCP is refused; while a run holds the claim, only the step's listed write tools are allowed; a second conversation cannot take a live claim without the user's explicit yes, `pause_run` releases the claim, `claim_run` resumes the run, and a stale claim can be taken over; each `log_step` updates `run.json`, the heartbeat and the permit expiry (ENG-08, 09)
  3. The document handler computes file name, title and revision including the prototype-release letter, resolves GUIDs, decides new file record versus Update Edition, makes the write sequence through the Arena MCP as dry-run calls, records each call, resumes an interrupted sequence at the first call not done, verifies the finished documents by reading Arena, and declares the write tools each document action needs so its own calls are never refused halfway (DOC-01, 02, 03, 04, 07)
  4. `arena-workflows` starts the Arena MCP as a supervised child, restarts it at `start_run` and on failure, and refuses to run with a clear message when the child's version or tool list does not match the contract (ENG-14)
  5. The validator rules, run lifecycle and claim takeover, and handler sequences and resume built in this phase have `pytest` tests against the stub Arena MCP that run in CI; TST-01 accrues from here, and each later phase's criteria include tests for its own real logic (TST-01)
**Plans**: TBD

### Phase 6: ECO creator and canceler as shipped workflows
**Goal**: A user can run Dilon's real ECO creator and ECO canceler processes as shipped workflows, with runs that survive crashes, waiting in routing, and resumption.
**Mode:** mvp
**Depends on**: Phase 5
**Spike exposure** (provisional until Phase 3 ends): Spikes 4, 6, 7. Under Design A the manifest-hash check (ENG-03) is dropped.
**Requirements**: ECO-01, ECO-02, ENG-03, ENG-10, ENG-11, ENG-12, ENG-15, ENG-18, DOC-05, DOC-06, DOC-08
**Success Criteria** (what must be TRUE):
  1. A user can create and populate an ECO, Deviation or Admin Correction through the shipped ECO creator: title and description conventions, change-level screening, the required assessment fields, affected items with lifecycle phase transitions, file attachment, and routing to the Change Administrator, with each step traceable to its SOP-00004 clause (ECO-01)
  2. A user can cancel, delete or withdraw a change through the shipped ECO canceler, which picks the Arena call from the change's current lifecycle status and tells the user the manual cleanup that deleting a draft requires (ECO-02)
  3. Narrative and form documents attached to an ECO are compiled to docx and pdf by the vendored compiler, and a dependency check names a missing `pandoc` or Word; documents take their category and associations from the producing workflow's `document_definition` block or ask the user when there is none; and a PL or RE issued after a completed report exists becomes a new item with a sequence suffix, not a new edition (DOC-05, 06, 08)
  4. After a crash, `run.json` is rebuilt from `log.jsonl` and the run is marked recovered; `end_run` checks the ECO's state in Arena and has the user confirm corrections; a run waiting in routing is finalized at the next server start when the ECO reaches its outcome, or abandoned after 30 days without movement, and closed runs are pruned by age; each run records its environment and only production, non-dry runs on a permit-checked install count toward gates; a run resumes only on its own laptop, finishes on the revision it started on and logs any revisit (ENG-10, 11, 12, 15, 18), covered by `pytest` tests against the stub
  5. A shipped workflow's trust level comes from where its file is loaded, and a shipped file whose hash does not match the manifest is not loaded (ENG-03)
**Plans**: TBD

### Phase 7: Validator, SOP currency and SOP review
**Goal**: Workflows are checked on demand and stay tied to the current SOPs: a changed SOP is noticed, reviewed clause by clause against the user's copy, and a coverage report shows what each workflow covers.
**Mode:** mvp
**Depends on**: Phase 6
**Spike exposure** (provisional until Phase 3 ends): Spike 2 (clause numbers and headings from the SOP docx).
**Requirements**: ENG-02, ENG-04, ENG-05, ENG-06, USR-06, SOP-01, SOP-02, SOP-03, SOP-04, SOP-05, SOP-07
**Success Criteria** (what must be TRUE):
  1. A user can validate a workflow on demand: below `shipped` the validator rejects `force_approve_change`, `force_reject_change` and every `delete_*` tool (except a banned tool a refinement's shipped base already lists in the same step), and it warns without blocking on item numbers in guidance, overlapping triggers, a mismatched file category and an outdated `base` (ENG-02, 04, USR-06)
  2. When a pinned SOP has a newer effective revision than the workflow pins, the run is diverted to SOP review before it starts, and a coverage report lists each in-scope SOP clause against the steps covering it, the uncovered clauses, and the steps with no SOP basis (ENG-05, 06)
  3. The SOP index is built from Arena with item number, title, GUID, effective and working revisions and `checked_at`; it refreshes at start when stale, every 24 hours and on request, always states its age, and `find_sops` searches it; after each refresh `list_workflows` returns an `sop_notice` naming workflows whose pinned SOP has a newer effective revision (SOP-01, 02, 03)
  4. An SOP review diffs the full SOP (docx, pdf fallback), maps clauses by number and heading, proposes step changes when there is impact, changes only that user's copy, and is stored by (workflow, SOP, from revision, to revision); a recorded no-impact review counts as meeting SOP currency (SOP-04, 05)
  5. The developer can produce a report of which shipped workflows are behind a changed SOP, to release a reconciled version first (SOP-07); the validator rules, SOP index drift scan and recorded-review logic are covered by `pytest` tests
**Plans**: TBD

### Phase 8: Agent-behavior test harness
**Goal**: The developer can measure, on demand and before a release, how reliably Claude carries out the ECO workflows, using dry-run replay checked against the Arena MCP call log.
**Mode:** mvp
**Depends on**: Phase 7 (the harness replays validated, SOP-current workflows)
**Spike exposure** (provisional until Phase 3 ends): Spikes 1, 4. A pass says nothing about Claude Desktop until Spike 1 shows how scriptable Desktop is; reports should name the client used.
**Requirements**: TST-02, TST-03, TST-04, TST-05, TST-06
**Success Criteria** (what must be TRUE):
  1. The developer can start the harness on demand, and it replays fixed ECO creator and ECO canceler scenarios in dry-run mode against the stub Arena MCP (TST-02, 05)
  2. For each replay the harness asserts on the Arena MCP call log: the right tools in the right order, computed values exact (file name, revision, environment), and no refused attempts (TST-03)
  3. Free-text fields (title, description, evaluations) are checked by the rule decided for each field, and their content is not compared between runs (TST-04)
  4. Each scenario runs N times and the harness reports a pass rate per scenario; it is not part of CI (TST-05)
  5. The harness flags any run where Claude's `log_step` reports disagree with the Arena MCP call log (TST-06)
**Plans**: TBD

### Phase 9: Release, update and entry points
**Goal**: Another person at Dilon can install the tooling, receive the shipped ECO workflows and later updates with a change notice, and run an ECO from Claude Desktop by plain request, with the legacy skills retired. This phase delivers the core value to a non-developer.
**Mode:** mvp
**Depends on**: Phase 8 (the harness runs before a shipped workflow is released); Phase 7; Phase 2 (the gitleaks scan must be clean before the first workflow release)
**Spike exposure** (provisional until Phase 3 ends): Spikes 6, 5, 1, 3. The selected Design A, A' or B reshapes REL-01 to REL-07. Whether Quality treats this tooling as quality-system software may add validation deliverables here.
**Requirements**: REL-01, REL-02, REL-03, REL-04, REL-05, REL-06, REL-07, REL-08, ECO-03, USR-01, USR-02, USR-10, USR-11
**Success Criteria** (what must be TRUE):
  1. The developer can merge submissions, bump versions, write a plain-words changelog entry per changed workflow and cut a GitHub release carrying a manifest (versions, minimum server version, pinned Arena MCP version, SHA-256 of every shipped file), a definitions bundle and an installer zip; the ECO creator and canceler pass a dry run, receive Quality's email sign-off (recorded privately, not in the repo) and ship in the first release (REL-01, ECO-03)
  2. On a second laptop the installer registers both servers with Claude Desktop, writes `config.yaml` with `permit_check` and the Arena MCP launch command, sets `ARENA_PERMIT_FILE`, and installs and checks dependencies (`pandoc`, `pywin32`, Word) (REL-06)
  3. In Claude Desktop a user can run a workflow by plain request: Run finds the match, offers open runs first, requires change-notice acknowledgment and labels local workflows unreviewed; Browse lists workflows with their trust level; a read-only request is answered with the Arena MCP read tools and no run; a request for a product-specific procedure gets a plain answer that it is not an Arena workflow; each entry point built so far appears as an MCP prompt, subject to the Spike 1 finding; and the `dilon-arena-workflows` behavior skill carries a `skill_version`, the server returns `skill_outdated` when it is behind and carries a short `instructions` fallback, and `VERSION.txt` and `plugin.json` stay in sync (USR-01, 02, 10, 11, REL-07)
  4. At server start the update check runs in the background without blocking and caches daily, and `list_workflows` returns an `update_notice`; `apply_update` verifies the bundle against the manifest, validates every workflow, refuses a bundle whose `requires_server` is newer than the installed server, and writes to `shipped\`; when a new shipped version arrives the user's local version is archived and never deleted and unsent local versions are listed with a submission offered first; the first run of an unacknowledged shipped version returns a code-computed change notice and `start_run` refuses until it is acknowledged (REL-02, 03, 04, 05), covered by `pytest` tests for manifest verification, archiving and the change-notice diff
  5. The legacy per-purpose skills and document standards are removed once the ECO port works, while the plugin and marketplace remain (REL-08)
**Plans**: TBD

### Phase 10: Refinement, gates and submission
**Goal**: A user can refine a shipped workflow, accumulate evidence that it works, and send it to the developer as a submission the user reviews before it leaves the laptop.
**Mode:** mvp
**Depends on**: Phase 9 (shipped workflows to refine, the Refine entry point and the update path); Phase 7 (validator and SOP currency feed the gates)
**Spike exposure** (provisional until Phase 3 ends): Spike 3 (Outlook COM draft from a Desktop-launched process), Spike 1.
**Requirements**: USR-04, USR-05, USR-09, ENG-16, SUB-01, SUB-02, SUB-03, SUB-04, SUB-05, SOP-06
**Success Criteria** (what must be TRUE):
  1. A user can refine their single working version of a shipped workflow: the refinement bumps the version, adds a changelog entry, resets the gates, and requires a passing dry run before its first real run unless only triggers changed; the user can revert to the shipped version and restore an archived version, with restore counted as a refinement (USR-04, 05)
  2. When a run's match was corrected, the user can edit or approve the phrase and it is added to the local workflow's triggers; the user can run the shipped version instead of their local one, and the fallback is logged as a failure against the local version (USR-09, ENG-16)
  3. At `end_run` the server computes the gates (at least 5 runs, at least 80% success, at most 0.5 corrections per run over the last 5, no new revision for 14 days, SOP refs current) from local `run.json` files; when every gate is met `end_run` tells Claude to offer Send to developer, and the user can also send below threshold with the email labeled "below threshold" (SUB-01, 02)
  4. `build_submission` writes a zip with the workflow, the diff against the shipped base, each counted run's `run.json`, `log.jsonl` and `arena-writes` files, metrics, coverage report, changelog and an AI-labeled plain-words summary, and never includes `documents\`; after an SOP review the user is offered an immediate submission flagged `sop-review` (SUB-03, 04, SOP-06), with gate computation and the zip contents covered by `pytest` tests
  5. The email draft is created through Outlook COM and displayed, never sent, and falls back to a `mailto:` link that gives the path of the saved zip (SUB-05)
**Plans**: TBD

### Phase 11: Define, import, export and utility commands
**Goal**: A user can create a workflow from scratch, move workflows between laptops as files, and look up and download Arena documents without starting a run.
**Mode:** mvp
**Depends on**: Phase 9 (entry points and skill), Phase 7 (validator and coverage report). Phase 12 does not depend on this phase, so if the schedule slips this phase can run after Phase 12, and the utility commands (UTL-01, UTL-02) are the first thing to cut.
**Spike exposure** (provisional until Phase 3 ends): Spike 1 (prompt picker availability).
**Requirements**: USR-03, USR-07, USR-08, ENG-17, UTL-01, UTL-02
**Success Criteria** (what must be TRUE):
  1. A user can define a new local workflow through the interview, ending in a plain-words review, a coverage check and a required dry run before its first real run, and the interview puts the union of the document handler's declared write tools into each document step's `write_tools` and shows it in plain words (USR-03)
  2. A user can export one standalone validated workflow file, and import a received file: it is validated, previewed with every write tool, accepted only on the user's yes, saved as local, and requires a passing dry run on this laptop (USR-07, 08)
  3. A local or imported workflow can write to production Arena only after it has passed the interview: Define's plain-words review plus a passing dry run, or for an imported file the import preview, coverage report and a passing dry run (ENG-17)
  4. A user can download a file or an item's documents to the Windows Downloads known folder: names are sanitized and never overwrite, files over `max_download_mb` are refused with the size shown, the revision fetched is stated, and each download is logged locally (UTL-01), with naming and the size cap covered by `pytest` tests
  5. A user can find items by free text and filters and get at most 25 compact rows (item number, name, category, revision, lifecycle phase), with category and phase names resolved to GUIDs by code (UTL-02), with row shaping covered by `pytest` tests
**Plans**: TBD

### Phase 12: Developer-side verification and loop closure
**Goal**: The developer can take a user's submission through advisory verification, release it, and see another laptop receive it, so the loop closes once.
**Mode:** mvp
**Depends on**: Phase 10 (submissions to verify); Phase 9 (release and update path); Phase 3 (SPK-08 decides the notification mechanism)
**Spike exposure** (provisional until Phase 3 ends): Spike 8 (developer inbox and notification), Spike 3. The verification trigger is decided after the spikes.
**Requirements**: VER-01, VER-02, VER-03, VER-04, VER-05, LOOP-01
**Success Criteria** (what must be TRUE):
  1. The developer can run code checks on a received submission: the logs match the workflow hash and steps, every write in the call log is within the declared tools, refused attempts are explained, and the gates recompute to the same values (VER-01), covered by `pytest` tests
  2. When the checks pass, the Claude API drafts a changelist for a modified workflow, or a proposal with evidence and a plain-words summary for a new one, and the drafted material is posted as an issue in a private repository; nothing from submitted logs is posted in this repository, its issues or its release notes (VER-02, 03)
  3. The developer is notified when a verified submission is waiting, by the mechanism chosen after Spike 8 (VER-04)
  4. Verification only informs: it never accepts or rejects a submission, and the developer and Quality decide (VER-05)
  5. The loop closes once: a user's refined ECO workflow is emailed to the developer, verified, released, and received by another laptop through Update with a change notice (LOOP-01)
  6. Before v1 is declared done, every statement in `docs/design/` has been checked against the code that implements it, and each gap is fixed in the design or in the code (milestone-end design-to-code check; not tied to a requirement)
**Plans**: TBD

## Progress

**Execution Order:**
Phases execute in numeric order: 1 → 2 → 3 → 4 → 5 → 6 → 7 → 8 → 9 → 10 → 11 → 12. Phase 11 is off the loop's critical path (Phase 12 does not depend on it).

| Phase | Plans Complete | Status | Completed |
|-------|----------------|--------|-----------|
| 1. Design documentation | 8/8 | Complete    | 2026-12-07 |
| 2. Development environment | 0/0 | Not started | - |
| 3. Spikes and design revision | 0/0 | Not started | - |
| 4. Arena MCP repository split | 0/0 | Not started | - |
| 5. Thin slice - dry-run ECO end to end | 0/0 | Not started | - |
| 6. ECO creator and canceler as shipped workflows | 0/0 | Not started | - |
| 7. Validator, SOP currency and SOP review | 0/0 | Not started | - |
| 8. Agent-behavior test harness | 0/0 | Not started | - |
| 9. Release, update and entry points | 0/0 | Not started | - |
| 10. Refinement, gates and submission | 0/0 | Not started | - |
| 11. Define, import, export and utility commands | 0/0 | Not started | - |
| 12. Developer-side verification and loop closure | 0/0 | Not started | - |
