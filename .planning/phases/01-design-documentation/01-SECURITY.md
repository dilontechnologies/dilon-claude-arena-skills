---
phase: "1"
slug: "design-documentation"
status: verified
# threats_open = count of OPEN threats at or above workflow.security_block_on severity (the blocking gate)
threats_open: 0
asvs_level: 1
created: "2026-12-07"
---

# Phase 1 — Security

> Per-phase security contract: threat register, accepted risks, and audit trail. Built from the eight plans' threat models (register authored at plan time) and verified against the final tree.

---

## Trust Boundaries

| Boundary | Description | Data Crossing |
|----------|-------------|---------------|
| developer's answers → committed design text | Interview answers become public text in this repo | Process descriptions, SOP numbers; never Arena content or personal details |
| planning records → design text | Requirement IDs and text must not migrate into the design | Requirement IDs |
| this repo → public GitHub | Design files and `.planning/` are published | Everything committed |
| file names and diagram source → build script | `compile.ps1` passes repo-owned paths to the Dilon compiler and to draw.io | File paths |
| developer → phase exit | Only the developer's own message may close the phase | Approval |
| working tree → commit | `CLAUDE.md` may hold uncommitted edits beyond the D-16 section | One rule section |

---

## Threat Register

Verified at ASVS level 1 (grep depth) on 2026-12-07. Severity threshold for blocking: `high`; no threat in this phase is above `medium`.

| Threat ID | Category | Component | Severity | Disposition | Mitigation | Status |
|-----------|----------|-----------|----------|-------------|------------|--------|
| T-01-01 | Tampering / Elevation of privilege | `Invoke-DilonCompiler` in compile.ps1 | low | mitigate | Paths are passed as separate arguments (`python -W ... $Compiler $InputPath $OutputPath`); no string-built command; no `Invoke-Expression` or `iex` anywhere in the script | closed |
| T-01-02 | Information disclosure | `docs/design/workflows/TEMPLATE_workflow.md` | low | mitigate | Scan for URLs, GUIDs, emails and item-number patterns finds none | closed |
| T-01-03 | Tampering | decision wording in 01_00 to 07_06 and 08_00 | low | mitigate | Insert-only edits; the word-diff review is recorded in the 01-02 SUMMARY (`insert-only: the word diff shows only inserted tags...`) | closed |
| T-01-04 | Tampering | decision wording in 07_07 to 07_16, 09_00 to 11_00 | low | mitigate | Insert-only edits; the word-diff review is recorded in the 01-03 SUMMARY | closed |
| T-01-05 | Tampering | Spike 8 item in `09_00_spikes.md` | low | mitigate | The item is defined once in `09_00_spikes.md` and is named as a review item in the review packet | closed |
| T-01-06 | Elevation of privilege | `-DrawioExe` parameter in compile.ps1 | low | accept | Developer-local build parameter, no remote input; the call keeps separate tokens (`& $DrawioExe -x -f png ... $Diagram.FullName`) | closed (accepted) |
| T-01-07 | Information disclosure | `learning_loop_overview.drawio` | low | mitigate | Scan of the diagram source for URLs, GUIDs, emails and item numbers finds none | closed |
| T-01-08 | Tampering (integrity of build output) | draw.io export in compile.ps1 | low | mitigate | A stale PNG is removed before each export; the build errors when no PNG appears; a missing draw.io errors naming the diagram | closed |
| T-01-09 | Denial of service / Information disclosure | `.drawio` parsed with stdlib `xml.etree.ElementTree` | low | accept | Repo-owned source, not external input; recorded in the accepted-risks log | closed (accepted) |
| T-01-10 | Information disclosure | component additions and the session log | medium | mitigate | Identifier guard (20-character uppercase tokens) finds nothing in the design files or the session log; no URLs outside allowed public domains; no personal names or emails in the added text; the developer reviewed each diff before commit (session entries record the approvals) | closed |
| T-01-11 | Information disclosure | flow additions, the diagram and the session log | medium | mitigate | Same checks as T-01-10, plus the diagram scan (T-01-07) | closed |
| T-01-12 | Denial of service / Information disclosure | `.drawio` parsed with stdlib `xml.etree.ElementTree` (Task 3) | low | accept | Repo-owned source, not external input; recorded in the accepted-risks log | closed (accepted) |
| T-01-13 | Information disclosure | developer-named additions, the gap list and the session log | medium | mitigate | Same checks as T-01-10; the gap list quotes only requirement IDs and short summaries from the public `REQUIREMENTS.md`; no requirement IDs were added to design text | closed |
| T-01-14 | Repudiation | phase approval (01-08 Task 2) | medium | mitigate | The approval line quotes the developer's own message with the date (`Approved by the developer on 2026-12-07: "approve"`) and is committed (7d46f76); the task was `blocking-human` with no auto-select | closed |
| T-01-15 | Tampering | D-16 commit of `CLAUDE.md` | low | mitigate | The commit (9d9fcd6) is exactly 11 inserted lines, the `## Discuss-Phase Questioning` section, and was committed only after the developer confirmed the diff | closed |
| T-01-SC | Tampering | npm/pip/cargo installs | low | accept | No dependency manifest (requirements, package, pyproject, Cargo, lock files) was touched since the phase started | closed (accepted) |

*Status: open · closed · open — below high threshold (non-blocking)*

---

## Accepted Risks Log

| Risk ID | Threat Ref | Rationale | Accepted By | Date |
|---------|------------|-----------|-------------|------|
| AR-01-01 | T-01-06 | `-DrawioExe` is a developer-local build parameter with no remote input | Plan-time disposition in the 01-04 threat model | 2026-12-03 |
| AR-01-02 | T-01-09 | The parsed `.drawio` is repo-owned; Python's bundled expat does not fetch external entities; `defusedxml` would be a new install for a check-only script | Plan-time disposition in the 01-04 threat model | 2026-12-03 |
| AR-01-03 | T-01-12 | Same reasoning as AR-01-02, for the 01-06 diagram check | Plan-time disposition in the 01-06 threat model | 2026-12-03 |
| AR-01-04 | T-01-SC | No packages installed in any Phase 1 plan | Plan-time disposition in all eight threat models | 2026-12-03 |

*Accepted risks do not resurface in future audit runs.*

---

## Audit Notes

- `docs/design/00_meta.md` carries the document author's name in its front matter. It comes from the 2026-12-03 spec-translation commit (862b4f3), before Phase 1's plans ran, and no Phase 1 plan changed it. It is not a Phase 1 threat; it is noted because the repo is public.
- No `## Threat Flags` entry in any SUMMARY reported a new surface.

---

## Security Audit Trail

| Audit Date | Threats Total | Closed | Open | Run By |
|------------|---------------|--------|------|--------|
| 2026-12-07 | 16 | 16 | 0 | orchestrator (secure-phase, grep depth, ASVS level 1; no auditor subagent) |

---

## Sign-Off

- [x] All threats have a disposition (mitigate / accept / transfer)
- [x] Accepted risks documented in Accepted Risks Log
- [x] `threats_open: 0` confirmed
- [x] `status: verified` set in frontmatter

**Approval:** verified 2026-12-07
