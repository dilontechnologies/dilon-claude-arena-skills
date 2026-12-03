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
