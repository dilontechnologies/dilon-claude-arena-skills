---
phase: "1"
slug: "design-documentation"
status: validated
nyquist_compliant: true
wave_0_complete: true
created: "2026-12-07"
---

# Phase 1 — Validation Strategy

> Per-phase validation contract for feedback sampling during execution. Reconstructed from the plans and SUMMARY files after execution (state B).

Phase 1 changes design text under `docs/design/`, the `compile.ps1` build script and the planning session log. It maps no requirement (`requirements: []` in all eight plans, D-14), so there is no requirement-to-test gap, and no test file was generated. The project's testing rules call for no tests on documentation and build-script work unless asked; the validation here is each task's own automated check.

---

## Test Infrastructure

| Property | Value |
|----------|-------|
| **Framework** | None. Shell, PowerShell and `python -I` stdlib checks run by each task's `<automated>` block |
| **Config file** | `docs/design/compile.ps1` (the build) |
| **Quick run command** | `powershell -NoProfile -ExecutionPolicy Bypass -File docs/design/compile.ps1` |
| **Full suite command** | The quick command, then the tag-parity, cross-reference, identifier and decision guards in the Phase 1 plans |
| **Estimated runtime** | About a minute for the build (not timed) |

The repository's `pytest` suite is not part of this phase. It errors in the active Python because `respx` is not installed; no Python changed in Phase 1.

---

## Sampling Rate

- **After every task commit:** the build, plus the task's own `<automated>` commands
- **After every plan:** the build and the guards listed above
- **Before `/gsd-verify-work`:** the build exits 0, spike-tag parity holds, no dangling cross-reference, no requirement IDs or 20-character identifiers in design text
- **Max feedback latency:** about a minute

---

## Per-Task Verification Map

| Task ID | Plan | Wave | Requirement | Threat Ref | Secure Behavior | Test Type | Automated Command | File Exists | Status |
|---------|------|------|-------------|------------|-----------------|-----------|-------------------|-------------|--------|
| 1-01-01 | 01 | 1 | — | T-01-01, T-01-02 | Workflow template carries no credentials or identifiers | build | `compile.ps1` and template checks | ✅ | ✅ green |
| 1-01-02 | 01 | 1 | — | T-01-01 | A broken workflow file stops the build | build | `compile.ps1` failure-path check | ✅ | ✅ green |
| 1-02-01 | 02 | 1 | — | T-01-03 | Spike tag convention proven on three files | grep/build | tag count and `compile.ps1` | ✅ | ✅ green |
| 1-02-02 | 02 | 1 | — | T-01-03 | Decision wording not silently changed | grep/build | tag and wording checks | ✅ | ✅ green |
| 1-02-03 | 02 | 1 | — | T-01-03 | Decision wording not silently changed | grep/build | tag and wording checks | ✅ | ✅ green |
| 1-03-01 | 03 | 1 | — | T-01-05 | Spike 8 defined and tagged | grep/build | numbering and tag checks, `compile.ps1` | ✅ | ✅ green |
| 1-03-02 | 03 | 1 | — | T-01-04 | Decision wording not silently changed | grep/build | tag and wording checks | ✅ | ✅ green |
| 1-03-03 | 03 | 1 | — | T-01-04 | Decision wording not silently changed | grep/build | tag and wording checks | ✅ | ✅ green |
| 1-04-01 | 04 | 2 | — | T-01-07, T-01-09 | Diagram holds no identifiers; XML parsed with the stdlib | build | diagram, figure and PNG checks | ✅ | ✅ green |
| 1-04-02 | 04 | 2 | — | T-01-06, T-01-08 | A missing draw.io or PNG fails the build clearly | build | failure-path checks | ✅ | ✅ green |
| 1-05-01 | 05 | 3 | — | T-01-10 | Component additions carry no identifiers or names | grep/build | coverage-map and identifier guard | ✅ | ✅ green |
| 1-05-02 | 05 | 3 | — | T-01-10 | Component additions carry no identifiers or names | grep/build | session-log and identifier guard | ✅ | ✅ green |
| 1-06-01 | 06 | 4 | — | T-01-11 | Flow additions carry no identifiers or names | grep/build | coverage-map and build | ✅ | ✅ green |
| 1-06-02 | 06 | 4 | — | T-01-11 | Flow additions carry no identifiers or names | grep/build | session-log and build | ✅ | ✅ green |
| 1-06-03 | 06 | 4 | — | T-01-12 | Diagram XML parsed with the stdlib only | build | diagram hop-label check | ✅ | ✅ green |
| 1-07-01 | 07 | 5 | — | T-01-13 | Gap list quotes only public requirement IDs | grep/build | gap-list, build and identifier guard | ✅ | ✅ green |
| 1-07-02 | 07 | 5 | — | T-01-13 | Additions carry no identifiers or names | grep/build | closing line, build and identifier guard | ✅ | ✅ green |
| 1-08-01 | 08 | 6 | — | T-01-15 | CLAUDE.md committed only when the diff is exactly the D-16 section | build/grep | build, tag survival, D-14/D-15 and D-16 guards | ✅ | ✅ green |
| 1-08-02 | 08 | 6 | — | T-01-14 | Approval recorded only from the developer's own message | grep | approval-line check | ✅ | ✅ green |

*Status: ⬜ pending · ✅ green · ❌ red · ⚠️ flaky*

Provenance: each plan's SUMMARY reports `Self-Check: PASSED`. On 2026-12-07 the build, spike-tag parity (152 in the sources and 152 in the built docx), cross-references, the requirement-ID and identifier guards, and the D-14, D-15 and D-16 checks were re-run on the final tree and passed. The plans' remaining task-level commands were not all re-run for this audit.

---

## Wave 0 Requirements

Existing infrastructure covers all phase requirements.

---

## Manual-Only Verifications

| Behavior | Requirement | Why Manual | Test Instructions |
|----------|-------------|------------|-------------------|
| The design is complete enough to build the environment and run the spikes | none (roadmap criterion 4) | A judgment only the developer can make | Review the built design and the review packet; recorded in `01-DESIGN-SESSIONS.md` under `## Approval` (done 2026-12-07) |
| The overview diagram explains the design | none | Whether a picture explains is a human judgment | Read the exported figure in the built docx; the session log keeps the diagram alignment as pending the developer's review |

---

## Validation Sign-Off

- [x] All tasks have `<automated>` verify or Wave 0 dependencies
- [x] Sampling continuity: no 3 consecutive tasks without automated verify
- [x] Wave 0 covers all MISSING references (none)
- [x] No watch-mode flags
- [x] Feedback latency < 60s for the build
- [x] `nyquist_compliant: true` set in frontmatter

**Approval:** validated 2026-12-07 by the validate-phase audit. The developer's design approval is a separate record in `01-DESIGN-SESSIONS.md`.
