---
phase: 01-design-documentation
plan: 05
subsystem: design-docs
tags: [design, components, installer, release, behavior-skill, arena-mcp, grilling, session-log]

requires:
  - phase: 01-design-documentation
    provides: "01-02 and 01-03 [Spike N] tag convention; 01-04 overview diagram and its component names"
provides:
  - "Component coverage map: all five D-04 components have a final status of added (none covered, none deferred)"
  - "Installer description in 07_14: form, bundling, credentials, steps, re-run, upgrade, failure, uninstall, distribution"
  - "Release path description in 07_12: CI-built release, publish gates, versions, pinned Arena MCP, testing, withdrawal, trigger"
  - "Behavior skill rules in 07_05 and the archive plan in 07_15"
  - "Arena MCP repository and arena-workflows start-up and log rules in 07_01, including a third opt-in Arena MCP feature (credential store)"
  - "Session log .planning/phases/01-design-documentation/01-DESIGN-SESSIONS.md with five approved session entries"
affects: [01-06, 01-07, 01-08, phase-3-post-spike-revision, phase-12-release]

actuals:
  tokens: 10830
  tasks: 2
  commits: 10
plan_head_before: c9d65b74c524ee60751b48ffe17f186f85efa36e
plan_head_after: 86ad995ab0fe58ee5127960efe23f88c74bd97a5

tech-stack:
  added: []
  patterns:
    - "Design additions are interviewed with the grilling skill, built with compile.ps1, shown to the developer as a diff, and committed only on approval"
    - "Every new spike-dependent statement carries a [Spike N] tag, with the deferred label for Spikes 5 and 6"

key-files:
  created:
    - .planning/phases/01-design-documentation/01-DESIGN-SESSIONS.md
  modified:
    - docs/design/07_14_what_ships.md
    - docs/design/07_12_updates.md
    - docs/design/07_05_entry_points.md
    - docs/design/07_15_migration.md
    - docs/design/07_01_how_pieces_fit.md
    - docs/design/07_03_document_interaction.md
    - docs/design/07_04_storage_and_run_record.md
    - docs/design/07_16_testing.md
    - docs/design/08_00_left_to_builder.md
    - docs/design/09_02_decisions_and_open_facts.md
    - docs/design/10_00_risks.md
    - docs/design/02_00_users_and_environment.md

key-decisions:
  - "Installer: a per-user Inno Setup setup.exe, unsigned, sent by the developer; always the bundled Python; an offline wheelhouse; pandoc.exe bundled (GPL licence notice left as an open item)"
  - "All Arena secrets move to Windows Credential Manager, one entry per environment, issued per user by the Arena administrator; this is a third opt-in Arena MCP feature"
  - "Release is built in CI on a Windows runner with seven publish gates; a bad release is withdrawn by deleting it, and the update notice links to the latest-release page"
  - "One behavior skill; skill_version is an integer bumped only when the server forces it; an outdated skill gives a notice and never a block"
  - "Old per-purpose skills are archived to archive/ as the second migration step, deleted after the ECO port is released"
  - "The Arena MCP is a private repository seeded from this one with git filter-repo, with the same governance as this repo"
  - "Server start-up voids any permit that matches no live claim it owns"

patterns-established:
  - "Hole review before close-out: re-read the sections a plan touched against its new text and fix contradictions in a separate reviewed commit"

requirements-completed: []

coverage:
  - id: D1
    description: "01-DESIGN-SESSIONS.md holds the six required headings and a component coverage table whose five rows are all added"
    verification:
      - kind: other
        ref: "python required-strings check on the log; open rows: 0, rows: 5"
        status: pass
    human_judgment: false
  - id: D2
    description: "Installer described in 07_14 (form, bundling, credentials, steps, re-run, upgrade, failure, uninstall, distribution)"
    verification:
      - kind: other
        ref: "powershell -NoProfile -ExecutionPolicy Bypass -File docs/design/compile.ps1 (exit 0); tag parity source=rendered; identifier guard clean"
        status: pass
    human_judgment: true
    rationale: "Whether the described installer is the one the developer wants is the developer's judgment; each draft was approved before commit (commit b06e44a, reworked in 86ad995)"
  - id: D3
    description: "Release path described in 07_12 (CI build, publish gates, versions, pinned Arena MCP, testing, withdrawal, trigger)"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity; dangling cross-reference check"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft (commit b9c3cda, reworked in 86ad995)"
  - id: D4
    description: "Behavior skill rules in 07_05 and the archive and delete plan in 07_15"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity; every [Spike 5] or [Spike 6] outside headings carries the deferred label on its own line"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft (commit 8c1f4a8); the superseded 07_15 bullet was rewritten with the developer's agreement"
  - id: D5
    description: "Arena MCP repository, pin and credential store, and arena-workflows start-up and log, in 07_01"
    verification:
      - kind: other
        ref: "compile.ps1 exit 0; tag parity; cross-reference check"
        status: pass
    human_judgment: true
    rationale: "Developer approval of the draft (commit e7fc554, extended in 86ad995)"
  - id: D6
    description: "Existing sections reconciled with the new text; no new overview file; no 20-character identifier introduced"
    verification:
      - kind: other
        ref: "git diff --name-status shows no added file under docs/design; grep -E '\\b[A-Z0-9]{20}\\b' over docs/design and the log finds none"
        status: pass
    human_judgment: false

duration: 143 min
completed: 2026-12-04
---

# Phase 1 Plan 05: Component descriptions Summary

**The five D-04 components are now described where they fit, each from a grilling interview and each approved by the developer: the installer, the release path, the behavior skill, the Arena MCP repository and `arena-workflows` start-up, plus a hole review that fixed what the first pass left inconsistent.**

## Performance

- **Duration:** 143 min (2026-12-04 15:30Z to 17:53Z), most of it interview and review time with the developer
- **Tasks:** 2 (the tracer task, then the developer-session checkpoint task)
- **Commits:** 10, listed below
- **Files:** 1 created, 12 modified

## Accomplishments

- The coverage map was written first and showed the installer and release path as the large gaps. All five rows ended `added`.
- **Installer** (`07_14`): per-user unsigned `setup.exe`; bundled Python and offline wheelhouse; pandoc bundled; Credential Manager credentials with a form and a Test login; provisional nine-step order; re-run, upgrade, failure and two-box uninstall.
- **Release path** (`07_12`): CI builds on a Windows runner; seven publish gates; CI-generated manifest; pinned Arena MCP wheel; pre-release testing; withdrawal by deletion; the trigger and the Quality-approval checkbox.
- **Behavior skill** (`07_05`, `07_15`): one skill; the `skill_version` rule; notice-only outdated handling; the on-demand harness as its check; archive the old skills now and delete them after the port.
- **Arena MCP and `arena-workflows`** (`07_01`, `07_03`): a private seeded repository with this repo's governance; the pin rule; the credential store; lazy child start; permit voiding at start-up; per-process capped logs.
- A hole review, requested by the developer before close-out, found 28 items; the mechanical ones and the decisions were resolved in two further commits.

## Task Commits

1. **Task 1 (tracer): coverage map and the installer end to end**
   - `881e93f` docs(01-05): start design session log with component coverage map
   - `b06e44a` docs(01-05): describe how the installer works
2. **Task 2 (developer sessions): the other four components**
   - `b9c3cda` docs(01-05): describe how a release is produced
   - `8c1f4a8` docs(01-05): describe the behavior skill and archive the old skills
   - `e7fc554` docs(01-05): describe the Arena MCP repo, its pin and arena-workflows start-up
3. **Hole review (developer-requested)**
   - `4e7cde9` docs(01-05): reconcile existing sections with the component additions
   - `86ad995` docs(01-05): settle installer, credential, log and release decisions
4. **Session log commits:** `9b7b071`, `52928bc`, `f34f7ec`

## Files Created/Modified

Created: `.planning/phases/01-design-documentation/01-DESIGN-SESSIONS.md`.
Modified: `07_14`, `07_12`, `07_05`, `07_15`, `07_01`, `07_03`, `07_04`, `07_16`, `08_00`, `09_02`, `10_00` and `02_00` under `docs/design/`.
Only `07_14`, `07_12`, `07_05`, `07_15` and `07_01` were named by the plan. The rest were changed by the hole review to remove contradictions (the plan allows the developer to choose other sections).

## Decisions Made

See `key-decisions` above. The ones with the widest reach: Credential Manager for all secrets (a third opt-in Arena MCP feature, which contradicts the `PROJECT.md` constraint of "only two generic opt-in knobs"), the bundled-Python-only rule, and archiving the old skills early.

## Deviations from Plan

1. **[Process] The plan was run inline, not by a spawned executor.** The plan itself says it must be, because a spawned executor cannot interview anyone. Not a defect.
2. **[Rule 2, missing consistency] Hole review added two commits beyond one-per-component.** The developer asked for a thorough check before moving on. It touched nine files the plan did not list. Commits `4e7cde9` and `86ad995`, each shown to and approved by the developer.
3. **[Wording] One commit covers two components.** `e7fc554` holds the Arena MCP and `arena-workflows` additions, approved together; both have session entries pointing at it.
4. **[Correction] The coverage map under-counted what was already written.** It listed the fate of the old per-document skills as a gap; `07_15` already covered it. Corrected in the session.
5. **[Correction] An inaccurate claim I made was withdrawn.** I said bundling pandoc would let the install work offline; it would not without a wheelhouse. The developer chose the wheelhouse.
6. **[Edits beyond insertion]** Several existing statements were rewritten with the developer's approval: the `07_15` "retire only after the port" bullet, "skill(s)" to "skill", and the open "which copy to seed from" sentence.
7. **[Orchestrator-level]** For waves 1 to 4, executors were told to read the workflow files by path, not given them inlined, to stay within context limits.

**Total deviations:** 7 (none auto-fixed code; all documentation).
**Impact:** none on the delivered design; each is recorded so the developer can review.

## Issues Encountered

- The repo's pytest suite errors (`respx_mock` fixture not found) because `respx` is not installed in the active Python. No Python or test file changed in this phase; nothing was installed. The post-merge gate recorded two failures for waves 1 and 2.
- The hole review items still open after this plan are listed under Next Phase Readiness.

## User Setup Required

None.

## Next Phase Readiness

Carried into **01-06** (data flows and the diagram):
- The diagram's `installer zip` label should read `setup.exe`, and flow 3.x lacks the CI build step, the bundled Python and pandoc, the wheelhouse and the private Arena MCP repository.
- The run flow should reflect permit voiding at start-up.

Carried into **01-08** (review packet), for the developer to confirm:
- The pandoc GPL licence notice is an open item in `07_14` and `10_00`.
- `PROJECT.md` says the Arena MCP gains only two generic opt-in knobs; the credential store makes three. Amend when it is built.
- `Install-ArenaMCP.ps1` no longer fits as a name for an installer of two servers; the name was left alone.
- Spike 8 (from 01-03) still needs the developer's confirmation.

## Self-Check: PASSED

- `compile.ps1` exits 0 with the final text; tag parity holds (source equals rendered) in every changed file; no `[Spike 5]` or `[Spike 6]` outside a heading lacks the deferred label; no cross-reference is dangling.
- The component coverage table has the five required rows, all `| added |`, and five session entries each with `Verdict: approved` and a `Commit:` hash that exists in `git log`.
- No file was added under `docs/design/`, and no overview or high-level-design file exists.
- The 20-character identifier guard finds nothing in the design files or the log.
- The pre-existing uncommitted `CLAUDE.md` change and untracked `.planning/state.json` were never staged.
