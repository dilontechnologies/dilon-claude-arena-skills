### Workflow File Format {#sec:workflow-file-format}

```yaml
kind: workflow
id: floor-nc-report                   # the workflow's name; unique on a laptop
uuid: <created by code at Define>     # identity; never changes (below)
description: >-                       # one line, matched on meaning
  Open a nonconformance report for a failed part or lot on the floor.
triggers:                             # example phrasings, not exact strings
  - "file an NCR"
  - "this part failed inspection"
not_for:                              # look-alike requests this isn't for
  - "supplier corrective action (use scar-request)"
version: 3                            # workflow revision; bumps on every change
trust: local                          # informational; location decides (below)
base: null                            # <id>@<shipped version> when refining a shipped workflow
origin: authored                      # authored | refined | imported | sop-review
author: <name>
requires_server: ">=X.Y"              # minimum arena-workflows server version
sops:                                 # one pinned revision per SOP
  SOP-00004: {validated_rev: "26", out_of_scope_clauses: ["7.*"]}
  SOP-00012: {validated_rev: "08"}
read_tools: [search_items, get_item, get_item_revisions]   # workflow-level
outcome:                              # always an Arena state (§6.1)
  object: quality_process             # change | quality_process | item | file
  from_step: open-ncr                 # step that creates or identifies it
  target_states: ["Closed"]
documents:
  - id: ncr-report
    item: new                         # new | <existing item number>
    source: template                  # new | existing | template
    compile: form                     # narrative | form | none
    file_category: "Form"             # defined per workflow
    associations: ["Other Document(s)"]  # Affected-Items picklist; per document
    sections:
      - id: description
        required: true
        from_steps: [identify-part]
        populate: |
          What failed, how it was found, quantity affected.
steps:
  - id: identify-part
    sop_refs: []                      # explicit: no SOP behind this step
    write_tools: []
    done_when: {inputs: [part-number, lot]}
    guidance: |
      Ask which part number and lot. Look it up; confirm the effective rev.
  - id: open-ncr
    sop_refs:
      - sop: SOP-00012
        clauses: [{id: "6.1", heading: "Open the NCR"}]
      - sop: SOP-00004
        clauses: [{id: "5.2", heading: "Change classification"}]
      - {practice: "FO verification record, 2026-08", evidence: "FILE-000123"}
    write_tools: [create_quality_process]
    done_when: {writes: [create_quality_process], confirmations: [approve-ncr-title]}
    documents: [ncr-report]
    guidance: |
      ...
changelog:
  - {version: 3, from_run: <run id>, summary: "..."}
```

**`done_when`** lists what must be true before the run may leave a step, in
up to four kinds of item: `inputs` (named values the step must have recorded),
`confirmations` (user approvals the step requires), `writes` (Arena writes
that must have been made, checked against the call log) and `arena_state` (a
check code makes by reading Arena). The required sections of the step's
documents count too, without being declared. The exact syntax is the
builder's; what the items mean is in [](#sec:run). *(DECIDED, pending [Spike 4].)*

Clause references carry the clause **number and heading text**, so a later
SOP revision that renumbers clauses can be detected ([](#sec:sop-review)). *(Claude's
call; pending [Spike 2], [](#sec:spikes).)*

Rules enforced by the validator:

- Unique step IDs; every `sop_refs` SOP entry names an SOP in `sops:`;
  every SOP in `sops:` is referenced by at least one step.
- `sop_refs` is explicit on every step; `[]` is allowed. A step may cite a
  **practice** reference (rule learned from Arena records, not an SOP
  clause) with an evidence item or file.
- `done_when` is explicit on every step; `[]` is allowed and means the step
  advances on Claude's request alone. Every `writes` item names one of the
  step's `write_tools`. Only a step marked `optional: true` can be skipped
  ([](#sec:run)).
- Read tools are allowed workflow-level (`read_tools`); write tools per
  step (`write_tools`).
- At least one step has a write tool, and `outcome` names an Arena object
  ([](#sec:workflow-scope): a read-only request isn't a workflow).
- **Banned below `shipped`:** `force_approve_change`, `force_reject_change`
  and every `delete_*` tool. A `local` file listing one is rejected,
  **except** that a refinement (`base` set) may keep a banned tool the
  shipped base already lists in the same step, and may not add any other.
  *(Claude's call: otherwise the shipped canceler could never be refined,
  imported or submitted.)*
- Every `documents[].id` used by a step is defined; every section's
  `from_steps` names earlier steps.
- **Identity.** `uuid` is created by code at Define, never by Claude, and
  never changes. A refinement inherits the `uuid` of its base, and a workflow
  keeps its `uuid` through submission and release. `id` is the workflow's
  name: people may choose the same one independently, and the developer may
  change it at a workflow's first release to avoid a clash. Every rule that must tell whether two
  files are the same workflow, such as the archive rule in
  [](#sec:updates), compares `uuid`, not `id`. *(DECIDED.)*
- A `local` file may reuse a shipped `id` only as a refinement: it must carry
  `base` equal to the installed shipped version and the `uuid` of that shipped
  file. The same `id` with a different `uuid` is a name clash, and how the
  server resolves it is left to the builder ([](#sec:left-to-builder)).
- **Trust comes from where the file is loaded, not its `trust:` field.**
  A file in `shipped\` whose hash doesn't match the release `manifest.json`
  is **not loaded at all**, and the user is told to re-run Update (it is
  corrupt or altered). A `trust:` field that disagrees with where the file is
  loaded (for example `trust: shipped` in `local\`) is a validation error.

Warnings (don't block):

- A step's guidance or a document entry names a specific item number
  (workflows take items as input, [](#sec:workflow-scope)). SOP numbers in `sops:` and
  `sop_refs` are exempt.
- Triggers overlap another workflow's.
- `file_category` differs from what other workflows use for the same item
  prefix.
- `base` is older than the installed shipped version.
