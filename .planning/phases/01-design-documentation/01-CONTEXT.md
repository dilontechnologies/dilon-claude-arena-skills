# Phase 1: Design documentation - Context

**Gathered:** 2026-12-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Extend the existing design documents in `docs/design/` with additions the developer names as the phase proceeds. The current folder is the starting point and stays valid. Additions go into the sections where they fit; a new subject gets a new section. Nothing new restates existing content. There is **no** new overview or high-level-design file.

The phase also: (a) tags every spike-dependent decision in the design with `[Spike N]` in place, and (b) adds a `workflows/` subfolder of per-workflow design documents with compile support.

The phase ends only when the developer reviews the design for completeness and explicitly approves. The additions are not enumerated in advance, so the phase is defined by that exit, not by a fixed list of sections.

This supersedes the ROADMAP.md Phase 1 goal and success criteria 1 and 2 (they describe a new high-level design section). Those are rewritten as part of the queued planning-document edits (D-14).

</domain>

<decisions>
## Implementation Decisions

### How the phase works
- **D-01:** The current `docs/design/` is the starting point. Expand within the existing sections; add a new section only for a new subject. No new overview file, no restating, every addition carries new information.
- **D-02:** Additions are made in working sessions: the developer names a subject, Claude interviews them with the `mattpocock-skills:grilling` skill and drafts the section, the developer reviews it. The set of subsections is deliberately open.
- **D-03:** Exit gate is the developer's explicit approval after their own completeness review. Claude may supply a gap list (remaining v1 requirements checked against the design, showing any with no design section) as an input to that review. It is an aid, not a gate. (Inferred from "proceed" on the recap; developer may drop it.)

### First candidate additions (placement open)
- **D-04:** Components to describe: Arena MCP, `arena-workflows` MCP, behavior skill and plugin, installer, release path. Claude Desktop and the external systems (Arena REST, GitHub, Word, Outlook, the developer and Quality) appear as boundary-only elements, without their own component descriptions.
- **D-05:** Data flows to show: (1) a run, user to skill to `arena-workflows` to permit file to Arena MCP to Arena; (2) a submission, run records to zip to Outlook draft to developer; (3) a release, developer to GitHub to update check and apply on the laptop.
- **D-06:** One draw.io diagram (`docs/design/diagrams/*.drawio`, exported to PNG by `compile.ps1`) shows components, boundaries and the three flows as numbered, labelled arrows. No per-flow diagrams. Where D-04 to D-06 land in the existing sections is not decided; treat them as the first candidate additions. draw.io desktop at `C:\Program Files\draw.io\draw.io.exe` is unverified; check at planning time.

### Spike tagging
- **D-07:** Tag every spike-dependent decision in place, across all design sections, as `[Spike N]`, in the existing status-tag style (`DECIDED`, `Claude's call`, `[DEFERRED: ...]`). The inline tags are the single source of truth: no spike-to-decision map or table is kept in `docs/design/` or elsewhere, and a lookup is a search for the tag. Only 4 spike mentions exist in sections 01 to 08 today, so this needs an audit of every section.
- **D-08:** When a spike is settled, the tagged design text is replaced (this is the DSGN-04 behavior in Phase 3).
- **D-09:** Spikes 5 and 6 are labeled "deferred (developer's decision 2026-12-03)", matching `09_00_spikes.md`. Design B (the installer delivers the servers) is the baseline. The mismatch with ROADMAP.md and STATE.md, which still list 5 and 6 as blocking Phase 3 and needing the org Owner, is recorded for Phase 3. The roadmap is not edited for this in Phase 1.
- **D-10:** The planning-style pages already in `docs/design/` (`09_00_spikes.md`, `09_01_plugin_install_test_plan.md`, `09_02_decisions_and_open_facts.md`, `10_00_risks.md`) stay as part of the starting point. Revisit them at the post-spike revision (DSGN-04 work in Phase 3). Moving them now would shift numbering that mirrors the original spec and break cross-links.

### Workflow documents (new capability, accepted into Phase 1)
- **D-11:** A `docs/design/workflows/` folder holds one markdown file per Dilon workflow, each with its own Dilon front matter (own signature page and revision history). `compile.ps1` keeps building the main design docx from the top-level `.md` files as today, then also builds one docx per workflow file into `out/`. `compile.ps1` already collects only top-level `.md` files non-recursively, so the subfolder does not leak into the main document.
- **D-12:** The stub template has front matter plus five headings: Purpose, SOP clauses traced, Steps, Write tools used, Spike dependencies. The headings mirror what `docs/design/07_02_workflow_file_format.md` requires. The stub is a template only.
- **D-13:** The actual workflow design documents are written from Phase 5 onward, as each workflow is built. Phase 1 delivers the folder, the stub and the compile support only.

### Planning-document edits (queued, separate commit after this context)
- **D-14:** Remove every DSGN item (DSGN-01 to DSGN-08) from REQUIREMENTS.md. Design documentation is a planning tool, not a project requirement. The work moves into ROADMAP.md goals and criteria (Phase 1 carries the in-place expansion, tagging and workflows folder; Phase 3 carries the post-spike revision) and into STATE.md. The v1 count drops below 103, and Phase 1 maps to success criteria only. Whether GSD planning and verification tools tolerate a phase with no requirements is unverified; test it at planning. Roadmap and state changes go through `gsd_run query` handlers, not direct edits to STATE.md or ROADMAP.md.
- **D-15:** The pre-release design-to-code check (every design statement references actual code) is a Phase 12 item at milestone end, recorded as a roadmap task, not a requirement. Phase 1 adds no `Implemented in:` placeholder lines.

### Repo-wide process rule
- **D-16:** Every `/gsd-discuss-phase` run in this repo asks its questions through the grilling skill instead of default `AskUserQuestion` turns, except with `--auto`. Recorded in the project `CLAUDE.md` under "Discuss-Phase Questioning" (edit made this session, not yet committed).

### Claude's Discretion
- Exact contents and layout of the draw.io diagram.
- Exact wording of the stub template and the order in which existing sections are audited for spike tags.
- Which existing section each candidate addition (D-04 to D-06) lands in, subject to the developer's review.

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Design source (the documents being extended)
- `docs/design/00_meta.md` - Dilon front matter for the combined document
- `docs/design/07_01_how_pieces_fit.md` - two-server boundary, permit file contract, Arena MCP changes; already deep, covers two of the five components
- `docs/design/07_02_workflow_file_format.md` - workflow file requirements the stub headings mirror (D-12)
- `docs/design/07_05_entry_points.md` - skill and entry points
- `docs/design/07_12_updates.md` - update and release path
- `docs/design/07_14_what_ships.md` - installer and what ships (Design B baseline)
- `docs/design/09_00_spikes.md` - the eight spikes, with 5 and 6 marked deferred
- `docs/design/09_01_plugin_install_test_plan.md` - Design A, A' and B decision table
- `docs/design/09_02_decisions_and_open_facts.md` - decided-pending-spike items and open facts
- `docs/design/10_00_risks.md`, `docs/design/11_00_deferred.md` - risks and deferred items
- `docs/design/*.md` (all 29 section files) - all in scope for the spike-tag audit (D-07)

### Build tooling
- `docs/design/compile.ps1` - builds the combined docx, exports draw.io to PNG, non-recursive top-level collection; to be extended for `workflows/` (D-11)

### Planning
- `.planning/ROADMAP.md` - Phase 1 section, including the wording to rewrite; Phase 3 and Phase 12 tasks to extend
- `.planning/REQUIREMENTS.md` - DSGN-01 to DSGN-08 to remove (D-14)
- `.planning/STATE.md` - blockers, including the spikes 5 and 6 mismatch (D-09)
- `.planning/PROJECT.md` - core value and constraints
- `CLAUDE.md` - project guide, including the new "Discuss-Phase Questioning" section (D-16)
- `.claude/branching-strategy.md` - branch model (`DEV/<name>/<description>` PR'd against the current `REL/v*.*.*` branch)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `docs/design/compile.ps1`: already handles name-order combination, draw.io to PNG export and the Dilon document compiler; extend it for per-workflow docx output.
- `dilon-tools:dilon-document-writer` and `dilon-tools:dilon-document-compiler` skills: author and compile Dilon-formatted markdown; the workflow stub should follow the same front matter.
- Existing status-tag convention in the design text: `(DECIDED)`, `*(Claude's call.)*`, `[DEFERRED: ...]`; the `[Spike N]` tag extends it.

### Established Patterns
- Section files are `NN_NN_<topic>.md`, numbering mirrors the original spec; new subjects take a new section file in that scheme.
- `docs/design/out/` is gitignored: built docx and `combined.md` are not committed, only sources.
- `docs/design/diagrams/` holds only `.gitkeep` and an empty `png/`; no draw.io source exists yet.

### Integration Points
- New workflow documents compile independently of the main design document (D-11).
- Spike tags are read directly by Phase 3 (SPK-01 to SPK-08, DSGN-04 work).

</code_context>

<specifics>
## Specific Ideas

- "What is currently in the design folder is the starting point. I want to continue on that with more additions. I do not know what subsections will be added, I just know I will want to review it for completeness before we move on."
- "Once we settle a spike decision, we replace the design section."
- Design documentation should not carry planning pages or requirements; "information to be filled does belong" in the design, but tracking stays outside it.

</specifics>

<deferred>
## Deferred Ideas

- Pre-release design-to-code check at milestone end (D-15): Phase 12.
- Moving the planning-style pages out of `docs/design/`: revisit at the post-spike revision in Phase 3.
- Reconciling the spikes 5 and 6 deferral with the Phase 3 roadmap scope: Phase 3.
- Writing the actual per-workflow design documents: Phase 5 onward.

</deferred>

---

*Phase: 1-Design documentation*
*Context gathered: 2026-12-03*
