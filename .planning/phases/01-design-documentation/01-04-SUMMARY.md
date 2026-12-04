---
phase: 01-design-documentation
plan: 04
subsystem: docs-build
tags: [drawio, diagram, powershell, dilon-compiler, docx, build-guard]

requires:
  - phase: 01-design-documentation
    provides: "01-01 compile.ps1 Invoke-DilonCompiler and per-workflow loop; 01-02 and 01-03 [Spike N] tags in the section sources"
provides:
  - "docs/design/diagrams/learning_loop_overview.drawio: five components, boundary-only elements, data objects and the three numbered flows as one uncompressed draw.io diagram"
  - "Captioned figure {#fig:learning-loop-overview} in 07_01_how_pieces_fit.md, embedded in the main design docx from the exported PNG"
  - "compile.ps1 draw.io block that fails on a missing executable or a missing PNG, naming the diagram"
  - "compile.ps1 output-path collision guard for per-workflow documents"
affects: [01-05, 01-06, 01-08, phase-5-workflow-design-documents]

actuals:
  tokens: 4325
  tasks: 2
  commits: 3
plan_head_before: 4fd31c9fb060783ed75ad3b203aa0f414116322d
plan_head_after: 3c32e58eb6ef35f8564622bcf8d941f96de81937

tech-stack:
  added: []
  patterns:
    - "Diagram source is hand-written uncompressed draw.io XML so it diffs in git; the PNG is a gitignored build output re-exported on every build"
    - "Build steps that depend on an external GUI tool remove the previous output first and fail when the new output is absent"

key-files:
  created:
    - docs/design/diagrams/learning_loop_overview.drawio
  modified:
    - docs/design/07_01_how_pieces_fit.md
    - docs/design/compile.ps1

key-decisions:
  - "A missing draw.io fails the build (exit 1) instead of skipping the export: diagrams/png/ is gitignored, so a fresh checkout has no PNG, and a skip on a machine with an old PNG would build a docx with a stale diagram"
  - "Release path (not the Developer) is the source of arrow 3.1, so the Developer element appears once, as the destination of 2.3 and the source of the sign-off helper"
  - "The figure sits after the opening paragraph of 07_01 and before the fenced ASCII sketch; the sketch is untouched and its fate is left to the developer"

patterns-established:
  - "Output-path collision guard: compare full paths case-insensitively against every file the script itself writes"

requirements-completed: []

coverage:
  - id: D1
    description: "learning_loop_overview.drawio holds the five components, the boundary-only elements, the data objects and 14 edges including 1.1-1.5, 2.1-2.3 and 3.1-3.3"
    verification:
      - kind: other
        ref: "python xml.etree check over the .drawio: root mxfile, no missing numbered labels"
        status: pass
    human_judgment: true
    rationale: "Layout, legibility and whether the picture explains the design are judgments the developer makes in 01-06 and 01-08; the check proves only that the required elements exist"
  - id: D2
    description: "compile.ps1 exports the diagram to diagrams/png/learning_loop_overview.png and the main design docx embeds it as a captioned figure"
    verification:
      - kind: other
        ref: "powershell -NoProfile -ExecutionPolicy Bypass -File docs/design/compile.ps1 (exit 0, 'Exporting 1 diagram(s) to PNG...'); python-docx inline_shapes = 1"
        status: pass
    human_judgment: false
  - id: D3
    description: "A missing draw.io executable or an export that leaves no PNG stops the build with a non-zero exit and the diagram named"
    verification:
      - kind: other
        ref: "compile.ps1 -DrawioExe C:\\no-such-dir\\draw.io.exe: exit 1, log names learning_loop_overview.drawio; -DrawioExe whoami.exe: exit 1, 'draw.io did not export learning_loop_overview.drawio'"
        status: pass
    human_judgment: false
  - id: D4
    description: "A workflow file whose docx path matches the main docx (or another build output) stops the build instead of overwriting it"
    verification:
      - kind: other
        ref: "temp workflows/Arena_Workflow_Learning_Loop_Design.md and lower-case variant: compile exit=1, log names the file; clean run exit 0"
        status: pass
    human_judgment: false
  - id: D5
    description: "[Spike N] tags written by 01-02 and 01-03 survive the real Dilon compiler"
    verification:
      - kind: other
        ref: "python-docx text count of '[Spike' = 95, required 95 (count in docs/design/*.md)"
        status: pass
    human_judgment: false

duration: 7min
completed: 2026-12-04
status: complete
---

# Phase 1 Plan 04: Overview diagram and hardened draw.io export Summary

**One uncompressed draw.io overview diagram (five components, boundary-only elements, three numbered flows) exported by compile.ps1 and embedded as a figure in the main design docx, with the draw.io step and the per-workflow output path both failing loudly instead of silently.**

## Performance

- **Duration:** 7 min
- **Started:** 2026-12-04T15:18:55Z
- **Completed:** 2026-12-04T15:26:03Z
- **Tasks:** 2 plan tasks plus 1 orchestrator-requested guard
- **Files modified:** 3 (1 created, 2 modified)

## Accomplishments
- `docs/design/diagrams/learning_loop_overview.drawio`: blue component boxes (`Arena MCP`, `arena-workflows MCP`, `Behavior skill + plugin`, `Installer`, `Release path`), grey boundary-only elements (`Claude Desktop`, `Arena (REST)`, `GitHub`, `Word`, `Outlook`, `User`, `Developer`, `Quality`), note-shaped data objects (`permit file`, `run records`, `submission zip`, `shipped workflows`), a dashed `User's Windows laptop` boundary, and arrows `1.1` to `1.5` (blue), `2.1` to `2.3` (green), `3.1` to `3.3` (orange) with three dotted helper arrows and a legend. Every arrow number is readable in the 600 px PNG.
- `07_01_how_pieces_fit.md`: captioned figure `{#fig:learning-loop-overview}` inserted before the fenced `text` sketch; the main docx now holds 1 image (0 at HEAD). The commit adds two lines and changes nothing else.
- `compile.ps1`: a missing draw.io names the `.drawio` sources that need it; the previous PNG is removed before each export; a missing PNG after export fails with the diagram named; comments record why.
- `compile.ps1`: output-path collision guard in the per-workflow loop (see Deviations).
- Spike tags survive the real compiler: 95 `[Spike` occurrences in the docx text against 95 in the section sources.

## Task Commits

1. **Task 1: Diagram end to end (tracer)** - `07735b2` (feat)
2. **Task 2: Make the draw.io step fail clearly** - `dcab69c` (feat)
3. **Orchestrator-requested output-path collision guard** - `3c32e58` (fix)

**Plan metadata:** recorded in the docs commit that follows this summary.

Tracer gate: Task 1's verify was automated-only (mode `end-of-phase`), so it was re-run end to end and passed before Task 2 started.

## Files Created/Modified
- `docs/design/diagrams/learning_loop_overview.drawio` - the one overview diagram (D-04, D-05, D-06), 14 edges
- `docs/design/07_01_how_pieces_fit.md` - figure line after the opening paragraph
- `docs/design/compile.ps1` - draw.io export hardening and the collision guard

## Decisions Made
- Missing draw.io fails the build rather than skipping (reason recorded in a comment above the check).
- Arrow 3.1 runs Release path to GitHub; the Developer element is the destination of 2.3 and carries the dotted sign-off arrow to Quality.
- Two helper arrows beyond the plan's examples: a dotted `run records` provenance arrow from `arena-workflows MCP`, and `installer zip` from GitHub to Installer routed around the right and bottom edges. The optional GitHub-to-Installer arrow is what keeps the Installer from floating unconnected.
- No tests added: compile.ps1 is a documentation build script, so the project's testing rules call for running it and checking its output. The verify blocks and the temporary-file negative checks do that.

## Deviations from Plan

### Orchestrator-requested

**1. [Rule 2 - Security] Output-path collision guard in the per-workflow loop**
- **Found during:** pre-execution review by the orchestrator (automated security review of 01-01's compile.ps1, MEDIUM)
- **Issue:** `$WorkflowOutput = Join-Path $OutDir ($WorkflowFile.BaseName + ".docx")` was compiled with no check, so a workflow file named `Arena_Workflow_Learning_Loop_Design.md` would silently overwrite the main design docx.
- **Fix:** Before compiling each workflow file, its output path is compared (full path, case-insensitive) against the main docx, `combined.md` and every diagram PNG path; a match calls `Write-Error` naming the workflow file and `exit 1`. Workflow docx files still go into `out/` itself. The change is confined to the per-workflow block.
- **Files modified:** docs/design/compile.ps1
- **Verification:** temporary `workflows/Arena_Workflow_Learning_Loop_Design.md` and `workflows/arena_workflow_learning_loop_design.md` each gave `compile exit=1` with the file named in the log and no workflow `Output:` line; both temp files were removed (`workflows/` holds only `TEMPLATE_workflow.md`); a clean run exits 0 and builds `TEMPLATE_workflow.docx`.
- **Committed in:** `3c32e58` (its own commit, separate from the task commits)

---

**Total deviations:** 1 orchestrator-requested (Rule 2, security)
**Impact on plan:** None on the plan's tasks. The guard was kept to the per-workflow block, as asked. The PNG paths sit in `diagrams/png/` with a `.png` extension and cannot collide with a `.docx` in `out/` in practice; they are in the reserved list because the request named the diagram export and the check costs nothing.

## Issues Encountered
- A first attempt at the negative test used `rm -f "$W/$NAME.md"` inside a loop. The harness blocked it as an unresolved-variable removal and nothing ran; the test was redone with literal paths and the temp files were removed afterwards.
- The pre-existing `CLAUDE.md` modification and untracked `.planning/state.json` were never staged.

## Open Items for the Developer (01-06 and 01-08)
- **Placement:** the figure sits in 07_01 as Claude's proposal; confirm it or move it.
- **Overlap:** the figure covers the two servers and the permit file, so it partly duplicates the fenced `text` ASCII sketch that follows it. Keeping, trimming or folding the sketch is the developer's call, not this plan's; the sketch is unchanged.
- **Component and flow prose** comes from the 01-05 and 01-06 sessions, not from this plan.
- The figure's detail (for example `Word` and `Installer` carry no arrows apart from the installer-zip helper, and `Release path` is drawn outside the laptop) is Claude's layout choice and open to the same review.

## Known Stubs
None.

## Threat Flags
None. T-01-07 held: the diagram uses roles and product names only (scan for URLs, GUIDs, item numbers and personal names found none). T-01-08 is mitigated by the stale-PNG removal and the missing-PNG failure.

## User Setup Required
None - no external service configuration required. draw.io desktop is already installed at the default `-DrawioExe` path.

## Next Phase Readiness
- 01-05 can start the component and flow sessions; the diagram's element and arrow names are the vocabulary to describe.
- Every build now depends on draw.io desktop; a machine without it fails with the diagram sources named.

## Self-Check: PASSED

- FOUND: docs/design/diagrams/learning_loop_overview.drawio
- FOUND: docs/design/07_01_how_pieces_fit.md (contains `{#fig:learning-loop-overview}`)
- FOUND: docs/design/compile.ps1 (contains `Remove-Item -LiteralPath $PngPath`)
- FOUND: commit 07735b2
- FOUND: commit dcab69c
- FOUND: commit 3c32e58
- `git status --porcelain` shows nothing under `docs/design/diagrams/png/` or `docs/design/out/`

---
*Phase: 01-design-documentation*
*Completed: 2026-12-04*
