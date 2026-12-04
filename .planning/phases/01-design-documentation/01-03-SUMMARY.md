---
phase: 01-design-documentation
plan: 03
subsystem: design-docs
tags: [spike-tagging, docs-design, pandoc, dilon-markdown]

requires:
  - phase: 01-design-documentation (plan 01)
    provides: per-workflow build and template; no dependency on this plan's files
  - phase: 01-design-documentation (plan 02)
    provides: the tag convention and the tagging of the other 13 section files
provides:
  - "Explicit [Spike 1] to [Spike 8] numbers on every item in 09_00_spikes.md"
  - "An eighth spike item (developer inbox and notification) worded only from the SPK-08 question"
  - "In-place [Spike N] tags on the spike-dependent decisions in the 15 section files 07_07 to 07_16, 09_00 to 09_02, 10_00 and 11_00"
  - "The four untagged prose spike mentions rewritten into tag form"
  - "The deferred label on every tag of the two deferred spikes outside headings and outside 09_00"
affects: [01-04 (first full compiled check of the tags), 01-08 (developer review of the Spike 8 item), phase-3 post-spike revision (finds tagged text by searching for the tag)]

actuals:
  tokens: 1411
  tasks: 3
  commits: 3
plan_head_before: acb8d6a1874ef8637afdbdb8042a55fbbe11799a
plan_head_after: 71031eac6f6127e53869c499396f7d5a982931b5

tech-stack:
  added: []
  patterns:
    - "Spike tags extend the existing status-tag style: an italic parenthetical, an extended existing parenthetical, or a plain parenthetical inside a table cell"
    - "Tag and deferred label on one source line; no tag inside a fenced code block"

key-files:
  created: []
  modified:
    - docs/design/07_08_validate_and_sop_index.md
    - docs/design/07_09_sop_review.md
    - docs/design/07_11_gates_and_submission.md
    - docs/design/07_12_updates.md
    - docs/design/07_13_import_safety.md
    - docs/design/07_14_what_ships.md
    - docs/design/07_15_migration.md
    - docs/design/07_16_testing.md
    - docs/design/09_00_spikes.md
    - docs/design/09_01_plugin_install_test_plan.md
    - docs/design/09_02_decisions_and_open_facts.md
    - docs/design/10_00_risks.md

key-decisions:
  - "The permit check, child-process Arena access, skill-delivered behavior and the GitHub-release update path are tagged wherever they are restated, matching 01-02, so a search for the tag finds every place Phase 3 must revisit"
  - "Under the deferred-spike baseline (installer delivers the servers), every statement that holds only under that design is tagged as waiting on the deferred spike, including the 07_14 table cells for the release path, apply_update and the installer zip"
  - "A file whose whole content is one fenced block takes no tag, because tags never go inside code"

patterns-established:
  - "Tag form for table cells: a plain parenthetical at the end of the cell; two spikes in one cell are joined with a semicolon and each deferred tag carries the label"

requirements-completed: []

coverage:
  - id: D1
    description: "Every spike in 09_00_spikes.md shows its number as an explicit tag (Spike 1 to Spike 8), and a search for a tag finds the spike's definition"
    verification:
      - kind: other
        ref: "Task 1 verify: for n in 1..8 grep '[Spike n]' 09_00_spikes.md; grep -c '^#\\. ' prints 8; rendered list numbers 1 to 8 agree with the tags"
        status: pass
    human_judgment: false
  - id: D2
    description: "Every tag in the 15 owned files renders as literal text through the compiler's pandoc reader, no numbered spike prose is left untagged, and every deferred-spike tag outside a heading and outside 09_00 carries the deferred label on its own line"
    verification:
      - kind: other
        ref: "per-task verify blocks and plan-level verification: parity source=15 rendered=15 (Task 1), 6=6 (Task 2), 27=27 (Task 3); untagged-prose grep exits 0; deferred-label grep exits 0; 48 tags across the 15 files, above the minimum of 19"
        status: pass
    human_judgment: false
  - id: D3
    description: "The new Spike 8 item (developer inbox and notification) states only the SPK-08 question and nothing the developer has not decided"
    verification: []
    human_judgment: true
    rationale: "The developer must confirm the wording and the decision to add an eighth spike to a design that listed seven; 01-08's review packet carries it"
  - id: D4
    description: "Completeness and accuracy of the tag set: that each tagged statement is one a spike answer could change, and that no spike-dependent decision was missed in the 15 owned files"
    verification: []
    human_judgment: true
    rationale: "Whether a spike's answer could change a statement is a design judgment no command can assert; the developer's completeness review at the end of the phase and Phase 3 are the checks"

duration: 6min
completed: 2026-12-04
status: complete
---

# Phase 1 Plan 03: Spike numbering, Spike 8 and tagging of sections 07_07 to 11_00 Summary

**Every spike in `09_00_spikes.md` now carries its number as `[Spike 1]` to `[Spike 8]` (the eighth, developer inbox and notification, is new), and the spike-dependent decisions in the other 14 owned section files carry in-place tags (48 across the 15 files), with the deferred label on every tag of the two deferred spikes outside `09_00`.**

## Performance

- **Duration:** 6 min
- **Started:** 2026-12-04T15:08:57Z
- **Completed:** 2026-12-04T15:15:20Z
- **Tasks:** 3
- **Files modified:** 12 (3 of the 15 owned files were audited and left unedited)

## Accomplishments
- `09_00_spikes.md`: each of the seven items shows its number inside its bold lead (the two deferred items keep the original `[DEFERRED: ...]` text unchanged after the tag), and the rendered list numbers 1 to 8 agree with the explicit tags.
- The eighth item, `[Spike 8] Developer inbox and notification`, is worded only from SPK-08 (whether Outlook COM or Microsoft Graph can read the developer's inbox, and what else can notify the developer that a submission is waiting), plus an italic note that it was added on 2026-12-04 and is not in the 2026-11-25 spec. No mechanism, tool or decision was added.
- The four untagged numbered spike mentions (`07_16`, `09_01`, and two in `09_02`) are tag form now; the `09_02` heading keeps `{#sec:decided-pending-spike-5}` and carries its deferred label in the first sentence below it. No "seven spikes" count existed anywhere in `docs/design/`.
- Insert-only: the word diff shows only inserted tags and status parentheticals, the named prose rewrites, and one extension of an existing `Claude's call` marker in `07_08` and `07_12` each. No file was moved or renamed (D-10), and `ROADMAP.md` and `STATE.md` were left alone for the deferral mismatch (D-09).

## Task Commits

1. **Task 1: Number every spike in 09_00, add Spike 8, tag the spike pages (tracer)** - `bb90b54` (docs)
2. **Task 2: Define, validate, SOP review, refinement and submission (07_07 to 07_11)** - `3542fe1` (docs)
3. **Task 3: Updates, import, what ships, migration and risks (07_12 to 07_15, 10_00)** - `71031ea` (docs)

**Plan metadata:** recorded in the docs commit that follows this summary.

## Per-file verdicts

- `07_07_define.md`: audited, no spike-dependent decision outside code: the whole file is one fenced step list, which takes no tag, and the dry-run requirement it states holds whatever the spikes find.
- `07_08_validate_and_sop_index.md`: tagged (3 tags)
- `07_09_sop_review.md`: tagged (2 tags)
- `07_10_refinement.md`: audited, no spike-dependent decision: the required dry run before a first real run holds whatever a spike finds, and the file states nothing about what a dry run can show.
- `07_11_gates_and_submission.md`: tagged (1 tag); the "Release (developer)" paragraph names no notification mechanism, so it stays untagged.
- `07_12_updates.md`: tagged (7 tags)
- `07_13_import_safety.md`: tagged (1 tag); its dry-run requirement stays untagged for the same reason as `07_10`.
- `07_14_what_ships.md`: tagged (15 tags)
- `07_15_migration.md`: tagged (1 tag)
- `07_16_testing.md`: tagged (3 tags)
- `09_00_spikes.md`: tagged (8 tags, one number on each definition)
- `09_01_plugin_install_test_plan.md`: tagged (1 tag); the checks and the decision table describe the spike itself and stay untagged.
- `09_02_decisions_and_open_facts.md`: tagged (3 tags); the IT and Claude-admin bullets are open questions, not decisions, and stay untagged.
- `10_00_risks.md`: tagged (3 tags)
- `11_00_deferred.md`: audited, no spike-dependent decision: three deferred scope items (build order, run handoff, peer sharing), none of which a spike answer changes.

## Verification Evidence

- Task 1 verify (5 commands): required tags present; `grep -c '^#\. '` prints 8; no untagged numbered spike prose; parity source=15 rendered=15; deferred-label check empty. Tracer gate: mode `end-of-phase` and the verify was automated-only, so it was re-run end to end and passed before Task 2 started.
- Task 2 verify (3 commands): required tags present; parity source=6 rendered=6; deferred-label check empty.
- Task 3 verify (3 commands): required tags present; parity source=27 rendered=27; deferred-label check empty.
- Plan-level verification: (1) no untagged numbered spike prose across the 15 files, exit 0; (2) 48 tags, above the minimum of 19; (3) `git status --porcelain` shows only owned section files modified, plus the two pre-existing unrelated entries (`CLAUDE.md` modified, `.planning/state.json` untracked), neither staged.
- Extra checks beyond the plan: no tag is followed directly by `(`, `[` or `{`; no line starts with a tag and a colon; no tag is split across a line; the T-01-04 word diffs (`git diff --word-diff`) show only inserted words except the two extended `Claude's call` markers.
- D-09: `git log` over the three plan commits shows none touching `ROADMAP.md` or `STATE.md` (the plan-time state held the Phase 3 blocker line, still present before this plan's own state update).

## Files Created/Modified
- Twelve section files under `docs/design/` (listed in the frontmatter) received inserted tags, and `09_00_spikes.md` also gained the eighth item. Three owned files (`07_07`, `07_10`, `11_00`) were audited and left unedited. No file was created.

## Decisions Made
- **Restated mechanisms are tagged wherever they appear.** The permit check (`07_13`, `07_14`, `07_16`, `10_00`), child-process Arena access (`07_14`) and skill-delivered behavior (`07_08`, `07_12`, `07_14`, `07_15`) follow 01-02's choice, so Phase 3 finds each place by search. The cost is a larger count (48), the gain is that no restatement is missed.
- **Design-B-only statements carry the deferred label.** `07_14` has 15 tags because its table cells state the release path, `apply_update`, the installer zip and the registration rows, each of which the install-design spike can change.
- **No tag inside a fenced block.** `07_07` is one fenced step list, so it carries no tag. Its step 3 (reading SOP clauses live, marking in-scope clauses) and the Define flow's use of the SOP index are the kind of statement Phase 3 will want, so a reader of that file in Phase 3 should read it whole, because a search for tags will not find it.
- **Rule 8 respected:** no list, table or map of tags exists in `docs/design/`, `.planning/` or this SUMMARY; a lookup is a search for the tag.
- No tests added: these are documentation files, so the project's testing rules call for running the render check and reading the output, which the verify blocks do.

## Deviations from Plan

None - plan executed exactly as written. Two borderline judgment calls, not deviations, are recorded under Next Phase Readiness.

## Issues Encountered
None. `git` printed LF-to-CRLF working-copy warnings for the edited files; the diffs are line-level, so line endings were not changed.

## Known Stubs
None.

## Threat Flags
None. Insert-only text edits; no new network, auth, file-access or schema surface.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- **For the developer's review in 01-08:** the new eighth spike item in `09_00_spikes.md` (developer inbox and notification) is flagged. It adds a spike the 2026-11-25 spec never listed, worded only from SPK-08; the developer decides whether the wording and the addition stand.
- 01-04's compile run is the first full compiled check of all tags (this plan used pandoc directly and never ran `compile.ps1`, as the plan directed).
- Borderline calls for the developer's completeness review: the permit-check tags on the `07_16`, `07_13` and `10_00` statements (the statements hold if the permit works as designed, so they are tagged as restatements rather than as new decisions), and the 07_14 version-table and tools-row tags, which are judgment calls the plan did not name.
- `07_07_define.md` is untaggable by construction (one fenced block); see Decisions Made.

## Self-Check: PASSED

- FOUND: all 15 owned section files
- FOUND: `{#sec:decided-pending-spike-5}` in `09_02_decisions_and_open_facts.md`
- FOUND: commit bb90b54
- FOUND: commit 3542fe1
- FOUND: commit 71031ea
- MEASURED: `git rev-list --count acb8d6a..HEAD` = 3 commits, matching `actuals.commits`

---
*Phase: 01-design-documentation*
*Completed: 2026-12-04*
