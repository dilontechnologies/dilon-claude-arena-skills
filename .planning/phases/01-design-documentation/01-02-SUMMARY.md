---
phase: 01-design-documentation
plan: 02
subsystem: design-docs
tags: [spike-tagging, docs-design, pandoc, dilon-markdown]

requires:
  - phase: 01-design-documentation (plan 01)
    provides: per-workflow build and template; no dependency on this plan's files
provides:
  - "In-place [Spike N] tags on every spike-dependent decision in the 13 section files 01_00 to 07_06 and 08_00"
  - "The three untagged prose spike mentions rewritten into tag form"
  - "The deferred label on every tag of the two deferred spikes outside headings"
affects: [01-03 (same convention on the other 15 files), 01-04 (first full compiled check of the tags), phase-3 post-spike revision (finds tagged text by searching for the tag)]

actuals:
  tokens: 1856
  tasks: 3
  commits: 3
plan_head_before: ba9a49a53d07e60e9c40f67e53139786eb493ebf
plan_head_after: d90e1b4182e097882f37b61d466469a96c7c2ab0

tech-stack:
  added: []
  patterns:
    - "Spike tags extend the existing status-tag style: an italic parenthetical, an extended existing parenthetical, or a plain parenthetical inside a table cell"
    - "Tag and deferred label on one source line; no tag inside a fenced code block"

key-files:
  created: []
  modified:
    - docs/design/01_00_intent.md
    - docs/design/02_00_users_and_environment.md
    - docs/design/03_00_goals.md
    - docs/design/04_00_constraints.md
    - docs/design/05_00_approaches_considered.md
    - docs/design/06_00_concepts.md
    - docs/design/07_01_how_pieces_fit.md
    - docs/design/07_02_workflow_file_format.md
    - docs/design/07_03_document_interaction.md
    - docs/design/07_04_storage_and_run_record.md
    - docs/design/07_05_entry_points.md
    - docs/design/07_06_run.md
    - docs/design/08_00_left_to_builder.md

key-decisions:
  - "A statement that restates a spike-tested mechanism (permit check, child-process Arena access, installer delivery) is tagged in every section where it appears, not only where it is first decided, because Phase 3 finds text by searching for the tag"
  - "Goals and constraints are tagged only where they name a spike-tested mechanism; facts and choices that hold whatever a spike answers are left untagged"
  - "No spike-to-decision map, table or index exists anywhere; this SUMMARY records per-file counts only (D-07)"

patterns-established:
  - "Tag form: italic parenthetical at the end of the sentence or bullet; existing italic parentheticals and DECIDED markers are extended in place; table cells use a plain parenthetical"

requirements-completed: []

coverage:
  - id: D1
    description: "Every tag renders as literal text through the Dilon compiler's pandoc reader (source and rendered tag counts equal, none split across lines), no untagged numbered spike prose remains in the 13 owned files, and every deferred-spike tag outside a heading carries the deferred label on its own line"
    verification:
      - kind: other
        ref: "per-task verify blocks and the plan-level verification: parity source=26 rendered=26 (Task 3 files), source=10 rendered=10 (Task 2 files and 05_00), source=10 rendered=10 (Task 1 files); ! grep -niE 'spike [0-9]' | grep -v '[Spike N]' exits 0; deferred-label grep exits 0"
        status: pass
    human_judgment: false
  - id: D2
    description: "Completeness and accuracy of the tag set: that each tagged statement is one a spike answer could change, and that no spike-dependent decision was missed in the 13 owned files"
    verification: []
    human_judgment: true
    rationale: "Whether a spike's answer could change a statement is a design judgment no command can assert; the developer's completeness review at the end of the phase and Phase 3 are the checks"

duration: 8min
completed: 2026-12-04
status: complete
---

# Phase 1 Plan 02: Spike tagging of sections 01 to 08 Summary

**Every spike-dependent decision in the first 13 design section files now carries an in-place `[Spike N]` tag in the existing status-tag style (47 tags), the deferred spikes carry the 2026-12-03 deferral label, and every tag renders as literal text through the Dilon compiler's pandoc reader.**

## Performance

- **Duration:** 8 min
- **Started:** 2026-12-04T14:58:42Z
- **Completed:** 2026-12-04T15:06:34Z
- **Tasks:** 3
- **Files modified:** 13

## Accomplishments
- The three untagged prose spike mentions (two numbered, one clause-extraction) are now tags, and the one wrapped across two source lines is re-wrapped onto one line.
- All 13 owned files were read in full and audited against the plan's rule 2; 12 carry tags, and the front-matter-only `00_meta.md` was audited and left unedited.
- Insert-only: the word diff shows only inserted tags and status parentheticals, the named prose rewrites and line re-wraps. The fenced diagram in `07_01_how_pieces_fit.md` is unchanged.
- No tag inside a heading was needed; no `{#sec:...}` id changed.

## Task Commits

1. **Task 1: Prove the tag convention on 05_00, 07_02, 07_05 (tracer)** - `6db76e8` (docs)
2. **Task 2: Framing sections (01_00, 02_00, 03_00, 04_00, 06_00)** - `1505c66` (docs)
3. **Task 3: Core design sections (07_01, 07_03, 07_04, 07_06, 08_00)** - `d90e1b4` (docs)

**Plan metadata:** recorded in the docs commit that follows this summary.

## Per-file verdicts

- `00_meta.md`: audited, no spike-dependent decision: front matter only, and it was not edited.
- `01_00_intent.md`: tagged (3 tags)
- `02_00_users_and_environment.md`: tagged (3 tags)
- `03_00_goals.md`: tagged (1 tag)
- `04_00_constraints.md`: tagged (1 tag)
- `05_00_approaches_considered.md`: tagged (3 tags)
- `06_00_concepts.md`: tagged (2 tags)
- `07_01_how_pieces_fit.md`: tagged (6 tags)
- `07_02_workflow_file_format.md`: tagged (1 tag)
- `07_03_document_interaction.md`: tagged (6 tags)
- `07_04_storage_and_run_record.md`: tagged (2 tags)
- `07_05_entry_points.md`: tagged (7 tags)
- `07_06_run.md`: tagged (4 tags)
- `08_00_left_to_builder.md`: tagged (8 tags)

Statements the audit weighed and left untagged: the facts in `04_00` (SOP revision carries a pdf and a docx), the constraints that hold whatever a spike answers (no conversation identity, servers cannot see each other's calls, no GitHub credentials), the goals other than the permit-check goal, the concept definitions of claim and run, and the entry-point rows other than the two that name Desktop prompts and the email draft.

## Verification Evidence

- Task 1 verify (4 commands): required tags present; no untagged numbered spike prose; parity source=10 rendered=10; deferred-label check empty. Tracer gate: mode `end-of-phase` and the verify was automated-only, so it was re-run end to end and passed before Task 2 started.
- Task 2 verify (3 commands): required tag present; parity source=10 rendered=10 across the five files; deferred-label check empty. `git show --stat 1505c66` does not list `00_meta.md`.
- Task 3 verify (3 commands): required tags present; parity source=26 rendered=26; deferred-label check empty. The word diff of `07_01_how_pieces_fit.md` has no hunk inside the fenced `text` block.
- Plan-level verification: (1) no untagged numbered spike prose in the 13 files, exit 0; (2) 47 tags across the 13 files, above the minimum of 10; (3) `git status --porcelain` shows only owned section files modified, plus the two pre-existing unrelated entries (`CLAUDE.md` modified, `.planning/state.json` untracked), neither staged.
- Extra checks beyond the plan: no tag is followed directly by `(`, `[` or `{`; no line starts with a tag and a colon; no tag is split across lines.

## Files Created/Modified
- Thirteen section files under `docs/design/` (listed in the frontmatter) received inserted tags only. No file was created.

## Decisions Made
- **Restated mechanisms are tagged wherever they appear.** The permit check, child-process Arena access, claim liveness and takeover, Outlook draft creation, and installer-delivers-the-servers each appear in several sections. Rule 7 of the convention says tag every statement, so each section carries its own tag; the cost is more tags (47), the gain is that Phase 3 finds every place by search.
- **The deferred install-design spike is tagged where a statement asserts installer delivery or the GitHub-release update path.** The baseline design assumes the installer delivers the servers until that spike runs, so those statements are spike-dependent by the design's own wording. These tags carry the deferral label.
- **Goals and constraints are tagged only for the permit-check goal and the two-knobs constraint.** Everything else in `03_00` and `04_00` holds whatever a spike answers.
- **Rule 8 respected:** no list, table or map of tags exists in `docs/design/`, `.planning/` or this SUMMARY; a lookup is a search for the tag.
- No tests added: these are documentation files, so the project's testing rules call for running the render check and reading the output, which the verify blocks do.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 2 - Missing critical] Distribution row in 05_00 missed in the first task's audit**
- **Found during:** Task 2 (judging installer and release statements in `02_00`)
- **Issue:** `05_00_approaches_considered.md` states the GitHub Releases distribution choice, which a deferred spike can change, but Task 1 had tagged only the skill and permit-check rows.
- **Fix:** Added the tag and deferral label in the table cell, in the Task 2 commit, rather than rewriting the committed Task 1 commit.
- **Files modified:** `docs/design/05_00_approaches_considered.md`
- **Verification:** the Task 2 deferred-label check covers `05_00` and passes; parity equal.
- **Committed in:** `1505c66`

---

**Total deviations:** 1 auto-fixed (1 missing critical)
**Impact on plan:** None on scope; one more tag in a file the plan owns. The plan's Task 2 `files` list does not name `05_00`, so a reviewer comparing commit file lists will see it there.

## Issues Encountered
None. `git` printed LF-to-CRLF working-copy warnings for the edited files; the diffs are line-level, so line endings were not changed.

## Known Stubs
None.

## Threat Flags
None. Insert-only text edits; no new network, auth, file-access or schema surface.

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- 01-03 applies the same convention to the other 15 files and numbers `09_00_spikes.md`; `09_02_decisions_and_open_facts.md` still has one untagged prose mention of a spike in a heading ("Decided, Pending Spike 5"), which is 01-03's file.
- 01-04's compile run is the first full compiled check of the tags (this plan used pandoc directly and never ran `compile.ps1`).
- Developer review at the end of the phase should look at the borderline calls: the permit-check tags on a goal and a constraint, and the installer and release-path tags, since those are judgment calls rather than named in the plan.

## Self-Check: PASSED

- FOUND: all 13 owned section files
- FOUND: commit 6db76e8
- FOUND: commit 1505c66
- FOUND: commit d90e1b4
- MEASURED: `git rev-list --count ba9a49a..HEAD` = 3 commits, matching `actuals.commits`

---
*Phase: 01-design-documentation*
*Completed: 2026-12-04*
