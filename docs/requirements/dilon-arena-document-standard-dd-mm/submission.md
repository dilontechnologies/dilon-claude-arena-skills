# New document-standard skill: dilon-arena-document-standard-dd-mm

Submitted for review and inclusion in the main repo.

## SKILL.md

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


## core.md

# `dilon-arena-document-standard-dd-mm` — requirements notes

Source of truth for current behavior:
`skills/dilon-arena-document-standard-dd-mm/SKILL.md`. Defined 2026-11-30 via
`dilon-arena-document-standard-definer`, triggered while preparing the ECO
for the Nav 2.0 Probe auto-wake fix: the ECO releases the minutes of the
NTF review meeting (held 2026-11-20) and no DD-MM standard existed. See
`../dilon-arena-document-standard-fo/core.md` for the shared naming/revision
scheme's empirical verification record.

## Purpose

Answer, for a DD-MM (Design Meeting Minutes) controlled document: what goes
in its file `name`/`title`, what revision string Arena needs, which file
category and Affected-Items picklist value it maps to, and how it's
compiled.

## Resolved (stated by the user, 2026-11-30)

- Naming follows the standard `<Item Number> Rev <Revision Number>.<ext>` /
  `<Item Number> <Item Name>` convention, even though `DD-MM-00048` differs.
- Revision follows the standard numeric scheme with **no prototype
  releases**.
- Expected formats are docx (non-primary) + pdf (primary).
- File category is "Meeting Minutes".
- DD-MM is a narrative document (compiled with `dilon-document-compiler`).

## Resolved (from Arena evidence, 2026-11-30)

Queried live (read-only) against workspace 899750283. 49 `DD-MM-*` items
exist (`DD-MM-00001` to `DD-MM-00049`); all inspected have Arena item
category "Design Meeting Minutes".

- **Affected-Items value "Other Document(s)"**: `ECO-000273` (released
  `DD-MM-00048` alongside DD-VVR reports and PL/RE items) listed
  `["Test Report (TR)", "Test Plan (TP)", "Other Document(s)"]`. The ECO
  "Affected Items" picklist has 17 options, none for meeting minutes.
- **"Meeting Minutes" file category exists** (`File\Document File\Meeting
  Minutes`, created 2026-06-03 by Matt Morales). It is not used by
  `DD-MM-00048`.
- **Revisions are plain numeric** on the released items seen: `"00"`.
  Several items are Unreleased drafts with revision `"00"` or none.

## Legacy file inspected (it predates the standard)

| Aspect | `DD-MM-00048` observed |
|---|---|
| File name | `DD-MM-00048 Rev00 NAV2 VFD Updates Design Freeze Review Meeting Minutes.docx` / `.pdf` |
| File title | `DD-MM-00048 Rev00 NAV2 VFD Updates Design Freeze Review Meeting Minutes` (includes "Rev00", contrary to the standard) |
| File category | `-uncategorized-` on both files |
| Formats | docx (non-primary) + pdf (primary) |
| Releasing ECO | `ECO-000273`, effective 2026-10-08 |

The standard deliberately does not copy the name, title or category.

## Known gaps

- OPEN QUESTION: the Affected-Items value rests on one precedent ECO, not on
  the user's statement. A dedicated option would need an Arena admin.
- OPEN QUESTION: suggested item connections for DD-MM.
- OPEN QUESTION: who signs a DD-MM (attendees, department head, Quality and
  Regulatory); depends on the compiled template.
- Only `DD-MM-00048` was inspected for naming and formats; the other DD-MM
  items' files were not sampled.
