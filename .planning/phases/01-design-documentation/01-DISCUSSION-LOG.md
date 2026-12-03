# Phase 1: Design documentation - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md - this log preserves the alternatives considered.

**Date:** 2026-12-03
**Phase:** 1-Design documentation
**Areas discussed:** Placement and relationship to existing design, Component and flow content, Spike marking, Workflow documents folder, Planning-document edits and phase exit

**Method:** Questions were asked through the `mattpocock-skills:grilling` skill (numbered rounds, recommended answer per question), at the developer's request, not through multiple-choice prompts. The developer also asked that this become the repo-wide rule (recorded in `CLAUDE.md`).

---

## Round 1 (Q1-Q9) - initial proposal

| Q | Proposal | Developer's answer |
|---|----------|--------------------|
| Q1 | New file `07_00_high_level_design.md` taking over the `## Design` heading | Rejected. Clarified later: current documents are the starting point; add within existing sections, new subject gets a new section |
| Q2 | One short paragraph per component, link for the rest, `07_01` unchanged | "No" (clarified later: `07_01` may be expanded, nothing restates) |
| Q3 | Five components plus Claude Desktop and externals as boundary-only | Yes |
| Q4 | Three flows: run, submission, release | Yes, and added the per-workflow documents folder (became Q12) |
| Q5 | One draw.io diagram with numbered flow arrows | Yes |
| Q6 | Inline `[Spike N]` tags plus an end-of-section table | Yes |
| Q7 | Tag only the new overview | "IDK" (reworded as Q13) |
| Q8 | Describe a baseline plus one-line "if the spike says X" flags | Answered with a lifecycle rule: design starts here, is refined as implemented, and is checked against code before release |
| Q9 | Label spikes 5 and 6 deferred, Design B baseline | Unanswered in round 1, re-asked as Q14 |

## Round 2 (Q10-Q15) - after conflicting answers

| Q | Proposal | Developer's answer |
|---|----------|--------------------|
| Q10 | Overview with an entry and link for every existing section | Not answered directly; replaced by the in-place model |
| Q11 | Summarize and link, do not restate | Not answered directly; replaced by "new sections will not restate, they are new information" (Q17) |
| Q12 | Add the workflow-documents folder to Phase 1 as DSGN-07 | Yes |
| Q13 | Tag only the new overview | "There is no new overview. Once we settle a spike decision, we replace the design section." |
| Q14 | Label spikes 5 and 6 deferred, Design B baseline, record the mismatch for Phase 3 | Yes |
| Q15 | `Implemented in: TBD` lines in Phase 1, check recorded against Phase 9 | The check is not a Phase 1 deliverable; it is at the end of the milestone |

## Round 3 (Q16-Q23)

| Q | Proposal | Developer's answer |
|---|----------|--------------------|
| Q16 | Two new subsections at the top of `07_01` | Existing design is the starting point; more additions to come, subsections unknown; wants to review for completeness before moving on |
| Q17 | New text links instead of restating | New sections will not restate; they are new information that refines the design |
| Q18 | Tag spike dependencies in place across all sections | Yes |
| Q19 | Spike-to-decision table in `09_00` | No. Planning pages do not belong in documentation; information to be filled does; keep tracking outside the design documents |
| Q20 | Reword DSGN-01/02, add DSGN-07 | Design documentation should not have those requirements; remove DSGN-01, -02 and -06 |
| Q21 | Record the milestone-end check as DSGN-08 on Phase 12 | "Sure" |
| Q22 | `workflows/` folder, own front matter and docx per workflow | Yes |
| Q23 | Stub with five headings | Yes |

## Round 4 (Q24-Q27)

| Q | Proposal | Developer's answer |
|---|----------|--------------------|
| Q24 | Phase ends with a gap list plus the developer's explicit "complete" | The point of Phase 1 is to make the additions; ending requires the developer's approval after review |
| Q25 | No separate spike map; inline tags are the source | Yes |
| Q26 | Leave existing `09_*` and `10_00` planning pages for now; revisit at the post-spike revision | Yes |
| Q27 | Remove every DSGN item from requirements; carry the work as roadmap tasks and STATE entries | Yes |

## Recap confirmation
Claude recapped the full picture and flagged what was inferred (gap list as an aid, the placement of the candidate additions being open). Developer replied "proceed".

## Claude's Discretion
- Diagram contents and layout, stub wording, order of the spike-tag audit, and where each candidate addition lands.

## Deferred Ideas
- Pre-release design-to-code check at milestone end (Phase 12).
- Moving planning pages out of `docs/design/` (post-spike revision, Phase 3).
- Reconciling spikes 5 and 6 deferral with Phase 3 scope (Phase 3).
- Writing the per-workflow design documents (Phase 5 onward).
