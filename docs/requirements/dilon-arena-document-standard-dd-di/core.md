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
