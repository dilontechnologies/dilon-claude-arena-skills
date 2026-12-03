# New document-standard skill: dilon-arena-document-standard-ntf

Submitted for review and inclusion in the main repo.

## SKILL.md

---
name: dilon-arena-document-standard-ntf
description: Dilon's document standard for Note to File (NTF) controlled documents in Arena — regulatory and engineering justification memos. File name/title convention, revision-numbering scheme (prototype releases allowed), file-category and change Affected-Items picklist mapping, and narrative classification. Use when creating, naming, or revising an NTF-prefixed item/file, or when dilon-arena-eco-creator needs NTF's naming/revision/item-connection rules.
---

# Dilon Document Standard — NTF (Note to File)

Single source of truth for Dilon's rules on NTF-prefixed controlled
documents. `dilon-arena-eco-creator` defers to this skill for NTF items
rather than duplicating this guidance.

An NTF records a justification or decision: for example a regulatory change
justification (FDA/MDR significance), a classification rationale, or a
process-change justification. The Arena item category is **Note to File**.

## Naming

**File `name`** — no direct Arena API field; set via the uploaded
filename. Convention: `<Item Number> Rev <Revision Number>.<ext>` (e.g.
`NTF-00017 Rev 00.pdf`). This MCP server's `create_file`/
`create_file_edition`/`update_file_summary` tools expose no `name`
parameter — Arena populates a file's `name` from the uploaded file's own
filename on a multipart (`storage_method="FILE"`) upload. Rename a local
temp copy of the source file to this convention *before* calling
`create_file`/`create_file_edition` — there's no way to set `name` after
the fact. Resolve `<Revision Number>` per the Revision section below.

**File `title`** — stays descriptive, never carries the revision.
Convention: `<Item Number> <Item Name>` (e.g. `NTF-00017 NAV 2 VFD Updates
Regulatory Change Justification`), no revision number in it ever, even
though `name` above does carry one.

**Legacy files do not follow this.** NTFs released before this standard
were named inconsistently (`NTF-00017 Rev00 <Title>.pdf`, with "Rev00" in the
file *title* too; `NTF-00003.pdf`; `NTF-00005 REV2 <Title>.pdf`). Do not copy
a legacy file's name when creating a new file or edition; follow this section.

## Revision

Same baseline/prototype/production scheme as every other type, per the
user (2026-11-10). Applies to `add_items_to_change`'s and
`update_change_affected_item`'s `new_revision_number` parameter — this is
the literal string Arena stores as the item's revision.

- **Baseline / production revision**: two-digit numeric, `"00"`, `"01"`,
  `"02"`, ... incrementing by one on each production release. A
  never-released item's baseline is `"00"`. Existing NTFs follow this
  (`NTF-00003` is at `"04"`, `NTF-00005` at `"01"`, `NTF-00017` at `"00"`).
- **Prototype Release ahead of the next production release**: an NTF **can**
  be prototype-released (confirmed by the user, 2026-11-10). The revision
  is `"<next-numeric>-<letter>"`, where `<next-numeric>` is the numeric
  value the production release will carry (current baseline for a
  never-released item, or current-released + 1 for an already-released
  one). E.g. never-released item, first prototype iteration: `"00-A"`,
  second: `"00-B"`. Item currently released at `"01"`: first prototype
  iteration is `"02-A"`.
- **Promotion to actual production release**: the revision condenses back
  down to the plain numeric (`"02"`), dropping the letter. The document's
  revision-history table gets **one row** for that production revision,
  consolidating the notes from every prototype iteration — not one row per
  prototype iteration.

**Always pass `new_revision_number` explicitly**, for every transition,
same as every other type.

No reissue-as-new-item exception is known for NTF (unlike PL/RE).

## Expected file formats

Default: **docx** (non-primary) + **pdf** (primary). Confirmed against the
released files of `NTF-00003`, `-00005`, `-00010`, `-00014`, `-00017`,
`-00018`, `-00020` and `-00024`. See Known gaps for two NTFs
(`NTF-00001`, `NTF-00021`) that carry only a docx.
`dilon-arena-eco-creator`'s step 8 iterates whichever formats and primary
designation this section lists.

## Item connections

- **Arena item category**: "Note to File".
- **File category**: "Regulatory" (`File\Document File\Regulatory`;
  `list_file_categories`, match by name — never hardcode the GUID). Chosen
  by the user (2026-11-10). No existing NTF has this category yet (the
  sampled NTFs are mostly `-uncategorized-`), so set it explicitly on new
  files and editions; do not inherit a legacy NTF's category.
- **Change Affected-Items picklist value**: `"Other Document(s)"` (the
  multiselect picklist attribute on the change category,
  `list_change_category_attributes` — wrap it in a single-element array,
  `["Other Document(s)"]`, since this attribute is `multiSelect: true`).
  The picklist has no NTF-specific option; `ECO-000200`, which released
  `NTF-00017` and `NTF-00018`, used this value.

## Usage / update triggers

NTF documents are **narrative** — compile from Dilon markdown with
`dilon-document-compiler`, not `dilon-document-form-compiler`. (Confirmed
by the user, 2026-11-10.)

No special reissue trigger is known: every change to an NTF item follows
the standard revision-bump behavior above.

## Known gaps

- **Untested**: the Unreleased -> Prototype Release lifecycle transition is
  not on `dilon-arena-eco-creator`'s confirmed transition list for any
  type; test in the Validation sandbox before relying on it for an NTF.
  No NTF in Arena has been prototype-released yet (no real data point).
- **OPEN QUESTION: docx-only NTFs.** `NTF-00001` and `NTF-00021` have only a
  docx (primary), no pdf. Unknown whether that is legacy/nonconforming or an
  accepted exception. This skill states docx + pdf as the standard.
- **OPEN QUESTION: suggested item connections** (what an NTF should link to
  via `create_item_reference`) — not defined.
- **OPEN QUESTION: a dedicated "Note to File (NTF)" Affected-Items option**
  would require an Arena admin to add it to the picklist; until then
  "Other Document(s)" applies.
- Doesn't cover file *content* editing (markup, corrections, check-out/
  check-in) — only naming and revision-numbering.

## core.md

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
