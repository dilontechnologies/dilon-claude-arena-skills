---
name: dilon-arena-document-standard-dd-mm
description: Dilon's document standard for Design Meeting Minutes (DD-MM) controlled documents in Arena — minutes of design reviews, engineering reviews and similar design meetings. File name/title convention, revision-numbering scheme (no prototype releases), file-category and change Affected-Items picklist mapping, and narrative classification. Use when creating, naming, or revising a DD-MM-prefixed item/file, or when dilon-arena-eco-creator needs DD-MM's naming/revision/item-connection rules.
---

# Dilon Document Standard — DD-MM (Design Meeting Minutes)

Single source of truth for Dilon's rules on DD-MM-prefixed controlled
documents. `dilon-arena-eco-creator` defers to this skill for DD-MM items
rather than duplicating this guidance.

A DD-MM records a design-related meeting: attendance, the documents
reviewed, the record of discussion, next steps, and action items (for
example a design review, an engineering review, or a review of a proposed
change). The Arena item category is **Design Meeting Minutes**.

## Naming

**File `name`** — no direct Arena API field; set via the uploaded
filename. Convention: `<Item Number> Rev <Revision Number>.<ext>` (e.g.
`DD-MM-00050 Rev 00.pdf`). This MCP server's `create_file`/
`create_file_edition`/`update_file_summary` tools expose no `name`
parameter — Arena populates a file's `name` from the uploaded file's own
filename on a multipart (`storage_method="FILE"`) upload. Rename a local
temp copy of the source file to this convention *before* calling
`create_file`/`create_file_edition` — there's no way to set `name` after
the fact. Resolve `<Revision Number>` per the Revision section below.

**File `title`** — stays descriptive, never carries the revision.
Convention: `<Item Number> <Item Name>` (e.g. `DD-MM-00050 NAV 2 Probe
Auto-Wake Fix NTF Review Meeting Minutes`), no revision number in it ever,
even though `name` above does carry one.

**Legacy files do not follow this.** DD-MM-00048's files are named
`DD-MM-00048 Rev00 NAV2 VFD Updates Design Freeze Review Meeting
Minutes.<ext>`, with "Rev00" in both the file *name* and the file *title*,
and have no file category. Do not copy a legacy file's name when creating a
new file or edition; follow this section.

## Revision

Standard baseline/production scheme, **no prototype releases** (decided by
the user, 2026-11-30). Applies to `add_items_to_change`'s and
`update_change_affected_item`'s `new_revision_number` parameter — this is
the literal string Arena stores as the item's revision.

- **Baseline / production revision**: two-digit numeric, `"00"`, `"01"`,
  `"02"`, ... incrementing by one on each production release. A
  never-released item's baseline is `"00"`.
- **No Prototype Release**: a DD-MM goes straight from Unreleased to
  RELEASED. Do not use a `"<next>-<letter>"` revision for a DD-MM, and do
  not propose a Prototype Release target phase for one.

**Always pass `new_revision_number` explicitly**, for every transition,
same as every other type.

No reissue-as-new-item exception is known for DD-MM (unlike PL/RE).

## Expected file formats

Default: **docx** (non-primary) + **pdf** (primary). Confirmed against
`DD-MM-00048`'s released files and stated by the user (2026-11-30).
`dilon-arena-eco-creator`'s step 8 iterates whichever formats and primary
designation this section lists.

## Item connections

- **Arena item category**: "Design Meeting Minutes".
- **File category**: "Meeting Minutes" (`File\Document File\Meeting
  Minutes`; `list_file_categories`, match by name — never hardcode the
  GUID). Chosen by the user (2026-11-30). The category exists in Arena
  (created 2026-06-03) but `DD-MM-00048`'s files are uncategorized, so set
  it explicitly on every new file and edition; do not inherit a legacy
  DD-MM file's category.
- **Change Affected-Items picklist value**: `"Other Document(s)"` (the
  multiselect picklist attribute on the change category,
  `list_change_category_attributes` — wrap it in a single-element array,
  `["Other Document(s)"]`, since this attribute is `multiSelect: true`).
  The picklist has no meeting-minutes option; `ECO-000273`, which released
  `DD-MM-00048` (together with test reports and plans), listed it among its
  values. Not separately confirmed by the user — see Known gaps.
- **Suggested connections** (`create_item_reference` targets): not yet
  defined — see Known gaps.

## Usage / update triggers

DD-MM documents are **narrative** — compile from Dilon markdown with
`dilon-document-compiler`, not `dilon-document-form-compiler`. (Confirmed
by the user, 2026-11-30.)

No special reissue trigger is known: every change to a DD-MM item follows
the standard revision-bump behavior above.

## Known gaps

- **OPEN QUESTION: Affected-Items value.** `"Other Document(s)"` rests on
  one precedent ECO (ECO-000273) rather than on a statement from the user.
  A dedicated "Design Meeting Minutes" option would need an Arena admin to
  add it to the picklist.
- **OPEN QUESTION: suggested item connections** (what a DD-MM should link
  to via `create_item_reference`, e.g. the documents it reviews) — not
  defined.
- **OPEN QUESTION: approvers on the signature page.** Whether a DD-MM
  signature page lists the meeting's attendees, the department head, or
  Quality/Regulatory reviewers is not defined by this standard, and it
  depends on the compiled template.
- Only `DD-MM-00048` was inspected for the legacy naming and file formats;
  the other 48 DD-MM items were not sampled for their files.
- Doesn't cover file *content* editing (markup, corrections, check-out/
  check-in) — only naming and revision-numbering.
