# Phase 1: Design sessions log

This file records the Phase 1 design sessions. It is not part of the design, and it holds no tag list: a lookup of spike-dependent decisions is a search for the `[Spike N]` tag in `docs/design/`.

## Coverage map: components (D-04)

Where each of the five components is already described, what the design still lacks, and where an addition would go. Pointers are `file:line` into `docs/design/` as of the start of plan 01-05.

| Component | Already in the design (file:line) | Gap | Proposed section | Status |
|---|---|---|---|---|
| Arena MCP | 07_01:5-11 (own repo, no shared code), 07_01:30-103 (permit file contract, write permit, call log, `ARENA_HOME`), 07_14:7 (packaging and pinned version) | Small. Nothing says how the Arena MCP is versioned and released in its own repo, or how a pinned version is chosen | 07_01_how_pieces_fit.md | added |
| arena-workflows MCP | 07_01:5-28 (role, what it holds), 07_14:8 and 07_14:11 (the tool list), 07_05:47-54 (document tools), 07_04 (state layout) | Small. The tools and state are listed; the server's own lifecycle (start-up work, background check, what runs when) is spread across sections | 07_01_how_pieces_fit.md | added |
| Behavior skill and plugin | 07_05:24-39 (what the skill holds and does not), 07_12:39-50 (platform sync, `skill_version` guard), 07_14:9 and 07_14:44 (shipped as part of `dilon-arena-skills`; versioned) | Medium. No statement of how the skill is organised (one skill or several), what happens to the existing per-document skills, or how skill text is kept in step with the server | 07_05_entry_points.md | added |
| Installer | 07_14:3-20 (table of what it installs), 07_01:89-93 (sets `ARENA_PERMIT_FILE`), 07_12:33-35 (re-run to update server code), 07_04:6 (install root), 02_00:10 (installs and registers locally), 09_01:44-55 (Design A and B effect) | **Large.** The installer's pieces appear in tables and passing sentences in seven files. No place says what it does in order, what it needs, what it asks the user, what happens on re-run, or what a failed install leaves behind | 07_14_what_ships.md | added |
| Release path | 07_05:21-22 (one sentence: merge submissions, bump versions, cut the GitHub release), 07_12:3-10 (release contents), 07_14:41-43 (versions and where they live) | **Large.** What a release contains is described; how the developer produces one is not: which checks gate it, how `manifest.json` and hashes are made, how the plugin version and `VERSION.txt` stay equal, how Quality's review fits | 07_12_updates.md | added |

## Coverage map: data flows (D-05)

Where each of the three flows is already described and what is missing to follow it hop by hop. Hop numbers are the diagram's (1.x run, 2.x submission, 3.x release). Pointers are `file:line` into `docs/design/` as of the start of plan 01-06.

| Flow | Already in the design (file:line) | Gap | Proposed section | Status |
|---|---|---|---|---|
| Run | 07_06:1-21 (the seven steps), 07_06:23-38 (claims; no claim, no writes), 07_06:40-73 (environment, dry run, corrections), 07_06:75-107 (states, outcome check, unattended finish), 07_01:30-93 (permit contract, write permit, call log), 07_03:26-66 (document handler writes through a child Arena MCP) | **Large.** The steps are listed but not walked hop by hop. Not said: what the skill does at conversation start and when it is missing (1.1); whether the permit's `allowed_tools` covers the whole run or only the current step, and when it changes (1.3); what Claude and the user see when a write is refused or Arena returns an error, and how a failed step resumes (1.4, 1.5); what `end_run` does to the permit; two Arena MCP processes exist (07_03:52) but the figure draws one path. The dry-run question at 07_06:56-66 is still marked OPEN | 07_06_run.md | added |
| Submission | 07_11:18-38 (when offered, zip contents, Outlook draft, `mailto:` fallback), 07_04:34 (`outbox\`), 07_04:44-45 (unsent runs are kept), 10_00:40 (logs contain Arena content) | **Medium.** Not said: when a submission counts as *sent*, so that pruning and gates can treat its runs; the zip's size against attachment limits; what happens if the user never sends it; how the developer opens and reviews a received zip (07_11:40 starts at the merge). Spike 8 (how the developer is notified) is open | 07_11_gates_and_submission.md | added |
| Release | 07_11:40-46 (the developer's steps), 07_12:3 and 07_12:12 (release contents; producing a release), 07_12:56 (update check), 07_12:67 (the three update paths), 07_12:97 (apply-time rules), 07_12:125 (change notice) | **Small** after plan 01-05. Not said: whether `apply_update` is all-or-nothing when interrupted or the network drops; how GitHub's unauthenticated rate limit is handled; how the developer merges a submission into `shipped\` and checks it before cutting the release | 07_12_updates.md | added |

## Sessions

### 2026-12-04 Installer
Named by: developer (accepted the coverage map's largest gap)
Placed in: docs/design/07_14_what_ships.md
Commit: b06e44a
Verdict: approved

### 2026-12-04 Release path
Named by: developer (accepted the coverage map's next-largest gap)
Placed in: docs/design/07_12_updates.md
Commit: b9c3cda
Verdict: approved

### 2026-12-04 Behavior skill and plugin
Named by: developer (accepted the coverage map's remaining gap)
Placed in: docs/design/07_05_entry_points.md, docs/design/07_15_migration.md
Commit: 8c1f4a8
Verdict: approved

### 2026-12-04 Arena MCP
Named by: developer (accepted the coverage map's remaining gap)
Placed in: docs/design/07_01_how_pieces_fit.md, docs/design/07_15_migration.md
Commit: e7fc554
Verdict: approved

### 2026-12-04 arena-workflows MCP
Named by: developer (accepted the coverage map's remaining gap)
Placed in: docs/design/07_01_how_pieces_fit.md, docs/design/07_15_migration.md
Commit: e7fc554
Verdict: approved

### 2026-12-04 Run flow
Named by: developer (accepted the data-flow coverage map's first flow)
Placed in: docs/design/07_06_run.md, docs/design/07_02_workflow_file_format.md, docs/design/07_01_how_pieces_fit.md, docs/design/07_04_storage_and_run_record.md
Commit: b481d4b
Verdict: approved

### 2026-12-04 Submission flow
Named by: developer (accepted the data-flow coverage map's remaining flow)
Placed in: docs/design/07_11_gates_and_submission.md, docs/design/07_05_entry_points.md, docs/design/07_14_what_ships.md, docs/design/07_04_storage_and_run_record.md, docs/design/07_16_testing.md, docs/design/09_02_decisions_and_open_facts.md, docs/design/10_00_risks.md
Commit: 331805f
Verdict: approved

### 2026-12-04 Release flow
Named by: developer (accepted the data-flow coverage map's remaining flow)
Placed in: docs/design/07_12_updates.md, docs/design/07_11_gates_and_submission.md
Commit: 331805f
Verdict: approved

### 2026-12-04 Diagram placement
Named by: developer (answered the two placement questions)
Placed in: docs/design/07_01_how_pieces_fit.md (no change to the file)
Commit: none, no file changed
Verdict: the figure stays in 07_01 under How the Pieces Fit; the fenced text sketch stays beside it

### 2026-12-04 Diagram aligned with flows
Named by: plan 01-06 task 3 (no developer-named subject)
Placed in: docs/design/diagrams/learning_loop_overview.drawio
Commit: 0321a57
Verdict: pending final review in 01-08

### 2026-12-04 Consistency fixes from the completeness check
Named by: developer (chose these fixes as the first open session)
Placed in: docs/design/07_01_how_pieces_fit.md, docs/design/07_04_storage_and_run_record.md
Commit: 888c182
Verdict: approved

### 2026-12-07 Test harness and health check
Named by: developer
Placed in: docs/design/07_16_testing.md, docs/design/07_05_entry_points.md, docs/design/07_14_what_ships.md
Commit: df06949
Verdict: approved

### 2026-12-07 Verification, release and new workflows
Named by: developer
Placed in: docs/design/07_11_gates_and_submission.md, 07_02_workflow_file_format.md, 07_12_updates.md, 07_13_import_safety.md, 07_16_testing.md, 07_05_entry_points.md, 08_00_left_to_builder.md
Commit: e356a97
Verdict: approved

Open sessions closed: 2026-12-07

## Completeness aid: v1 requirements without a design section (D-03)

Checked 97 v1 requirements on 2026-12-04; 16 have no design section.

A requirement counts as covered when some section explains how it works; a passing mention does not count. The first pass was made by a separate reading agent and spot-checked by hand (four covered requirements and the four inconsistencies below were verified). It is an aid for choosing subjects and for the completeness review, not a gate (D-03).

| ID | Requirement (short) | Nearest section, if any | Why no section explains it |
|---|---|---|---|
| ENV-01 | Build the venv and run tests from a clean checkout | 07_16 | Process item: no developer setup commands |
| ENV-02 | CI runs the tests on every pull request | 07_12, 07_01 | Process item: CI appears only as a release gate and in the Arena MCP repo |
| ENV-03 | A stub Arena MCP for tests | 07_03, 07_16 | Named ("tested against a stub") but its behavior is never described |
| ENV-04 | A secrets scanner over the repo and its history | 10_00 | One risk bullet; nothing on scope or how findings are resolved |
| ECO-01 | ECO creator as a shipped workflow | 07_15 | Only "ported"; the workflow's content is written from Phase 5 on (D-13) |
| ECO-02 | ECO canceler as a shipped workflow | 07_15 | Same as ECO-01 |
| USR-07 | Export one standalone validated workflow | 07_05 | One table row; nothing defines "standalone", the output location or how a refinement's base is handled |
| VER-01 | Code checks on a received submission | 07_11 (2.3) | Intake checks only hash, duplicates, sender and safe extraction; the log, hash, declared-tool and gate checks are absent |
| VER-02 | The Claude API drafts a changelist or proposal | 07_11 | Not mentioned; release is described as a manual review |
| VER-04 | Notify the developer of a waiting submission | 09_00 | Waits on Spike 8; no mechanism yet |
| VER-05 | Verification never accepts or rejects | 07_11 | Only implied; never stated as a rule |
| TST-02 | The harness replays ECO scenarios in dry run | 07_05 | Harness appears only as "scripted scenarios"; no scenario design |
| TST-03 | The harness asserts on the Arena call log | 07_05 | No assertion design |
| TST-04 | The harness's rules for free-text fields | 07_05 | Not described |
| TST-05 | N runs, a pass rate, on demand | 07_05 | N runs and pass rate not described; the design's trigger is "a release that changes the skill", the requirement's is "releasing a shipped workflow" |
| TST-06 | The harness compares log_step with the call log | 07_05 | Not described |

**Requirements the design has since changed** (10). The requirement text is older than the design; they need a decision on whether to update the requirement, not the design. Listed for the roadmap and requirements sync.

| ID | Requirement says | Design now says |
|---|---|---|
| SPK-05, SPK-06 | The spikes run and select a design | Both are deferred (developer's decision 2026-12-03); Design B stays |
| AMCP-03 | `ARENA_HOME` holds the `.env` | `ARENA_HOME` holds non-secret settings; credentials are in Windows Credential Manager |
| ENG-09 | `log_step` moves the step | `advance_step` moves it; `log_step` records events only. No requirement covers `advance_step`, `go_back` or `done_when` |
| SOP-01 | The SOP index refreshes at start when stale | Contradicted inside the design itself, see below |
| SUB-05 | The draft is displayed, never sent | The user approves in the conversation and `send_submission` sends it |
| VER-03 | Drafted material is posted as an issue in a private repo | The developer keeps a private local folder and a SQLite index |
| REL-01 | A definitions bundle and an installer zip | The installer is a `setup.exe` |
| REL-08 | Legacy skills retire after the ECO port works | They are archived early and deleted after the port is released |
| MIG-01 | `_arena_import.py` imports the installed package | It is left as is; the archive is reference only |

**Inconsistencies inside the design found by the check** (not requirement gaps; these come from text added earlier in Phase 1):
- `07_01` says the SOP index "is never refreshed at start-up"; `07_08` says it refreshes "at server start, when it is older than 24 hours".
- `07_01` says the server "does the rest on demand" at start-up; `07_06` runs outcome and abandonment checks "at server startup".
- `07_04` still says `log_step` appends `step` events; `advance_step` now does.
- The harness trigger differs between `07_05` and TST-05.

## Carry-forward items for the review packet (collected during 01-07)

Not edited in this plan; for 01-08 to put in front of the developer.

Requirements and roadmap:
- `PROJECT.md` says the Arena MCP gains only two generic opt-in features; the credential store makes three.
- Two `PROJECT.md` Key Decisions rows no longer match the design: "Submission verification is developer-side and advisory" (it says it avoids an API key, but the design uses the Claude API on the developer's side from code-made structure) and "Verification issues go to a private repo" (the design keeps a private local folder). A new Key Decisions row flags both.
- `VER-05` no longer holds as written: code now sets `viable`. `VER-02` and `VER-04` need rewording. There are no requirements yet for the workflow `uuid`, the status flow, the reminders, the Quality touchpoints or the health check.
- `TST-05` has a broader trigger in the design, and `TST-06` now has two checks. `ENG-09` has no requirement for `advance_step`, `go_back` or `done_when`.
- The ten requirements whose text the design has changed (list above) still need a decision.
- Roadmap: the developer wants a phase (or the first part of Phase 2) that lists the Arena behaviors to replicate, runs them in the developer's sandbox, records the results, and builds the stub from the recordings. `ENV-03` currently sits in Phase 2 ahead of any recording. Phase 12 grows by the status flow, the merge and the reminders. The `uuid` touches the phase that builds the file format. Phase 8 does not mention the Desktop tier or the health check.
- Spikes 4 and 7 could use the developer's sandbox instead of production reads.

Design items:
- Names invented by the assistant: `advance_step`, `go_back`, `send_submission`, `connection_notice`, `submitted`, `health_check`, `viable`, `needs attention`, `accepted`; the `done_when` YAML syntax is only an example.
- The GitHub rate-limit figure in `07_12` ("about 60 requests an hour") is unverified.
- The pandoc GPL licence notice is an open item (`07_14`, `10_00`).
- Spike 8 (how the developer's inbox is read) also blocks the intake tool and the push notification.
- The installer script name `Install-ArenaMCP.ps1` no longer fits an installer for two servers.
- The overview diagram does not show verification, Quality's consultation or the `in progress` step.
- An API key and budget for the harness and the draft step are still an unconfirmed assumption.
- Still thin in the gap list: `USR-07` (Export), `ENV-04` (secrets scanner), `ENV-01`, `ENV-02`, `ECO-01`, `ECO-02`.

## Review packet

- Build: 2026-12-07, compile.ps1 exit 0; main design docx (`docs/design/out/Arena_Workflow_Learning_Loop_Design.docx`) and TEMPLATE_workflow.docx built.
- Criterion 1 (additions): 11 approved additions in ## Sessions, plus the diagram alignment, which is still marked "pending final review in 01-08"; components: 5 added, 0 deferred; flows: 3 added, 0 deferred; figure placement: the figure stays in 07_01 under How the Pieces Fit, with the fenced text sketch beside it.
- Criterion 2 (spike tags): Tag lookup: search docs/design for [Spike N]; 152 tags in the sources, all present in the built docx; spikes 1 to 8 each defined in 09_00_spikes.md.
- Criterion 3 (workflow documents): docs/design/workflows/TEMPLATE_workflow.md builds to docs/design/out/TEMPLATE_workflow.docx.
- Decisions: D-14 confirmed done (no design-documentation requirement IDs in REQUIREMENTS.md); D-15 confirmed (no design-to-code placeholder lines in docs/design); D-16 rule committed in CLAUDE.md (9d9fcd6).
- For your review: the Spike 8 item in 09_00_spikes.md (added in 01-03 from SPK-08, not in the original spec; it now also blocks the intake tool and any push notification); the figure placement; the diagram alignment verdict; no deferred coverage-map rows; remaining gap-list rows USR-07, ENV-04, ENV-01, ENV-02, ECO-01 and ECO-02 (ENV-03, TST-02 to TST-06 and VER-01 to VER-05 are now covered by the design); and every item under "Carry-forward items for the review packet" above.
- Open items: the pytest suite still errors because `respx` is not installed in the active Python (no Python changed in Phase 1; your decision whether to install it); the overview diagram does not show verification, Quality's consultation or the `in progress` step; the roadmap and requirements changes listed in the carry-forward items are not applied; the plan's docx tag check needs `python-docx`, which is not installed, so the tags were counted in the docx XML instead (152 and 152).

## Approval

Approved by the developer on 2026-12-07: "approve"
