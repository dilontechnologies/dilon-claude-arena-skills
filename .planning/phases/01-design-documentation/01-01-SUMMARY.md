---
phase: 01-design-documentation
plan: 01
subsystem: docs-build
tags: [powershell, dilon-compiler, pandoc, docx, workflow-design-template]

requires:
  - phase: none
    provides: first plan of the first phase
provides:
  - "docs/design/workflows/ folder with TEMPLATE_workflow.md (Dilon front matter, five headings, authoring guidance)"
  - "compile.ps1 Invoke-DilonCompiler function shared by the main build and the per-workflow build"
  - "one docx per docs/design/workflows/*.md written to docs/design/out/<name>.docx"
affects: [phase-5-workflow-design-documents, 01-04 draw.io export block in compile.ps1]

actuals:
  tokens: 1400
  tasks: 2
  commits: 2
plan_head_before: 64e2efdc70fe637e61d0a5cb5c6eb85041546109
plan_head_after: c4d2d687291bed64c65b97e6d18fad3a6c11acb4

tech-stack:
  added: []
  patterns:
    - "One compile unit (Invoke-DilonCompiler: input, output, working directory) used by every document build"
    - "Per-workflow design documents are standalone Dilon documents, compiled non-recursively from workflows/"

key-files:
  created:
    - docs/design/workflows/TEMPLATE_workflow.md
  modified:
    - docs/design/compile.ps1

key-decisions:
  - "Promoted the single document build to a reusable function (Invoke-DilonCompiler) instead of copying the main build's Push-Location/try block for workflows (assumption-delta decision in the plan)"
  - "Template uses plain level-2 headings with no {#sec:} ids and bracketed placeholders only, because it compiles on its own and the compiler reads raw HTML"
  - "The compile failure message names the input file, so a malformed workflow file stops the build with its path in the error"

patterns-established:
  - "Workflow design documents: copy TEMPLATE_workflow.md to workflows/<workflow id>.md and keep the five headings in order"

requirements-completed: []

coverage:
  - id: D1
    description: "compile.ps1 still builds the main design docx from the top-level section files only (29 sections), unchanged in behavior"
    verification:
      - kind: other
        ref: "powershell -NoProfile -ExecutionPolicy Bypass -File docs/design/compile.ps1 (exit 0, 'Combining 29 section files...')"
        status: pass
    human_judgment: false
  - id: D2
    description: "compile.ps1 builds one docx per workflows/*.md into out/, named after the source file, with nothing from workflows/ reaching the main combined document"
    verification:
      - kind: other
        ref: "compile.ps1 output contains TEMPLATE_workflow.docx; ! grep -q 'Workflow Design:' docs/design/out/combined.md"
        status: pass
    human_judgment: false
  - id: D3
    description: "TEMPLATE_workflow.md carries Dilon front matter and exactly five headings (Purpose, SOP clauses traced, Steps, Write tools used, Spike dependencies) plus authoring guidance that compiles cleanly on its own"
    verification:
      - kind: other
        ref: "python-docx check on docs/design/out/TEMPLATE_workflow.docx: no missing headings, no TEMPLATE NOTE leak, 4 tables"
        status: pass
    human_judgment: false
  - id: D4
    description: "A malformed workflow file stops the build with a non-zero exit and an error naming the file"
    verification:
      - kind: other
        ref: "negative check with workflows/zz_negative_check.md (malformed YAML): compile exit=1, log names the file"
        status: pass
    human_judgment: false

duration: 2min
completed: 2026-12-04
status: complete
---

# Phase 1 Plan 01: Per-workflow design document build Summary

**compile.ps1 now builds one standalone docx per workflows/*.md through a shared Invoke-DilonCompiler function, with a five-heading Dilon template that compiles on its own and a malformed workflow file failing the build by name.**

## Performance

- **Duration:** 2 min
- **Started:** 2026-12-04T14:54:52Z
- **Completed:** 2026-12-04T14:56:50Z
- **Tasks:** 2
- **Files modified:** 2 (1 created, 1 modified)

## Accomplishments
- `docs/design/workflows/TEMPLATE_workflow.md`: Dilon front matter and exactly five level-2 headings, each with a bracketed placeholder naming the 07_02 workflow file fields it documents, plus an HTML `TEMPLATE NOTE:` comment (dropped by the compiler) and two tables (SOP clauses, write tools).
- `compile.ps1`: `Invoke-DilonCompiler` (`-InputPath`, `-OutputPath`, `-WorkingDirectory`) replaces the main build's inline `Push-Location` block; a non-recursive loop over `workflows\*.md` builds `out\<BaseName>.docx` with the working directory set to `workflows\`; a missing folder prints a skip message and exits 0.
- Failure path proven: a temporary file with malformed YAML made the build exit 1, and the error text named `zz_negative_check.md`.

## Task Commits

1. **Task 1: End-to-end per-workflow build (tracer)** - `4b93387` (feat)
2. **Task 2: Template authoring guidance and negative check** - `c4d2d68` (docs)

**Plan metadata:** recorded in the docs commit that follows this summary.

## Verification Evidence

Negative-check output line: `compile exit=1` (log names `docs\design\workflows\zz_negative_check.md`; the temporary file and any docx were removed, so `workflows/` holds only `TEMPLATE_workflow.md`).

Final build, exact `Output:` lines (the compiler also prints its own `Output:` line, so each path appears twice):

```
Combining 29 section files...
Output: C:\Users\bchaloux.DT\Local_Repos\skills\Dilon_Arena_Skills\docs\design\out\Arena_Workflow_Learning_Loop_Design.docx
Output: C:\Users\bchaloux.DT\Local_Repos\skills\Dilon_Arena_Skills\docs\design\out\Arena_Workflow_Learning_Loop_Design.docx
Compiling 1 workflow document(s)...
Output: C:\Users\bchaloux.DT\Local_Repos\skills\Dilon_Arena_Skills\docs\design\out\TEMPLATE_workflow.docx
Output: C:\Users\bchaloux.DT\Local_Repos\skills\Dilon_Arena_Skills\docs\design\out\TEMPLATE_workflow.docx
```

Tracer gate: Task 1's verify was automated-only (mode `end-of-phase`), so it was re-run end to end and passed before Task 2 started.

## Files Created/Modified
- `docs/design/workflows/TEMPLATE_workflow.md` - stub template for per-workflow design documents (D-12)
- `docs/design/compile.ps1` - `$WorkflowsDir`, `Invoke-DilonCompiler`, per-workflow build block, header comment (D-11); path assignments realigned for the longer variable name

## Decisions Made
- Promoted the one-document build to `Invoke-DilonCompiler` rather than duplicating the main build's block, as the plan's assumption-delta decision specified.
- No tests added: compile.ps1 is a documentation build script, so the project's testing rules call for running it and checking its output, which the verify blocks do.

## Deviations from Plan

### Auto-fixed Issues

**1. [Rule 1 - Bug] TEMPLATE NOTE quoted the forbidden `[](#sec:...)` string**
- **Found during:** Task 2 (acceptance criteria check)
- **Issue:** The note's first draft quoted the literal `[](#sec:...)` cross-reference form, which the acceptance criterion `contains no [](#sec:` would flag.
- **Fix:** Reworded to "Do not use #sec: cross-references (the empty-label link form)".
- **Files modified:** docs/design/workflows/TEMPLATE_workflow.md
- **Verification:** `grep -cF '[](#sec:'` returns 0; positive build check passes.
- **Committed in:** c4d2d68

---

**Total deviations:** 1 auto-fixed (1 bug, caught before commit)
**Impact on plan:** None. Wording only.

## Issues Encountered
None. Realigning `compile.ps1`'s path block so `$WorkflowsDir` lines up with the others touches six existing assignment lines, whitespace only.

## Known Stubs
None. The bracketed placeholders in `TEMPLATE_workflow.md` are the intended content of a template (D-12); real workflow documents are written from Phase 5 (D-13).

## User Setup Required
None - no external service configuration required.

## Next Phase Readiness
- 01-04 can extend the draw.io export block in `compile.ps1`; this plan left it untouched.
- Phase 5 can copy `TEMPLATE_workflow.md` to `workflows/<workflow id>.md` and the build picks it up with no further script change.

## Self-Check: PASSED

- FOUND: docs/design/workflows/TEMPLATE_workflow.md
- FOUND: docs/design/compile.ps1
- FOUND: commit 4b93387
- FOUND: commit c4d2d68

---
*Phase: 01-design-documentation*
*Completed: 2026-12-04*
