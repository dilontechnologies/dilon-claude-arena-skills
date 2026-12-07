---
phase: 01-design-documentation
plan: 07
subsystem: design-docs
tags: [design, test-harness, health-check, verification, release, uuid, new-workflow, gap-list, grilling, session-log]

requires:
  - phase: 01-design-documentation
    provides: "01-05 components and 01-06 data flows, which the open sessions extend; the session log and the session procedure S1 to S7"
provides:
  - "Completeness aid: 97 v1 requirements checked, 16 without a design section, 10 whose text the design has changed, 4 internal inconsistencies (all four fixed)"
  - "Agent-behavior harness design (07_16): two tiers, user simulator, stub Arena MCP, pass rules, cross-check, report, recordings from the developer's sandbox"
  - "Health check as a shipped read-only utility command (07_05), one tool and one prompt, no second skill"
  - "Verification and release (07_11): four code checks, viable and needs attention, status flow, Quality consulted twice, the merge, the new-workflow path, reminders"
  - "Workflow uuid as identity (07_02, 07_12, 07_13); the id is the name"
  - "Carry-forward list for the 01-08 review, kept in the session log"
affects: [01-08, phase-2-stub-from-recordings, phase-8-harness, phase-12-intake-and-verification, file-format-phase]

actuals:
  tasks: 2
  commits: 9
plan_head_before: eaad14afd3fcf296a4be576899d310f040a50b8a
plan_head_after: b813a8f197bdeaa77c81733f99b2a52781ffbdb0

tech-stack:
  added: []
  patterns:
    - "A shipped utility command is a tool plus an MCP prompt handled by the one behavior skill, never a second skill"
    - "Result comes from code, not from Claude: the health check, verification and the harness verdict all return structured results Claude only relays"

key-files:
  created: []
  modified:
    - docs/design/07_16_testing.md
    - docs/design/07_05_entry_points.md
    - docs/design/07_11_gates_and_submission.md
    - docs/design/07_02_workflow_file_format.md
    - docs/design/07_12_updates.md
    - docs/design/07_13_import_safety.md
    - docs/design/07_14_what_ships.md
    - docs/design/08_00_left_to_builder.md
    - docs/design/07_01_how_pieces_fit.md
    - docs/design/07_04_storage_and_run_record.md
    - .planning/phases/01-design-documentation/01-DESIGN-SESSIONS.md

key-decisions:
  - "The harness has two tiers on one set of scenarios and assertions: an automated API tier (N runs, a pass rate, not evidence about Desktop) and a by-hand Desktop tier driven by a developer-only replay skill kept outside the shipped plugin"
  - "The stub Arena MCP is built from behaviors the developer lists, runs in their own Arena sandbox and records; fixtures are rewritten with synthetic content and reviewed before commit"
  - "The health check ships to every user as a read-only tool and MCP prompt of the one behavior skill, reporting structured pass or fail per check"
  - "Verification is code only and sets only viable or needs attention; accepted, declined, in progress, merged and released are set by the developer, and the merge refuses anything not in progress"
  - "The Claude API drafts the changelist or proposal from code-made structure only and never sees run logs, user phrases or Arena identifiers"
  - "Quality is told twice by the developer: a consultation at accepted (approval moves a submission to in progress, refusal means declined) and the sign-off on the merged candidate"
  - "Each workflow has a uuid created by code at Define; the archive rule and refinement compare uuid, and the id is only the name"

patterns-established:
  - "Interview, summarize, draft, build, show the diff, commit only on approval, then log the session"

requirements-completed: []

coverage:
  - id: D1
    description: "A gap list of v1 requirements without a design section exists, and the first subject (consistency fixes) went through a full session"
    verification:
      - kind: other
        ref: "01-DESIGN-SESSIONS.md: 'Checked 97 v1 requirements', commit 888c182"
        status: pass
    human_judgment: false
  - id: D2
    description: "The test harness and health check session is drafted, built and approved"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity source=rendered; no dangling reference; commit df06949"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft"
  - id: D3
    description: "The verification, release and new-workflow session is drafted, built and approved"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity; no dangling reference; no requirement IDs or 20-character identifiers added; commit e356a97"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft"
  - id: D4
    description: "The open sessions are closed, the build exits 0, every approved session entry has an existing commit hash, and no overview file exists"
    verification:
      - kind: other
        ref: "grep 'Open sessions closed:' ok; 11 approved entries, all commits resolve; ls docs/design/*.md names ok; compile.ps1 exit 0"
        status: pass
    human_judgment: false

duration: "about 5 h on 2026-12-07 plus the 2026-12-04 session for Task 1 (approximate; mostly interview and review time)"
completed: 2026-12-07
---

# Phase 1 Plan 07: Open working sessions Summary

**The developer named three subjects across the open sessions: consistency fixes from the completeness check, the test harness with a shipped health check, and verification, release and the new-workflow path. Each was interviewed, drafted, built and approved, and the developer closed the open sessions on 2026-12-07.**

## Performance

- **Duration:** about 5 h on 2026-12-07 plus the 2026-12-04 session for Task 1 (approximate).
- **Tasks:** 2 (Task 1 gap list and first subject; Task 2 further subjects until closed).
- **Commits:** 9, listed below.
- **Files:** 11 modified (10 design files and the session log).

## Accomplishments

- **Gap list (D-03), kept by the developer.** 97 v1 requirements checked against the design: 16 had no design section, 10 have text the design has since changed, and 4 inconsistencies came from earlier Phase 1 text. The four were fixed in the first session.
- **Test harness (`07_16`).** Run before any release that changes a shipped workflow, the skill, or a server tool a workflow relies on, never in CI. An automated API tier does N runs and a pass rate. A by-hand Desktop tier is run by the developer through a developer-only replay skill outside the shipped plugin. A user simulator plays the user in the API tier and the developer in the Desktop tier. The stub Arena MCP is built from behaviors recorded in the developer's sandbox. A pass is judged on the call log by code, in both tiers, with a cross-check against the run record.
- **Health check (`07_05`, `07_14`).** A read-only tool and prompt that every user has. It checks the servers, `whoami`, the environment, `list_workflows` and the skill version, the data folder and Word and Outlook through COM.
- **Verification and release (`07_11`).** Code-only verification with four checks that sets `viable` or `needs attention`. The Claude API drafts from code-made structure only. The developer sets every later status, and the merge refuses any submission that is not `in progress`. Quality is consulted at `accepted` and signs off on the merged candidate. Reminders replace automatic replies.
- **New workflows and identity (`07_02`, `07_12`, `07_13`).** A new workflow takes the same path without the base and diff. Each workflow has a `uuid`; the update's archive rule and refinement compare it, and the `id` is only the name.

## Task Commits

1. **Task 1: gap list, then the first subject**
   - `d69330a` docs(01-07): record the completeness aid for the open sessions
   - `888c182` docs(01-07): reconcile start-up and step wording
   - `d2b84ac` docs(01-07): log the consistency fixes session
2. **Task 2: further developer-named subjects**
   - `df06949` docs(01-07): test harness and health check
   - `5d2f7f3` docs(01-07): log the test harness session
   - `e356a97` docs(01-07): verification, release and new workflows
   - `3663386` docs(01-07): log the verification session and carry-forward items
   - `1a6560f` docs(01-07): close the open sessions

`400e5cb` (a pause record) and `b813a8f` (consuming that handoff) are bookkeeping commits and not part of the plan's work.

## Files Created/Modified

Modified under `docs/design/`: `07_01`, `07_02`, `07_04`, `07_05`, `07_11`, `07_12`, `07_13`, `07_14`, `07_16`, `08_00`, plus the session log. The plan named only `docs/design/` and the log. No file was added, and no overview file exists.

## Decisions Made

See `key-decisions` above. The widest: the workflow `uuid` (it changes the archive rule and the file format), and the human-set status flow with a code-enforced merge gate.

## Deviations from Plan

1. **[Process] Run inline, not by a spawned executor.** The plan requires it, because a spawned executor cannot interview anyone.
2. **[Conflict resolved] The health check is not a second skill.** `07_05` says the plugin carries exactly one behavior skill (DECIDED). The developer's first answer could be read as a second skill, so I asked; the answer was one skill, handling the health check through a tool and prompt.
3. **[Reversal] `VER-05` no longer holds as written.** The developer allowed code to mark a submission `viable`. It stays a report, not an acceptance. Recorded in the carry-forward list.
4. **[Reversal] The first harness draft said recordings were made on production.** The developer has a sandbox, so a second commit changed that text.
5. **[Answer to a different question, caught]** Q106 (what the Claude API sees) was first answered with a decision about the stub and sandbox. Both were kept as separate decisions and Q106 was re-asked.
6. **[Roadmap change not applied]** The developer asked for a phase that lists Arena behaviors, records them in the sandbox and builds the stub from the recordings. `ROADMAP.md` was not edited in this plan; the change is in the carry-forward list for the 01-08 review.
7. **[Names are mine]** `health_check`, `viable`, `needs attention` and `accepted`. `in progress` was the developer's.
8. **[Not done]** The overview diagram was not redrawn for verification, Quality's consultation or `in progress`.
9. **[Handoff consumed]** The `.continue-here.md` and `HANDOFF.json` from the earlier pause were removed in `b813a8f`, as the resume workflow specifies.

**Total deviations:** 9 (none auto-fixed code; all documentation or process).
**Impact:** none on the delivered design; each is recorded so the developer can review it.

## Issues Encountered

- The repo's pytest suite still errors (`respx_mock` fixture not found) because `respx` is not installed in the active Python. No Python or test file changed in this plan, nothing was installed, and the developer has not yet decided whether to install it. The post-merge gate tally stays at 2.

## User Setup Required

None.

## Next Phase Readiness

Carried into **01-08** (review packet and approval): the full list is in `01-DESIGN-SESSIONS.md` under "Carry-forward items for the review packet". The main ones:
- Requirement text that no longer matches (`VER-02`, `VER-04`, `VER-05`, `TST-05`, `TST-06`, `ENG-09` and the ten listed earlier), and requirements that do not exist yet (`uuid`, status flow, reminders, Quality touchpoints, health check).
- The roadmap change for a behavior-recording phase, with the stub built from recordings.
- The `PROJECT.md` "two opt-in features" constraint (the credential store makes three), the unverified GitHub rate-limit figure, the pandoc licence notice, the installer script name and the unconfirmed API key and budget.

## Self-Check: PASSED

- `compile.ps1` exits 0 with the final text; tag parity holds; no `[Spike 5]` or `[Spike 6]` outside a heading lacks the deferred label; no cross-reference is dangling.
- The log has `Open sessions closed: 2026-12-07`; every approved entry (11) has an existing commit hash; `ls docs/design/*.md` shows only `00_meta.md` and `NN_NN_<topic>.md` names.
- No requirement IDs and no 20-character identifiers were added to the design text.
- The pre-existing uncommitted `CLAUDE.md` change and untracked `.planning/state.json` were never staged.
