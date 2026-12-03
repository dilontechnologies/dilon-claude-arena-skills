# `dilon-arena-document-standard-ntf` — requirements notes

Source of truth for current behavior:
`skills/dilon-arena-document-standard-ntf/SKILL.md`. Defined 2026-11-10 via
`dilon-arena-document-standard-definer`, triggered while documenting the
Nav 2.0 Probe auto-wake fix: that work needs a Note to File (NTF) and no
NTF standard existed. See `../dilon-arena-document-standard-fo/core.md` for
the shared naming/revision scheme's empirical verification record.

## Purpose

Answer, for an NTF (Note to File) controlled document: what goes in its file
`name`/`title`, what revision string Arena needs, which file category and
Affected-Items picklist value it maps to, and how it's compiled.

## Resolved (stated by the user, 2026-11-10)

- Naming follows the standard `<Item Number> Rev <Revision Number>.<ext>` /
  `<Item Number> <Item Name>` convention, even though existing NTFs differ.
- Revision follows the same scheme as the other documents, and an NTF
  **can** be prototype-released (letter revision such as `"00-A"`,
  condensing to the plain numeric on production release).
- File category is "Regulatory".
- Affected-Items value is "Other Document(s)".
- NTF is a narrative document (compiled with `dilon-document-compiler`).

## Resolved (from Arena evidence, 2026-11-10)

Queried live (read-only) against workspace 899750283. 23 `NTF-*` items
exist; all have Arena item category "Note to File".

- **Formats docx (non-primary) + pdf (primary)**: confirmed on NTF-00003,
  -00005, -00010, -00014, -00017, -00018, -00020, -00024.
- **Revisions are plain numeric**: NTF-00003 `"04"`, NTF-00005 `"01"`,
  NTF-00017/-00020 `"00"`; unreleased items have no revision yet.
- **Affected-Items value "Other Document(s)"**: `ECO-000200` (released
  NTF-00017 and NTF-00018) used it. The ECO "Affected Items" picklist has 17
  options, none NTF-specific.
- **"Regulatory" file category exists** (`File\Document File\Regulatory`,
  created 2026-04-22 by Matt Morales). It currently holds only `GSPR-00001`
  files (a regulatory requirements document); no NTF uses it.

## Existing NTF files are inconsistent (they predate the standard)

Sampled 10 NTFs' files:

| Aspect | Observed |
|---|---|
| File name | `NTF-00017 Rev00 <Title>.pdf`; `NTF-00003.pdf`; `NTF-00005 REV2  <Title>.pdf`; `NTF-00014, <Title>.pdf` |
| File title | Sometimes includes "Rev00" (NTF-00017/-00018/-00020/-00024), contrary to the standard |
| File category | `-uncategorized-` x7 (00001, 00014, 00017, 00018, 00020, 00021, 00024); `Communication` x2 (00003, 00010); `Design Document` x1 (00005); none `Regulatory` |
| Formats | docx + pdf for 8 of 10; docx only for NTF-00001 and NTF-00021 |

The standard deliberately does not copy any of this.

## Observations from ECO-000200 (not NTF rules; useful to the eco-creator)

An ECO that releases only NTFs still had to fill required fields: Regulatory
Review Number (`RR-00200`, generated under Items before approval),
"Evaluation of Change of Risk Management Inputs / Outputs Conducted", "Effect
on Product Already Delivered", and the others. That ECO set "Product
Change?" to "No" (document release only).

## Known gaps

- Untested: the Unreleased -> Prototype Release lifecycle transition (not on
  `dilon-arena-eco-creator`'s confirmed list for any type). No NTF in Arena
  has been prototype-released yet, so there is no real data point.
- OPEN QUESTION: are the docx-only NTFs (00001, 00021) legacy or accepted?
- OPEN QUESTION: suggested item connections for NTF.
- OPEN QUESTION: a dedicated "Note to File (NTF)" Affected-Items option would
  need an Arena admin.
- The "Regulatory" file category choice is the user's; it is not yet the
  de facto practice for NTFs.
