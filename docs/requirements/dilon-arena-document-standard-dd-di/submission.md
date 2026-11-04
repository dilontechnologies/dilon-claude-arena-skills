# New document-standard skill: dilon-arena-document-standard-dd-di

Submitted for review and inclusion in the main repo.

## SKILL.md

---
name: dilon-arena-document-standard-dd-di
description: Dilon's document standard for Design Inputs (DD-DI) controlled documents in Arena — system SRS, GUI design inputs and other requirements documents. File name/title convention, revision scheme (prototype releases carry a letter, full releases do not), file category, Affected-Items picklist value, and narrative classification. Use when creating, naming, or revising a DD-DI-prefixed item/file, or when dilon-arena-eco-creator needs DD-DI's naming/revision/item-connection rules.
---

# Dilon Document Standard — DD-DI (Design Inputs)

Single source of truth for Dilon's rules on DD-DI-prefixed controlled
documents. `dilon-arena-eco-creator` defers to this skill for DD-DI items
rather than duplicating this guidance.

## Naming

**File `name`** — no direct Arena API field; set via the uploaded
filename. Convention: `<Item Number> Rev <Revision Number>.<ext>` (e.g.
`DD-DI-00013 Rev 02.docx`). This MCP server's `create_file`/
`create_file_edition`/`update_file_summary` tools expose no `name`
parameter — Arena populates a file's `name` from the uploaded file's own
filename on a multipart (`storage_method="FILE"`) upload. Rename a local
temp copy of the source file to this convention *before* calling
`create_file`/`create_file_edition` — there's no way to set `name` after
the fact. Resolve `<Revision Number>` per the Revision section below.

**File `title`** — stays descriptive, never carries the revision.
Convention: `<Item Number> <Item Name>`, no revision number in it ever.

Files already in Arena for older DD-DI items (e.g. `DD-DI-00013 Rev.00 -
Navigator 3 SRS.docx`, still carrying "Rev.00" on a Rev 01 item) predate
this convention and are not a pattern to copy.

## Revision

Baseline/prototype/production revision-numbering scheme. Applies to
`add_items_to_change`'s and `update_change_affected_item`'s
`new_revision_number` parameter — the literal string Arena stores.

- **Full (production) release**: plain two-digit numeric, `"00"`, `"01"`,
  ... **No letter.** A never-released item's first full release is `"00"`.
- **Prototype Release ahead of the next full release**: `"<next-numeric>-
  <letter>"` (e.g. `"02-A"` for an item released at `"01"`).
- **Promotion to full release**: condenses back to the plain numeric,
  with one consolidated revision-history row.

A legacy Arena revision string that doesn't fit the scheme (e.g.
DD-DI-00007's `"00.02"`) is not carried forward; the next release passes
the plain numeric via `new_revision_number`.

No reissue-as-new-item exception (that is PL/RE only).

**Always pass `new_revision_number` explicitly.**

Empirical verification of the base scheme is recorded under
`dilon-arena-document-standard-fo`'s requirements doc. Note the Unreleased
-> Prototype Release lifecycle transition is unverified — see
`dilon-arena-document-standard-dd-so`'s Revision section.

## Expected file formats

**docx** (non-primary) + **pdf** (primary). Confirmed against released
DD-DI-00013 (docx + pdf, pdf primary).

## Item connections

- **File category**: typically a requirements category — the assignable
  one is "Software Requirements" (under the structural, non-assignable
  "Requirements"). This is decided **case by case** for DD-DI documents
  (e.g. GUI design inputs may not be a software-requirements document):
  confirm with the user per document and resolve live via
  `list_file_categories`, never hardcode the GUID.
- **Change Affected-Items picklist value**: `"Other Document(s)"`
  (`multiSelect: true`, so pass `["Other Document(s)"]`). There is no
  DD-DI-specific value. Confirmed by precedent: ECO-000219 released
  DD-DI-00013 this way.

## Suggested connections

None defined yet — see Known gaps. Ask the user before creating any
`create_item_reference` link for a DD-DI item.

## Usage / update triggers

DD-DI documents are **narrative** — compile with `dilon-document-compiler`,
not `dilon-document-form-compiler`.

No special reissue trigger: every change to a DD-DI item follows the
standard revision-bump behavior above.

## Known gaps

- **No suggested-connections rule** defined — ask the user per ECO.
- File category is case by case, with no rule to automate.
- Prototype Release use for DD-DI has not been stated; none is assumed.
- Doesn't cover file *content* editing — only naming and revision
  numbering.

## core.md

# `dilon-arena-document-standard-dd-di` — requirements notes

Source of truth for current behavior:
`skills/dilon-arena-document-standard-dd-di/SKILL.md`. Defined 2026-11-04
via `dilon-arena-document-standard-definer`, driven by the Nav 3 CDR
document release ECOs. See `../dilon-arena-document-standard-fo/core.md`
for the shared naming/revision scheme's empirical verification record.

## Purpose

Answer, for a DD-DI (Design Inputs) controlled document: what goes in its
file `name`/`title`, what revision string Arena needs, which file category
and Affected-Items picklist value it maps to, and how it's compiled.

## Resolved (stated by the user, 2026-11-04)

- Naming follows the standard convention.
- Revision follows the standard scheme; a full release has no letter.
- DD-DI documents are typically requirements documents, with the file
  category decided case by case.

## Resolved (from Arena evidence, 2026-11-04)

- Formats docx (non-primary) + pdf (primary): DD-DI-00013's released
  files.
- Affected-Items value `"Other Document(s)"`: ECO-000219 (June 2026).
- Existing Arena file names (`DD-DI-00013 Rev.00 - Navigator 3 SRS.docx`
  on a Rev 01 item) and the legacy revision `"00.02"` on DD-DI-00007
  predate the standard.

## Known gaps

- OPEN QUESTION: suggested item connections for DD-DI documents.
- OPEN QUESTION: whether DD-DI ever uses Prototype Release.
- File category is case by case ("Software Requirements" is the usual
  assignable requirements category).
