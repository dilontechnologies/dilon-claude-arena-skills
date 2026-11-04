# New document-standard skill: dilon-arena-document-standard-rk

Submitted for review and inclusion in the main repo.

## SKILL.md

---
name: dilon-arena-document-standard-rk
description: Dilon's document standard for Risk (RK) controlled documents in Arena — risk plans, risk assessments and risk management files, which are Excel workbooks (xlsx only, no secondary format) rather than compiled documents. File name/title convention, revision scheme, "Risk" file category, compile-step exemption, and connections to the project's design inputs and requirements. The user defines, per ECO, the documents an RK is attached to (and so its Affected-Items value; never "Other Document(s)"). Use when creating, naming, or revising an RK-prefixed item/file, or when dilon-arena-eco-creator needs RK's naming/revision/item-connection rules.
---

# Dilon Document Standard — RK (Risk)

Single source of truth for Dilon's rules on RK-prefixed controlled
documents. `dilon-arena-eco-creator` defers to this skill for RK items
rather than duplicating this guidance.

## Naming

**File `name`** — no direct Arena API field; set via the uploaded
filename. Convention: `<Item Number> Rev <Revision Number>.<ext>` (e.g.
`RK-00018 Rev 00.xlsx`). This MCP server's `create_file`/
`create_file_edition`/`update_file_summary` tools expose no `name`
parameter — Arena populates a file's `name` from the uploaded file's own
filename on a multipart (`storage_method="FILE"`) upload. Rename a local
temp copy of the source file to this convention *before* calling
`create_file`/`create_file_edition` — there's no way to set `name` after
the fact.

**File `title`** — stays descriptive, never carries the revision.
Convention: `<Item Number> <Item Name>`, no revision number in it ever.

## Revision

Baseline/prototype/production revision-numbering scheme.

- **Full (production) release**: plain two-digit numeric, `"00"`, `"01"`,
  ... **No letter.** A never-released item's first full release is `"00"`.
- **Prototype Release ahead of the next full release**: `"<next-numeric>-
  <letter>"`. Not yet stated for RK; none is assumed.
- An RK item with no revision number at all (e.g. a never-released item
  whose Arena `revisionNumber` is null) takes the plain numeric via
  `new_revision_number`.

No reissue-as-new-item exception (that is PL/RE only).

**Always pass `new_revision_number` explicitly.**

## Expected file formats

**xlsx only** (**primary**). An RK document is an Excel workbook and has
**no secondary format** — attach the one xlsx file, with no docx or pdf
alongside it. Companion material that exists in the repo (e.g.
RK-00018's scoring justification, as Word and Markdown) is not attached to
the RK item.

Note: an older RK item (RK-00007) carries a pdf (primary) + docx pair.
That is a legacy narrative risk plan, not the pattern for RK items.

## Item connections

- **File category**: "Risk" (`list_file_categories`, match by name — never
  hardcode the GUID). RK-00007's older files use "Design Document"; that
  is not the pattern.
- **Change Affected-Items picklist value**: **not** `"Other Document(s)"`
  — RK documents don't use it. **The user must define which documents the
  RK is attached to**, and the picklist value(s) follow from those
  documents; ask the user per ECO, resolve the chosen value(s) live
  against `possibleValues` (`multiSelect: true`, so pass an array), and
  never default one.

## Suggested connections

Via `create_item_reference` (`dilon-arena-eco-creator` step 8b) — check
`get_item_references` first and skip a target that's already linked.
**The user must define the documents an RK is attached to.** An RK is
typically paired with the Design Inputs (DD-DI) and requirements documents
for the specific project it covers, but which items those are is
project-specific: ask the user per ECO and don't guess target numbers.

## Usage / update triggers

RK workbooks need **no compile step**: skip step 1a of
`dilon-arena-eco-creator` entirely and attach the Excel file as-is (the
same goes for any other Excel document). A Word or Markdown companion
document, if one is attached, follows its own type's compile rules.

No special reissue trigger: every change to an RK item follows the
standard revision-bump behavior above.

`verify_documents.py` reads a compiled Word document's header, footer and
signature table; it does not apply to an xlsx workbook, so the pre-submit
checklist's document verification is not available for RK files.

## Known gaps

- **No fixed Affected-Items picklist value or connection targets** for RK
  by design: the user defines the attached documents per ECO.
- **Prototype Release use** for RK not stated.
- Document verification (`verify_documents.py`) has no xlsx support.

## core.md

# `dilon-arena-document-standard-rk` — requirements notes

Source of truth for current behavior:
`skills/dilon-arena-document-standard-rk/SKILL.md`. Defined 2026-11-04
via `dilon-arena-document-standard-definer`, driven by the Nav 3
Cybersecurity Risk Assessment (RK-00018) release. See
`../dilon-arena-document-standard-fo/core.md` for the shared naming/
revision scheme's empirical verification record.

## Purpose

Answer, for an RK (Risk) controlled document: what goes in its file
`name`/`title`, what revision string Arena needs, which formats it
carries, and how it's handled by the ECO flow.

## Resolved (stated by the user, 2026-11-04)

- Naming follows the standard convention.
- Revision follows the standard scheme; a full release has no letter.
- RK documents are Excel workbooks; **xlsx is the primary format and the
  only format** — there is no secondary format.
- Excel documents need no compile step.
- File category is "Risk".
- An RK document is typically paired with the design inputs and
  requirements for a specific project (basis for its suggested
  connections).

## Resolved (from Arena evidence, 2026-11-04)

- RK-00018 is Unreleased with no revision number and no file attached.
- RK-00007 (an older narrative risk plan) carries pdf (primary) + docx,
  category "Design Document" — not the workbook pattern.

## Known gaps

- User, 2026-11-04: RK documents don't use "Other Document(s)"; their
  Affected Items are the requirements and design-inputs documents.
- Decided by the user, 2026-11-04: the user defines, per ECO, which
  documents an RK is attached to; the skill fixes no Affected-Items value
  or connection targets (typically the project's DD-DI Design Inputs and
  Requirements documents).
- OPEN QUESTION: Prototype Release use for RK.
- `verify_documents.py` has no xlsx support, so the pre-submit document
  check cannot run on RK workbooks.
