---
phase: 01-design-documentation
plan: 06
subsystem: design-docs
tags: [design, data-flows, run, submission, release, step-progression, diagram, grilling, session-log]

requires:
  - phase: 01-design-documentation
    provides: "01-04 overview diagram and figure; 01-05 approved component names and the installer, release path, skill and Arena MCP text"
provides:
  - "Flow coverage map: Run, Submission and Release all added (none covered, none deferred)"
  - "The run hop by hop (1.1 to 1.6) and step progression in 07_06, with done_when and optional steps in 07_02"
  - "The submission hop by hop (2.1 to 2.3) in 07_11: size check, approve-and-send through Outlook, developer intake"
  - "Release additions in 07_11 and 07_12: dry run before Quality, five-day connection warning, all-or-nothing apply"
  - "Overview diagram aligned with the flow text, with the figure and the text sketch staying in 07_01"
affects: [01-07, 01-08, phase-3-post-spike-revision, phase-12-intake-tool]

actuals:
  tokens: 9937
  tasks: 3
  commits: 7
plan_head_before: 83b4b4a229dc617e9ea4c0a624d8dcb3831f6e39
plan_head_after: fd3500958924f1d2db48236b0d4cfe3382816858

tech-stack:
  added: []
  patterns:
    - "Hop numbers in the text match the diagram's arrows, with the figure cited as Figure N through a cross-reference"
    - "Step progression is a code decision: advance_step checks done_when and moves the pointer and the permit in one call"

key-files:
  created: []
  modified:
    - docs/design/07_06_run.md
    - docs/design/07_02_workflow_file_format.md
    - docs/design/07_11_gates_and_submission.md
    - docs/design/07_12_updates.md
    - docs/design/07_01_how_pieces_fit.md
    - docs/design/07_04_storage_and_run_record.md
    - docs/design/07_05_entry_points.md
    - docs/design/07_14_what_ships.md
    - docs/design/07_16_testing.md
    - docs/design/09_02_decisions_and_open_facts.md
    - docs/design/10_00_risks.md
    - docs/design/diagrams/learning_loop_overview.drawio
    - .planning/phases/01-design-documentation/01-DESIGN-SESSIONS.md

key-decisions:
  - "Claude never moves the step pointer: advance_step checks the step's done_when (inputs, confirmations, writes, Arena state, required document sections) and, only if all hold, moves it and replaces the permit; no override except optional steps"
  - "The permit's allowed_tools is only the current step's write_tools, and empty when the run has no current step"
  - "A refused write is passed through unchanged, Claude never retries a failed write on its own, and the dry-run question is decided with placeholders, pending Spike 4"
  - "Submissions are approved in the conversation and then sent automatically through Outlook as the user, to the developer address only, once, with the zip's SHA-256 in the body"
  - "A developer intake tool (Phase 12, Spike 8) reads the inbox, verifies the hash and keeps a private local SQLite index outside the repo"
  - "apply_update is all-or-nothing, and a laptop with no successful update check for 5 days gets a connection warning"

patterns-established:
  - "Draft, build, show the diff, commit only on approval, then log the session"

requirements-completed: []

coverage:
  - id: D1
    description: "The flow coverage table has the three required rows, all added, and a Diagram placement entry exists"
    verification:
      - kind: other
        ref: "python required-strings and open-row check on 01-DESIGN-SESSIONS.md: rows 3, open rows 0; grep 'Diagram placement'"
        status: pass
    human_judgment: false
  - id: D2
    description: "The run flow is described hop by hop with step progression, matching the diagram's numbering"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity source=rendered; Figure reference renders as 'Figure 1'"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft (commit b481d4b)"
  - id: D3
    description: "The submission and release flows are described, including sending, intake, the connection warning and the atomic apply"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity; no stale 'displayed, not sent' phrases; dangling cross-reference check"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft (commit 331805f)"
  - id: D4
    description: "learning_loop_overview.drawio carries every hop 1.1 to 1.6, 2.1 to 2.3 and 3.1 to 3.3, with legible labels"
    verification:
      - kind: other
        ref: "python xml.etree check: root mxfile, 15 edges, missing labels []; exported PNG read and every arrow number legible"
        status: pass
    human_judgment: true
    rationale: "Whether the picture explains the design is the developer's judgment at the 01-08 review"

duration: 48 min
completed: 2026-12-04
---

# Phase 1 Plan 06: Data flows Summary

**The three D-05 data flows are described hop by hop and the overview diagram matches them: the run, with step progression decided in code; the submission, approved in the conversation and sent automatically through Outlook; and the release, with an atomic update and a connection warning.**

## Performance

- **Duration:** 48 min (2026-12-04 18:17Z to 19:06Z), mostly interview and review time with the developer
- **Tasks:** 3 (the tracer, the developer-session checkpoint, the diagram alignment)
- **Commits:** 7, listed below
- **Files:** 13 modified

## Accomplishments

- The coverage map showed the Run flow as the large gap, the Submission flow as medium and the Release flow as small after plan 01-05. All three ended `added`.
- **Run (`07_06`, `07_02`):** hops 1.1 to 1.6, a safe-without-the-skill statement, per-step permits, refusal and failure handling, the decided dry-run placeholders, and step progression through `advance_step`, `go_back` and `done_when`.
- **Submission (`07_11`):** build with a size check, a draft shown and approved in the conversation, an automatic send as the user, a fallback when sending fails, and the developer intake tool.
- **Release (`07_11`, `07_12`):** a dry run before Quality's approval, a five-day connection warning, and an all-or-nothing apply.
- **Diagram:** 1.6 added, the Arena MCP marked as two processes, 2.2, 2.3 and 3.1 relabelled, and the installer arrow now reads `setup.exe`.

## Task Commits

1. **Task 1 (tracer): flow coverage map and the run flow**
   - `b481d4b` docs(01-06): describe the run flow and step progression
   - `70cb761` docs(01-06): log the run flow design session
2. **Task 2 (developer sessions): submission, release and the diagram questions**
   - `331805f` docs(01-06): describe the submission and release flows
   - `5df9222` docs(01-06): log the submission and release flow design sessions
   - `4f78bd8` docs(01-06): record the diagram placement decision
3. **Task 3: diagram alignment**
   - `0321a57` docs(01-06): align the overview diagram with the flow text
   - `fd35009` docs(01-06): log the diagram alignment

## Files Created/Modified

Modified: `07_06`, `07_02`, `07_11`, `07_12`, `07_01`, `07_04`, `07_05`, `07_14`, `07_16`, `09_02`, `10_00` under `docs/design/`, plus `diagrams/learning_loop_overview.drawio` and the session log. The plan named `07_06`, `07_11`, `07_12`, `07_01` and the diagram; the rest changed so the new text agrees with the sections that describe the same tools, events and risks.

## Decisions Made

See `key-decisions` above. The two with the widest reach are the move to automatic sending after approval in the conversation (the Outlook click is gone, so a risk entry records that Claude could send without approval) and making step progression a code decision, which adds `done_when` to the workflow file.

## Deviations from Plan

1. **[Process] Run inline, not by a spawned executor.** The plan requires it, because a spawned executor cannot interview anyone.
2. **[Rule 2, missing hop] A sixth run hop was added.** The plan expected hops 1.1 to 1.5. The run's end (outcome check, claim release, permit voiding) had no hop, so 1.6 was added to the text and the diagram.
3. **[Reversal] "Displayed, not sent" was replaced.** The developer asked for the draft to be approved and then sent automatically, which replaced `07_11`'s "the user reviews and clicks send". It still satisfies the privacy constraint in `PROJECT.md` (the user reviews first) because the review moves into the conversation; the sender is the user via Outlook.
4. **[Wording] Recorded inputs stay in the log, not `run.json`.** `07_04` already records inputs as `input` events and keeps `run.json` small, so Q77's "stored in run.json" was applied as log events.
5. **[Edits beyond insertion]** The `07_06` OPEN dry-run paragraph was replaced by the decided approach, and the `step` event in `07_04` changed source from `claude` to `server`.
6. **[Unverified claim]** The GitHub rate-limit figure written into `07_12` ("about 60 unauthenticated requests an hour from one address") is general knowledge, not checked against GitHub's current documentation.
7. **[Names are mine]** `advance_step`, `go_back`, `send_submission`, `connection_notice` and `submitted` were named by me, and the YAML syntax of `done_when` is only an example.

**Total deviations:** 7 (none auto-fixed code; all documentation).
**Impact:** none on the delivered design; each is recorded so the developer can review it.

## Issues Encountered

- The repo's pytest suite still errors (`respx_mock` fixture not found) because `respx` is not installed in the active Python. No Python or test file changed in this plan, nothing was installed, and the test gate was not re-run for this wave.

## User Setup Required

None.

## Next Phase Readiness

Carried into **01-07** (open sessions, completeness aid): the developer names further subjects; the gap list of v1 requirements without a design section is an aid.

Carried into **01-08** (review packet), for the developer to confirm:
- `PROJECT.md` says the Arena MCP gains only two generic opt-in features; the credential store (plan 01-05) makes three.
- The new tools and names (`advance_step`, `go_back`, `send_submission`, `connection_notice`) and the `done_when` and `optional` fields.
- The GitHub rate-limit figure in `07_12`.
- Spike 8 (reading the developer's inbox) now also blocks the intake tool; the pandoc licence notice is still an open item.
- `Install-ArenaMCP.ps1` no longer fits as the name of an installer for two servers.

## Self-Check: PASSED

- `compile.ps1` exits 0 with the final text and the final diagram; tag parity holds in every changed file; no `[Spike 5]` or `[Spike 6]` outside a heading lacks the deferred label; no cross-reference is dangling.
- The flow coverage table has the three required rows, all `| added |`, each with an approved session entry and an existing `Commit:` hash, and the log has a `Diagram placement` entry.
- The diagram has all twelve hop labels (1.1 to 1.6, 2.1 to 2.3, 3.1 to 3.3), and the exported PNG was read to confirm each arrow number is legible.
- No file was added under `docs/design/`, and no overview or high-level-design file exists.
- The 20-character identifier guard finds nothing in the design files, the diagram or the log.
- The pre-existing uncommitted `CLAUDE.md` change and untracked `.planning/state.json` were never staged.
