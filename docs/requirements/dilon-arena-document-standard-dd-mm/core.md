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
