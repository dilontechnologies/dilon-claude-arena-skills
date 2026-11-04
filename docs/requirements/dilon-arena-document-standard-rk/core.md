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
