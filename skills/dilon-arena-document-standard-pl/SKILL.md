---
name: dilon-arena-document-standard-pl
description: Dilon's document standard for PL-prefixed controlled documents in Arena, which cover two kinds of plan — Test Plans (never prototype-released; reissued as a new item once a completed report exists) and Software Plans (standard revision scheme, prototype releases allowed, no reissue rule). Covers file name/title convention, revision-numbering scheme, file-category and change Affected-Items picklist mapping, and narrative-vs-form classification. Use when creating, naming, or revising a PL-prefixed item/file, or when dilon-arena-eco-creator needs PL's naming/revision/item-connection rules.
---

# Dilon Document Standard — PL (Test Plan and Software Plan)

Single source of truth for Dilon's rules on PL-prefixed controlled
documents. `dilon-arena-eco-creator` defers to this skill for PL items
rather than duplicating this guidance.

## Two kinds of PL — identify which one first

The `PL-` prefix and the "Plan" Arena item category are shared by two
different kinds of document, and several rules below apply to only one of
them. Decide which kind the item is **before** applying any rule in this
skill:

- **Test Plan** — a plan that is *executed* against a process or part
  (process-qualification, fixture, or other test plans, e.g.
  `PL-00004`). It has an associated Test Report (RE) once run.
- **Software Plan** — the project's software development plan (e.g.
  `PL-00027`, "Navigator 3.0 Software Plan"). It is never run against a
  process, so no test report is ever completed against it.

**How to tell:** the Arena item `name` — "Software Plan" in the name means
Software Plan. Anything else that is a plan to be executed is a Test Plan.
If the name doesn't settle it, ask the user rather than defaulting to
either kind.

| Rule | Test Plan | Software Plan |
|---|---|---|
| Prototype Release revision (`"00-A"`) | **Never** — production numeric only | Allowed — standard scheme |
| Reissue as new `<root>-<NN>` item once a completed report exists | **Applies** | **Does not apply** (no report exists to protect) |
| Change Affected-Items picklist value | `"Test Plan (TP)"` | `"Other Document(s)"` (unconfirmed — see Known gaps) |
| File category | "Plan" | "Plan" |
| Naming, file formats, narrative compile | Same for both | Same for both |
| Suggested connections | WI and qualified item (below) | None defined — ask the user |

Sections below say "Test Plan" or "Software Plan" wherever a rule belongs
to one kind; text that says only "PL" applies to both.

## Naming

**File `name`** — no direct Arena API field; set via the uploaded
filename. Convention: `<Item Number> Rev <Revision Number>.<ext>` (e.g.
`PL-00004 Rev 01.docx`) for a normal revision, or, once the reissue
exception below applies, the new item's own number in the same pattern
(e.g. `PL-00004-01 Rev 00.docx`). This MCP server's `create_file`/
`create_file_edition`/`update_file_summary` tools expose no `name`
parameter — Arena populates a file's `name` from the uploaded file's own
filename on a multipart (`storage_method="FILE"`) upload. Rename a local
temp copy of the source file to this convention *before* calling
`create_file`/`create_file_edition` — there's no way to set `name` after
the fact.

**File `title`** — stays descriptive, never carries the revision.
Convention: `<Item Number> <Item Name>`, no revision number in it ever.

## Revision

Baseline/prototype/production revision-numbering scheme, with two
**Test Plan-only** exceptions: Test Plans never use the prototype step
(below), and once a completed report already exists against a Test Plan,
the Usage section's reissue exception replaces revision-bumping with a new
item. A **Software Plan follows the scheme below in full, prototype step
included, with neither exception.**

- **Baseline / production revision**: two-digit numeric, `"00"`, `"01"`,
  `"02"`, ... incrementing by one on each production release. A
  never-released item's first production release is `"00"`.
- **Prototype Release ahead of the next production release**: revision is
  `"<next-numeric>-<letter>"`. E.g. never-released item, first prototype
  iteration: `"00-A"`, second: `"00-B"`. Item currently released at
  `"01"`: first prototype iteration ahead of its next release is
  `"02-A"`, second is `"02-B"`.
- **Promotion to actual production release**: the revision condenses back
  down to the plain numeric (`"02"`); the document's revision-history table
  gets one consolidated row for it, not one per prototype iteration.

**A Test Plan never uses the prototype-release step above — it skips
straight to a plain production numeric revision, even for its very first
release.** A test/process-qualification plan has to actually be run
against a process, and Dilon doesn't run a PQ against a prototype-in-
progress plan revision — a Test Plan only exists in a state that's fit to
execute, which means production. So a Test Plan's first release is `"00"`,
its next is `"01"`, and so on; the `"<numeric>-<letter>"` prototype form
documented above never applies to it, unlike FO/WI/FTP where a prototype
iteration ahead of the next production release is normal. This is a
kind-level exception to the shared base scheme, not something to infer
per-item — treat every Test Plan revision as the "Baseline / production
revision" bullet above, never the "Prototype Release" bullet.

**A Software Plan is not subject to that exception** (confirmed by the
owner 2026-11-04). It is never executed against a process, so nothing
requires it to be production-ready before release; it may be released
under a prototype revision (`"00-A"`, `"02-A"`, ...) and promoted to a
plain numeric exactly as FO/WI/FTP are. Whether a given Software Plan
release is a prototype or a full release is decided by the change's target
lifecycle phase, like any other type (a full release takes a plain numeric
such as `"01"`; a Prototype Release takes `"<next>-<letter>"`).

**Always pass `new_revision_number` explicitly**, for every transition
this scheme still applies to.

Empirical confirmation of this base scheme against real, non-dry-run Arena
writes was done via FO-prefixed items — see
`dilon-arena-document-standard-fo`'s requirements doc for the full
verification record; it applies identically to a Software Plan, and to a
Test Plan up until the reissue exception fires and subject to the
never-a-prototype exception just above.

## Expected file formats

Default: **docx** (non-primary) + **pdf** (primary) — same default every
`dilon-arena-document-standard-<type>` skill in this repo states, no
known exception for this type specifically, including for the new item
created under the reissue exception above (it gets its own fresh docx+pdf
pair, same as any other new item). `dilon-arena-eco-creator`'s step 8
iterates whichever formats and primary designation this section lists
rather than assuming docx+pdf on its own; if this type is ever confirmed
to need a different set, update this section — that skill's step 8 loop
stays generic. See `dilon-arena-document-standard-fo`'s requirements doc
for the one confirmed data point behind this default (`FO-00004`'s
pdf/docx pair).

## Item connections

- **File category**: "Plan" for both kinds (`list_file_categories`, match
  by name — never hardcode the GUID). The Software Plan *item* `PL-00027`
  is in Arena's "Plan" item category (read 2026-11-04); its legacy files
  predate this standard and are `-uncategorized-`, so a new edition should
  be given the "Plan" file category via `update_file_summary`.
- **Change Affected-Items picklist value** (the multiselect picklist
  attribute on the change category, `list_change_category_attributes` —
  wrap it in a single-element array, since this attribute is
  `multiSelect: true`):
  - **Test Plan**: `"Test Plan (TP)"`, e.g. `["Test Plan (TP)"]`.
  - **Software Plan**: `"Other Document(s)"`, e.g. `["Other Document(s)"]`.
    **Unconfirmed** — a Software Plan is not a Test Plan, and "Other
    Document(s)" is what the other DD-SO/DD-DI development documents use,
    but no Software Plan has been released with it yet. Resolve live
    against `possibleValues` and confirm with the user at the pre-submit
    checklist.

## Suggested connections

**Test Plan only.** A Software Plan has no suggested connections defined —
ask the user which items, if any, to link.

Via `create_item_reference` (`dilon-arena-eco-creator` step 8b) — check
`get_item_references` first and skip a target that's already linked
(queryable from either side). Separate from the reissue exception's own
supersedes link below, which only fires on reissue — these connections
apply to every Test Plan, reissued or not:
- The Work Instruction (WI) whose process/output this plan qualifies.
- The thing being qualified:
  - **Standard plan**: the part/subassembly item being qualified.
  - **Fixture plan** (a plan for an individual fixture, not the
    production part/assembly itself): the fixture's own item number,
    *and* the assembly the fixture is used to test — both in addition to
    the WI above.

## Usage / update triggers

PL documents (both kinds) are **narrative** documents despite being a
"Plan" — compile with `dilon-document-compiler`, not
`dilon-document-form-compiler`. Check the markdown body for form markers
rather than assuming by doc-number prefix if this is ever in doubt.

**Software Plan: no reissue exception.** A Software Plan is revised with
the standard revision bump (or a prototype iteration, per the Revision
section) every time. Skip the steps below, including the
`get_item_references` check and the "does a completed report exist?"
question — no report is ever run against a Software Plan.

**Test Plan exception to the standard revision-bump behavior above: once a
completed report already exists against this plan, a further change
becomes a new item, not a revision.** Dilon wants a plan's and report's
history to stay pure once real testing has happened against it — a
revision bump on the same item would let a tested/completed record's
content change in place. Everything from here through step 4 is
Test Plan-only.

Note: consolidating a legacy PL+RE pair's *local markdown source* into one
combined document — appending the RE's **empty, unfilled form** to the end
of the PL's markdown, matching the newer no-separate-RE-item authoring
pattern — is a documentation-formatting change, not an Arena change, and
does not by itself cancel, delete, or withdraw the RE item in Arena. This
only applies to an as-yet-blank RE form; one with real recorded results
stays its own released item, untouched. See
`dilon-arena-document-standard-re`'s "Markdown-source consolidation is not
an Arena action" section.

1. **Does the exception apply?** Check whether a completed report already
   exists for this plan: `get_item_references(plan_item_guid)`, filter
   results to items whose category is Report, and check each linked
   report's lifecycle phase/revision status. Working assumption for
   "completed": `RELEASED` lifecycle phase / `EFFECTIVE` revision status —
   **not yet confirmed with the user**, see Known gaps. Pre-existing PL/RE
   items may have **no** Item References at all (nothing backfilled) — the
   first time this check applies to a given plan, ask the user directly
   whether a completed report exists rather than trusting an empty query
   result; only rely on the query once step 4 below has started creating
   the links for that plan.
   - If no completed report exists: the exception doesn't apply — follow
     the standard revision-bump behavior above.
   - If a completed report exists: continue below instead of bumping the
     revision.
2. **Compute the new item number.** Find the root number: this item's own
   number, with any existing `-NN` suffix stripped (e.g. re-revising
   `PL-00004-01` roots to `PL-00004`, not `PL-00004-01`). Find the next
   `NN`: `search_items(number="<root>-*")`, take the highest existing
   suffix, add 1, zero-padded to 2 digits (`"01"`, `"02"`, ...); if none
   exist yet, `NN = "01"`. New number: `<root>-<NN>` (e.g. `PL-00004-01`).
   The suffix counter is independent per root number.
3. **Create the new item.** Category stays "Plan" (no new Arena item
   category needed or should be created). Use Arena's "Basic Item Number"
   format (`list_item_number_formats`, match name exactly), not the
   default "Document" format — the Document format's auto-sequence field
   silently ignores a manually-set value; "Basic Item Number"'s single
   `FREE_TEXT` field accepts the computed number from step 2 directly.
   Resolve any `required: true` custom attributes on the Plan category
   live (`list_item_category_attributes`) — don't assume a fixed field
   list; this has been observed to differ between sandbox and production
   workspaces. `create_item(name=<same descriptive name convention as the
   original item>, category_guid=<Plan category guid>,
   number_format_guid=<Basic Item Number format guid>,
   number_format_fields=[{"guid": <its one field's guid>, "value": "<computed
   number>"}], additional_attributes=[<required attributes resolved
   above>])`. This is a new item, not a revision — add it to the change via
   `add_items_to_change`'s new-item path (no prior working-revision GUID
   needed), then attach its docx/pdf content following
   `dilon-arena-eco-creator` step 8's "new item/document" branch; the new
   item's own file `name`/`title`/revision string still follow this
   skill's Naming/Revision sections above, starting fresh as a brand-new
   item, independent of the `-NN` item-numbering.
4. **Link for traceability.** Arena's own revision history won't show any
   relationship between e.g. `PL-00004` and `PL-00004-01` — they're
   different items now. Always create
   `create_item_reference(from_item_guid=<new item's guid>,
   to_item_guid=<the item it supersedes>)`, regardless of whether this
   plan or its report is being reissued. These links are immediate and
   unconditional — visible in Arena the instant they're created, not gated
   on the carrying ECO's approval, and not removed if that ECO is later
   canceled.

## Known gaps

- **Software Plan, unconfirmed**: the `"Other Document(s)"` Affected-Items
  value (see Item connections); whether any suggested item connections
  should exist; whether Dilon wants a Software Plan's new files given the
  "Plan" file category (assumed yes, matching Test Plans). Not tested
  end-to-end: no Software Plan has been released under this standard yet
  (`PL-00027` Rev 01 will be the first).
- **Kind detection is by item name** ("Software Plan" in the name). A
  second non-test plan kind (or a Software Plan not named that way) would
  need this skill updated.
- **Unconfirmed with the user**: the "completed" definition in step 1
  above (`RELEASED`/`EFFECTIVE` assumed).
- **Unconfirmed**: whether the `-NN` suffix needs to grow past 2 digits
  (zero-padding width beyond `"99"` reissues isn't specified anywhere).
- **Not yet tested end-to-end** inside `dilon-arena-eco-creator`'s actual
  step 8 attach flow on a real PL pair with a real report — only the
  underlying item-creation/numbering-override and item-reference mechanics
  were confirmed standalone, against disposable test items in the sandbox
  workspace.
- No backfill plan for existing released PL/RE pairs that predate this
  rule, beyond "ask the user the first time" (step 1 above).
- **Untested** (inherited from the base revision scheme, applies before
  any completed report exists against a plan): whether omitting
  `new_revision_number` on a production release that follows a run of
  prototype iterations correctly auto-assigns the matching plain numeric.
  Always pass the value explicitly.
- Naming for the new item: same descriptive name convention as the
  original item — not yet tested whether Dilon wants any indication in the
  item `name` itself that this is a reissue, as opposed to relying solely
  on the number suffix and the traceability reference.
