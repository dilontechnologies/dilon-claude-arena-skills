# Requirements: Dilon Arena Workflow Learning Loop

**Defined:** 2026-12-03
**Core Value:** A non-developer at Dilon can run an Arena change process from Claude Desktop with writes controlled and traceable to the SOP, without the developer present.

Everything after the spike category is **provisional**: spikes 1, 4, 6 and 7 can overturn parts of the design, and DSGN-04 revises this list from their findings. The detailed design source is `2026-11-25-arena-workflow-learning-loop-design.md`; section references (§) below point into it.

## v1 Requirements

### Design Documentation

- [ ] **DSGN-01**: Developer can read a high-level design section in `docs/design/` that describes the components (Arena MCP, `arena-workflows` MCP, behavior skill and plugin, installer, release path), their boundaries and the data flow between them, linking into the detailed sections instead of restating them
- [ ] **DSGN-02**: Every decision in the high-level design that depends on a spike names the spike that resolves it
- [x] **DSGN-03**: The detailed design spec is translated into numbered section files under `docs/design/`, one file per topic, following the MAP_Manager layout (`00_meta.md` with Dilon front matter, `NN_NN_<topic>.md` sections, a `diagrams/` folder) — done 2026-12-03 (29 files, section numbering matches the original spec)
- [ ] **DSGN-04**: After the spikes finish, the design documents and this requirements list are revised, and each changed decision cites the spike evidence
- [x] **DSGN-05**: A compile script in `docs/design/` combines the section files in name order into `out/combined.md`, exports any drawio diagrams to PNG, and runs the Dilon document compiler to produce the docx, locating the compiler without a hardcoded per-user path — done 2026-12-03 (`compile.ps1`, builds cleanly)
- [x] **DSGN-06**: The original spec is committed to the repo before translation so it stays in git history, and is deleted from the tree only after a section-by-section check shows every part of it is carried into the design documents — done 2026-12-03 (history: `bb076f9`; word-run coverage check passed, with only added or retitled headings differing)

### Environment

- [ ] **ENV-01**: Developer can build the Python venv and run the full test suite from a clean checkout using documented commands
- [ ] **ENV-02**: CI runs the test suite on every pull request
- [ ] **ENV-03**: A stub Arena MCP exists that tests can launch as a child process and that serves canned reads and dry-run write previews
- [ ] **ENV-04**: A secrets scanner (gitleaks) runs over the repository and its history, and findings are resolved or documented before the first workflow release

### Spikes

- [ ] **SPK-01**: A written finding records whether Claude Desktop honors server `instructions`, whether MCP prompts appear in the prompt picker, and whether Desktop runs one server process per install or per chat
- [ ] **SPK-02**: A written finding records whether clause numbers and headings can be recovered from the docx of SOP-00004 Rev 26 and Rev 27 through `get_file_content`
- [ ] **SPK-03**: A written finding records whether an Outlook draft with an attachment can be created and displayed from a server process launched by Claude Desktop, and which Outlook (classic or new) is installed
- [ ] **SPK-04**: A written finding records whether a wrapped write tool refuses without a claim and allows `dry_run=True` under a dry-run claim, and whether a dry ECO release walks through the handler with placeholders
- [ ] **SPK-05**: A written finding records whether a plugin from an org marketplace installs as Required, whether its skill triggers in the Chat tab and calls a local MCP tool, and how long a changed version takes to reach members
- [ ] **SPK-06**: Checks 1–10 of §9.1 are recorded with pass or fail and observations, and the result selects Design A, A′ or B
- [ ] **SPK-07**: A written finding records whether the Arena MCP runs as a supervised stdio child of a Desktop-launched server on Windows, sees the permit and writes the call log, restarts after a kill, and does not interfere with a second instance
- [ ] **SPK-08**: A written finding records whether the developer's inbox can be read by Outlook COM or Microsoft Graph, and what can notify the developer other than that inbox
- [ ] **SPK-09**: Each spike produces only a written finding in the repo; no spike code is kept as product code

### Arena MCP

- [ ] **AMCP-01**: Arena MCP code and tests live in a separate repository with history preserved, after the seed-copy decision (this copy or the original `~/arena-mcp`) is made
- [ ] **AMCP-02**: Arena MCP is a Python package with versioned releases that the installer pins and installs into the venv
- [ ] **AMCP-03**: Arena MCP reads its `.env`, environments, active-environment state and snapshots under `ARENA_HOME`
- [ ] **AMCP-04**: With `ARENA_PERMIT_FILE` set, a write tool is refused when the permit is missing, unreadable or expired, lists a different environment, or does not list the tool
- [ ] **AMCP-05**: While a permit is live, environment-changing tools and `restore_from_snapshot` are refused
- [ ] **AMCP-06**: Under `dry_run_only`, a write tool runs only when called with `dry_run=True`
- [ ] **AMCP-07**: Arena MCP appends one JSON line per write-tool attempt, allowed or refused, copying the permit's `context` into the line
- [ ] **AMCP-08**: The permit-file JSON Schema is versioned and owned by the Arena MCP repository; this repo keeps a pinned copy and validates what it writes against it
- [ ] **AMCP-09**: `contract/arena-tools-used.json` lists the Arena MCP tools and result fields `arena-workflows` relies on, and a test fails if the pinned release lacks any

### Workflow Engine

- [ ] **ENG-01**: A versioned schema defines the workflow file, and the validator rejects files that break the §7.2 rules (unique step IDs, `sop_refs`, outcome, document references, at least one write step)
- [ ] **ENG-02**: Below `shipped`, the validator rejects `force_approve_change`, `force_reject_change` and every `delete_*` tool, except that a refinement may keep a banned tool its shipped base already lists in the same step
- [ ] **ENG-03**: A workflow's trust level comes from where its file is loaded, and a shipped file whose hash does not match the release manifest is not loaded
- [ ] **ENG-04**: The validator warns, without blocking, on item numbers in guidance, overlapping triggers, a mismatched file category and an outdated `base`
- [ ] **ENG-05**: The SOP currency check reads each pinned SOP's effective revision live and diverts to SOP review when a newer one exists
- [ ] **ENG-06**: A coverage report lists each in-scope SOP clause against the steps covering it, uncovered clauses, and steps with no SOP basis
- [ ] **ENG-07**: `start_run` validates the workflow, creates the run folder with the workflow snapshot, `run.json` and `log.jsonl`, and writes the claim and permit files
- [ ] **ENG-08**: There is one claim per laptop; `claim_run` resumes a run, `pause_run` releases the claim, a stale claim can be taken over, and taking over a live claim needs the user's explicit yes
- [ ] **ENG-09**: `log_step` records step, input and correction events, updates `run.json` and the claim heartbeat, and renews the permit
- [ ] **ENG-10**: `run.json` is rebuilt from `log.jsonl` when it is missing or unreadable, and the run is marked recovered
- [ ] **ENG-11**: `end_run` checks the outcome object's state in Arena, has the user confirm the listed corrections, classifies the result and releases the claim
- [ ] **ENG-12**: At server startup, waiting runs are finalized when their outcome is reached or abandoned after 30 days with no movement, and closed runs are pruned by age unless counted toward an unsent submission
- [ ] **ENG-13**: A dry run passes when every step is reached without errors and the user confirms the list of writes it would have made, using the decided design for writes that depend on records an earlier preview would have created
- [ ] **ENG-14**: `arena-workflows` starts the Arena MCP as a supervised child, restarts it at `start_run` and on failure, and refuses runs with a clear message when the child's version or tool list does not match the contract
- [ ] **ENG-15**: Each run records its environment, and only production, non-dry runs on an install with `permit_check: on` count toward gates
- [ ] **ENG-16**: A user can run the shipped version instead of their local one, and the fallback is logged as a failure against the local version
- [ ] **ENG-17**: A local or imported workflow may write to production Arena only after it has passed the interview (Define's plain-words review plus a passing dry run, or for an imported file the import preview, coverage report and a passing dry run)
- [ ] **ENG-18**: A run resumes only on the laptop it started on, finishes on the revision it started on, logs any revisit of an earlier step, and tells the user on resume when a newer shipped version has arrived

### Document Handler

- [ ] **DOC-01**: The handler computes file name, file title and revision per the standard document interaction in code, including the prototype-release letter
- [ ] **DOC-02**: The handler resolves Arena GUIDs and decides whether to create a new file record or Update Edition
- [ ] **DOC-03**: The handler makes the write sequence (create file record, upload content, attach to item, add to change, submit) through the Arena MCP, records each call, and resumes an interrupted sequence at the first call not done
- [ ] **DOC-04**: The handler verifies finished documents by reading Arena
- [ ] **DOC-05**: Once a completed report exists against a Test Plan, the handler issues the next PL or RE as a new item with a sequence suffix, not a new edition
- [ ] **DOC-06**: A vendored document compiler (`dilon-tools@2.0.3`) compiles narrative and form documents to docx and pdf, and a dependency check reports missing `pandoc` or Word
- [ ] **DOC-07**: The handler declares the write tools it needs per document action, and Define puts their union into each document step's `write_tools`
- [ ] **DOC-08**: The handler reads a producing workflow's `document_definition` block from the markdown front matter at release time, and asks the user for what is missing when there is no block

### Shipped Workflows

- [ ] **ECO-01**: The ECO creator is a shipped workflow covering creation, title and description conventions, change-level screening, assessment fields, affected items with lifecycle transitions, file attachment and routing to the Change Administrator
- [ ] **ECO-02**: The ECO canceler is a shipped workflow that picks the Arena call matching the change's current lifecycle status and documents the manual cleanup deleting a draft requires
- [ ] **ECO-03**: Both workflows pass a dry run, receive Quality's email sign-off (recorded privately, not in the repo), and ship in a release

### User Entry Points

- [ ] **USR-01**: User can run a workflow by plain request; Run finds the match, offers open runs first, requires change-notice acknowledgment, and labels every run of a local workflow unreviewed
- [ ] **USR-02**: User can browse the available workflows with their trust level
- [ ] **USR-03**: User can define a new local workflow through the interview, ending in a plain-words review, a coverage check and a required dry run before its first real run
- [ ] **USR-04**: User can refine their single working version; a refinement bumps the version, adds a changelog entry, resets gates, and requires a passing dry run unless only triggers changed
- [ ] **USR-05**: User can revert a refined workflow to the shipped version and restore an archived version, with restore counted as a refinement
- [ ] **USR-06**: User can validate a workflow on demand
- [ ] **USR-07**: User can export one standalone validated workflow file
- [ ] **USR-08**: User can import a workflow file; it is validated, previewed with every write tool, accepted only on the user's yes, saved as local, and requires a passing dry run on this laptop
- [ ] **USR-09**: When a run's match was corrected, the user can edit or approve the phrase, and it is added to the local workflow's triggers
- [ ] **USR-10**: Each entry point is available as an MCP prompt in Claude Desktop's prompt picker, subject to the finding of SPK-01
- [ ] **USR-11**: A read-only request is answered with the Arena MCP read tools and no run or claim, and a request to perform a product-specific procedure gets a plain answer that it is not an Arena workflow, with an offer to record its results in Arena

### Utility Commands

- [ ] **UTL-01**: User can download a file or an item's documents to the Windows Downloads known folder; names are sanitized and never overwrite, files over `max_download_mb` are refused with the size shown, the revision fetched is stated, and each download is logged locally
- [ ] **UTL-02**: User can find items by free text and filters and get at most 25 compact rows (item number, name, category, revision, lifecycle phase), with category and phase names resolved to GUIDs by code

### SOP Index and Review

- [ ] **SOP-01**: The `arena-workflows` MCP builds and caches an SOP index (item number, title, GUID, effective and working revisions with status, `checked_at`) from Arena, refreshed at start when stale, every 24 hours and on request, and always states its age
- [ ] **SOP-02**: User can search SOPs with `find_sops` and refresh the index on request
- [ ] **SOP-03**: After each refresh, `list_workflows` returns an `sop_notice` naming workflows whose pinned SOP has a newer effective revision
- [ ] **SOP-04**: On a newer effective SOP revision, the review diffs the full SOP (docx, pdf fallback), maps clauses by number and heading, proposes step changes when there is impact, and affects only that user's copy
- [ ] **SOP-05**: Every SOP review is stored by (workflow, SOP, from revision, to revision), and a recorded no-impact review counts as meeting SOP currency
- [ ] **SOP-06**: After an SOP review the user is offered an immediate submission flagged `sop-review`
- [ ] **SOP-07**: Developer can produce a report of which shipped workflows are behind a changed SOP, to release a reconciled version first

### Submission

- [ ] **SUB-01**: The server computes the gates (at least 5 runs, at least 80% success, at most 0.5 corrections per run over the last 5, no new revision for 14 days, SOP refs current) from local `run.json` files at `end_run`
- [ ] **SUB-02**: When every gate is met, `end_run` tells Claude to offer Send to developer, and the user can also send below threshold with the email labeled "below threshold"
- [ ] **SUB-03**: `build_submission` writes a zip with the workflow, diff against the shipped base, each counted run's `run.json`, `log.jsonl` and `arena-writes` files, metrics, coverage report and changelog, and never includes `documents\`
- [ ] **SUB-04**: The submission includes a plain-words summary labeled as AI-written
- [ ] **SUB-05**: The email draft is created through Outlook COM and displayed, never sent, with a `mailto:` fallback that gives the path of the saved zip

### Developer-Side Verification

- [ ] **VER-01**: Developer can run code checks on a received submission: the logs match the workflow hash and steps, every write in the call log is within the declared tools, refused attempts are explained, and gates recompute to the same values
- [ ] **VER-02**: When the checks pass, the Claude API drafts a changelist for a modified workflow, or a proposal with evidence and a plain-words summary for a new one
- [ ] **VER-03**: The drafted material is posted as an issue in a private repository, and nothing from submitted logs is posted in this repository, its issues or its release notes
- [ ] **VER-04**: Developer is notified when a verified submission is waiting, by the mechanism chosen after SPK-08
- [ ] **VER-05**: Verification never accepts or rejects a submission; the developer and Quality decide

### Release and Update

- [ ] **REL-01**: Developer can merge submissions, bump versions, write a plain-words changelog entry per changed workflow, and cut a GitHub release carrying a manifest (versions, minimum server version, pinned Arena MCP version, SHA-256 of every shipped file), a definitions bundle and an installer zip
- [ ] **REL-02**: At server start `arena-workflows` checks for a newer release in the background without blocking, caches the result at most daily, and `list_workflows` returns an `update_notice`
- [ ] **REL-03**: `apply_update` verifies the bundle against the manifest, validates every workflow, refuses a bundle whose `requires_server` is newer than the installed server, and writes to `shipped\`
- [ ] **REL-04**: When a new shipped version arrives, the user's local version of that workflow is archived and never deleted, and unsent local versions are listed with a submission offered first
- [ ] **REL-05**: On the first run of an unacknowledged shipped version, the server returns a change notice computed by code (steps, guidance, SOP pins, write tools, documents, outcome, changelog), and `start_run` refuses until the change is acknowledged
- [ ] **REL-06**: The installer registers both servers with Claude Desktop, writes `config.yaml` with `permit_check` and the Arena MCP launch command, sets `ARENA_PERMIT_FILE`, and installs and checks dependencies (`pandoc`, `pywin32`, Word)
- [ ] **REL-07**: The `dilon-arena-workflows` behavior skill ships in the existing plugin with a `skill_version`, the server returns `skill_outdated` when it is behind, the server carries a short `instructions` fallback, and `VERSION.txt` and `plugin.json` stay in sync
- [ ] **REL-08**: The legacy per-purpose skills and document standards are retired after the ECO port works, while the plugin and marketplace remain

### Migration

- [ ] **MIG-01**: Until the legacy skill scripts are retired, `_arena_import.py` imports the installed Arena MCP package instead of a path inside this repo, so the current ECO process keeps working through the repository split

### Testing

- [ ] **TST-01**: Real logic is covered by `pytest` + `respx` against the stub Arena MCP: validator rules, gate computation, run lifecycle and claim takeover, `run.json` rebuild, change-notice diff, handler sequences and resume, `find_items` shaping, download naming and size cap, SOP index drift scan, and a submission zip that never contains `documents\`
- [ ] **TST-02**: A harness replays fixed ECO creator and canceler scenarios in dry-run mode against the stub Arena MCP
- [ ] **TST-03**: The harness asserts on the Arena MCP call log: the right tools, in order, with computed values exact (file name, revision, environment), and no refused attempts
- [ ] **TST-04**: The harness checks free-text fields (title, description, evaluations) by the rule decided for each field, and does not compare their content between runs
- [ ] **TST-05**: The harness runs each scenario N times and reports a pass rate; it runs on demand before releasing a shipped workflow and is not part of CI
- [ ] **TST-06**: The harness checks that Claude's `log_step` reports agree with the Arena MCP call log

### Loop Closure

- [ ] **LOOP-01**: The loop closes once: a user's refined ECO workflow is emailed to the developer, verified, released, and received by another laptop through Update with a change notice

## v2 Requirements

None. Every feature in the spec is v1 (developer decision, 2026-12-03). Items the spec itself excludes are under Out of Scope.

## Out of Scope

Explicitly excluded. Documented to prevent scope creep.

| Feature | Reason |
|---------|--------|
| Additional workflows contributed by users (nonconformance reports, supplier corrective actions) | Come from users after v1; the spec ships only the ECO creator and canceler |
| Compact search wrappers for files, changes, quality processes and suppliers | Spec §7.5.2 leaves them out for now |
| Streaming download tool for files above the in-memory size cap | Spec §7.5.1: not adopted |
| Run handoff from one user to another | Spec non-goal (§3) and deferred (§11) |
| Peer sharing beyond exported files | Spec non-goal (§3) and deferred (§11) |
| Automatic rebasing of a restored archived version | Spec §7.12: out of scope |
| Workflows beyond the ECO creator and canceler in v1 | Demand is unvalidated; one workflow proves the loop |
| A dedicated user-discovery phase | Developer decision; demand risk recorded in PROJECT.md |
| Releasing workflows as controlled documents in Arena | The controlled pieces are the SOPs, which workflows only read |
| Guiding product-specific procedures | Workflows cover only the Arena side (§6.1) |
| Central usage analytics, dashboards, per-user monitoring | Not needed at ≤10 users |
| Claude Code as an end-user client | End users are Claude Desktop only |
| Claude API calls on user laptops | Needs a key per laptop and sends run logs to Anthropic before the user reviews them |
| Submission evidence, logs or Quality sign-off in this public repo | Arena content must not become public |
| Gating a release on AI verification | It informs the developer and Quality; it does not decide |
| Controlled or watermarked downloads | Plain copies only (developer decision) |
| Automatic replacement of server code from GitHub | One compromised account would run code on every laptop |

## Traceability

Which phases cover which requirements. Updated during roadmap creation.

| Requirement | Phase | Status |
|-------------|-------|--------|
| DSGN-01 | Phase 1 | Pending |
| DSGN-02 | Phase 1 | Pending |
| DSGN-03 | Phase 1 | Complete |
| DSGN-05 | Phase 1 | Complete |
| DSGN-06 | Phase 1 | Complete |
| ENV-01 | Phase 2 | Pending |
| ENV-02 | Phase 2 | Pending |
| ENV-03 | Phase 2 | Pending |
| ENV-04 | Phase 2 | Pending |
| DSGN-04 | Phase 3 | Pending |
| SPK-01 | Phase 3 | Pending |
| SPK-02 | Phase 3 | Pending |
| SPK-03 | Phase 3 | Pending |
| SPK-04 | Phase 3 | Pending |
| SPK-05 | Phase 3 | Pending |
| SPK-06 | Phase 3 | Pending |
| SPK-07 | Phase 3 | Pending |
| SPK-08 | Phase 3 | Pending |
| SPK-09 | Phase 3 | Pending |
| AMCP-01 | Phase 4 | Pending |
| AMCP-02 | Phase 4 | Pending |
| AMCP-03 | Phase 4 | Pending |
| AMCP-04 | Phase 4 | Pending |
| AMCP-05 | Phase 4 | Pending |
| AMCP-06 | Phase 4 | Pending |
| AMCP-07 | Phase 4 | Pending |
| AMCP-08 | Phase 4 | Pending |
| AMCP-09 | Phase 4 | Pending |
| MIG-01 | Phase 4 | Pending |
| ENG-01 | Phase 5 | Pending |
| ENG-07 | Phase 5 | Pending |
| ENG-08 | Phase 5 | Pending |
| ENG-09 | Phase 5 | Pending |
| ENG-13 | Phase 5 | Pending |
| ENG-14 | Phase 5 | Pending |
| DOC-01 | Phase 5 | Pending |
| DOC-02 | Phase 5 | Pending |
| DOC-03 | Phase 5 | Pending |
| DOC-04 | Phase 5 | Pending |
| DOC-07 | Phase 5 | Pending |
| TST-01 | Phase 5 | Pending |
| ENG-03 | Phase 6 | Pending |
| ENG-10 | Phase 6 | Pending |
| ENG-11 | Phase 6 | Pending |
| ENG-12 | Phase 6 | Pending |
| ENG-15 | Phase 6 | Pending |
| ENG-18 | Phase 6 | Pending |
| DOC-05 | Phase 6 | Pending |
| DOC-06 | Phase 6 | Pending |
| DOC-08 | Phase 6 | Pending |
| ECO-01 | Phase 6 | Pending |
| ECO-02 | Phase 6 | Pending |
| ENG-02 | Phase 7 | Pending |
| ENG-04 | Phase 7 | Pending |
| ENG-05 | Phase 7 | Pending |
| ENG-06 | Phase 7 | Pending |
| USR-06 | Phase 7 | Pending |
| SOP-01 | Phase 7 | Pending |
| SOP-02 | Phase 7 | Pending |
| SOP-03 | Phase 7 | Pending |
| SOP-04 | Phase 7 | Pending |
| SOP-05 | Phase 7 | Pending |
| SOP-07 | Phase 7 | Pending |
| TST-02 | Phase 8 | Pending |
| TST-03 | Phase 8 | Pending |
| TST-04 | Phase 8 | Pending |
| TST-05 | Phase 8 | Pending |
| TST-06 | Phase 8 | Pending |
| ECO-03 | Phase 9 | Pending |
| USR-01 | Phase 9 | Pending |
| USR-02 | Phase 9 | Pending |
| USR-10 | Phase 9 | Pending |
| USR-11 | Phase 9 | Pending |
| REL-01 | Phase 9 | Pending |
| REL-02 | Phase 9 | Pending |
| REL-03 | Phase 9 | Pending |
| REL-04 | Phase 9 | Pending |
| REL-05 | Phase 9 | Pending |
| REL-06 | Phase 9 | Pending |
| REL-07 | Phase 9 | Pending |
| REL-08 | Phase 9 | Pending |
| ENG-16 | Phase 10 | Pending |
| USR-04 | Phase 10 | Pending |
| USR-05 | Phase 10 | Pending |
| USR-09 | Phase 10 | Pending |
| SOP-06 | Phase 10 | Pending |
| SUB-01 | Phase 10 | Pending |
| SUB-02 | Phase 10 | Pending |
| SUB-03 | Phase 10 | Pending |
| SUB-04 | Phase 10 | Pending |
| SUB-05 | Phase 10 | Pending |
| ENG-17 | Phase 11 | Pending |
| USR-03 | Phase 11 | Pending |
| USR-07 | Phase 11 | Pending |
| USR-08 | Phase 11 | Pending |
| UTL-01 | Phase 11 | Pending |
| UTL-02 | Phase 11 | Pending |
| VER-01 | Phase 12 | Pending |
| VER-02 | Phase 12 | Pending |
| VER-03 | Phase 12 | Pending |
| VER-04 | Phase 12 | Pending |
| VER-05 | Phase 12 | Pending |
| LOOP-01 | Phase 12 | Pending |

**Coverage:**
- v1 requirements: 103 total
- Mapped to phases: 103
- Unmapped: 0 ✓

---
*Requirements defined: 2026-12-03*
*Last updated: 2026-12-03 after roadmap creation*
