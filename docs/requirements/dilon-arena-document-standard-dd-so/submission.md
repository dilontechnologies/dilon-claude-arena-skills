# New document-standard skill: dilon-arena-document-standard-dd-so

Submitted for review and inclusion in the main repo.

## SKILL.md

---
name: dilon-arena-document-standard-dd-so
description: Dilon's document standard for Design Software Document (DD-SO) controlled documents in Arena — software architecture (SAD), software detailed design (SDD), interface/protocol, level-of-concern and cybersecurity-plan documents. File name/title convention, revision scheme (prototype releases carry a letter, full releases do not), file category, Affected-Items picklist value, and narrative classification. Use when creating, naming, or revising a DD-SO-prefixed item/file, or when dilon-arena-eco-creator needs DD-SO's naming/revision/item-connection rules.
---

# Dilon Document Standard — DD-SO (Design Software Document)

Single source of truth for Dilon's rules on DD-SO-prefixed controlled
documents. `dilon-arena-eco-creator` defers to this skill for DD-SO items
rather than duplicating this guidance.

## Naming

**File `name`** — no direct Arena API field; set via the uploaded
filename. Convention: `<Item Number> Rev <Revision Number>.<ext>` (e.g.
`DD-SO-00005 Rev 00-A.docx`, `DD-SO-00004 Rev 00.pdf`). This MCP server's
`create_file`/`create_file_edition`/`update_file_summary` tools expose no
`name` parameter — Arena populates a file's `name` from the uploaded
file's own filename on a multipart (`storage_method="FILE"`) upload.
Rename a local temp copy of the source file to this convention *before*
calling `create_file`/`create_file_edition` — there's no way to set `name`
after the fact. Resolve `<Revision Number>` per the Revision section below.

**File `title`** — stays descriptive, never carries the revision.
Convention: `<Item Number> <Item Name>`, no revision number in it ever.

Files already in Arena for older DD-SO items (e.g. DD-SO-00003's
`DD-SO-00003 Nav3 Software Level of Concern.docx`) predate this convention
and are not a pattern to copy.

## Revision

Baseline/prototype/production revision-numbering scheme. Applies to
`add_items_to_change`'s and `update_change_affected_item`'s
`new_revision_number` parameter — the literal string Arena stores.

- **Full (production) release**: plain two-digit numeric, `"00"`, `"01"`,
  ... **No letter.** A never-released item's first full release is `"00"`.
- **Prototype Release ahead of the next full release**: `"<next-numeric>-
  <letter>"`, where `<next-numeric>` is the value the full release will
  carry. Never-released item, first prototype iteration: `"00-A"`,
  second: `"00-B"`. Item currently released at `"01"`: `"02-A"`.
- **Promotion to full release**: the revision condenses back to the plain
  numeric (`"02"`), dropping the letter; the document's revision-history
  table gets one consolidated row, not one per prototype iteration.

Which path a DD-SO item takes is decided per ECO, not per type: the
Nav 3 detailed-design and interface documents (DD-SO-00005 to DD-SO-00011)
go out as Prototype Release (`"00-A"`), while e.g. the SAD (DD-SO-00004),
Level of Concern (DD-SO-00003) and Cybersecurity Management Plan
(DD-SO-00017) go out as full releases (no letter).

A legacy Arena revision string that doesn't fit the scheme (e.g.
DD-SO-00017's `"A"` while unreleased) is overwritten by the
`new_revision_number` passed on the ECO — it is not carried forward.

No reissue-as-new-item exception (that is PL/RE only).

**Always pass `new_revision_number` explicitly.**

Empirical verification of the base scheme is recorded under
`dilon-arena-document-standard-fo`'s requirements doc.

**Unverified for this type:** the Unreleased -> Prototype Release lifecycle
transition is not on `dilon-arena-eco-creator`'s confirmed-reachable list.
Run `scripts/phase_transitions.py` and, on `UNKNOWN`, test it in the
"Dilon Technologies Validation" sandbox before the production ECO. Two
phases are both named "Prototype Release" (stages `DESIGN` and
`PRODUCTION`); disambiguate by stage.

## Expected file formats

**docx** (non-primary) + **pdf** (primary). Confirmed against released
DD-SO-00003 (docx + pdf, pdf primary).

## Item connections

- **File category**: "Design Document" for the Software Architecture
  Document and the software detailed design documents. For any other
  DD-SO document the category is decided case by case with the user —
  resolve it live via `list_file_categories`, never hardcode the GUID, and
  never assume "Design Document" for, e.g., a plan or classification
  document.
- **Change Affected-Items picklist value**: `"Other Document(s)"`
  (`multiSelect: true`, so pass `["Other Document(s)"]`). There is no
  DD-SO-specific value. Confirmed by precedent: ECO-000219
  ("Nav 3 Development Document Release") released DD-SO-00003 this way.

## Suggested connections

None defined yet — see Known gaps. Ask the user before creating any
`create_item_reference` link for a DD-SO item.

## Usage / update triggers

DD-SO documents are **narrative** — compile with `dilon-document-compiler`,
not `dilon-document-form-compiler`.

No special reissue trigger: every change to a DD-SO item follows the
standard revision-bump behavior above.

## Known gaps

- **No suggested-connections rule** defined (e.g. SDD to SAD, ICD to the
  SDDs it connects) — ask the user per ECO.
- **Unverified transition:** Unreleased -> Prototype Release (above).
- File category beyond "Design Document" is case by case, with no rule to
  automate.
- Doesn't cover file *content* editing — only naming and revision
  numbering.

## core.md

# `dilon-arena-document-standard-dd-so` — requirements notes

Source of truth for current behavior:
`skills/dilon-arena-document-standard-dd-so/SKILL.md`. Defined 2026-11-04
via `dilon-arena-document-standard-definer`, driven by the Nav 3 CDR
document release ECOs. See `../dilon-arena-document-standard-fo/core.md`
for the shared naming/revision scheme's empirical verification record.

## Purpose

Answer, for a DD-SO (Design Software Document) controlled document: what
goes in its file `name`/`title`, what revision string Arena needs, which
file category and Affected-Items picklist value it maps to, and how it's
compiled.

## Resolved (stated by the user, 2026-11-04)

- Naming follows the standard `<Item Number> Rev <Revision Number>.<ext>` /
  `<Item Number> <Item Name>` convention.
- Revision follows the standard scheme. Full release has no letter;
  Prototype Release carries one. The Nav 3 SDD/ICD documents
  (DD-SO-00005 to 00011) go to Prototype Release as `"00-A"`.
- Software architecture and detailed design documents are "Design
  Document" file-category documents; other DD-SO documents are decided
  case by case.

## Resolved (from Arena evidence, 2026-11-04)

- Formats docx (non-primary) + pdf (primary): DD-SO-00003's released files.
- Affected-Items value `"Other Document(s)"`: ECO-000219 (June 2026).
- Existing Arena file names (`DD-SO-00003 Nav3 Software Level of
  Concern.docx`) and legacy revisions (DD-SO-00017 `"A"`) predate the
  standard.

## Known gaps

- OPEN QUESTION: Unreleased -> Prototype Release is not on the confirmed
  lifecycle-transition list. Test in the Validation sandbox first.
- OPEN QUESTION: suggested item connections for DD-SO documents.
- File category beyond "Design Document" is case by case.
