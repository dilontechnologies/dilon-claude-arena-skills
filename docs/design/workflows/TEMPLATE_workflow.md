---
title: "Workflow Design: [workflow id]"
author: "[author]"
department: "Engineering"
doc_number: "TBD"
current_revision: "00"
department_head: "--"
signature_fields:
  - department: "Quality"
    name: "--"
revisions:
  - number: "00"
    description: "Initial release"
    eco_number: "ECO-TBD"
    eco_date: "MM-DD-YYYY"
---

<!-- TEMPLATE NOTE: Copy this file to docs/design/workflows/[workflow id].md, where the file name is the workflow file's id. Keep the five headings in this order and replace every bracketed placeholder. Do not use #sec: cross-references (the empty-label link form): this document compiles on its own, and those ids exist only in the main design, so name main-design sections by title instead. compile.ps1 builds every .md in this folder into its own docx in docs/design/out/. The compiler drops HTML comments, so this note never reaches the docx. -->

## Purpose

[What this workflow does, when to use it, and what it is not for. Draw on the workflow file fields id, description, triggers and not_for, as described in the main design section "Workflow File Format".]

## SOP clauses traced

[Each SOP the workflow pins, with its validated revision and any out-of-scope clauses (the workflow file fields sops, validated_rev and out_of_scope_clauses). Then each clause a step cites (sop_refs: the clause number and heading text), and any practice reference with its evidence (practice, evidence).]

| Step | SOP | Clause | Heading |
|---|---|---|---|
| [step id] | [SOP number] | [clause number] | [clause heading] |

## Steps

[Each step in order: its id, what it does (guidance), and the documents it produces (documents). End with the Arena state the workflow finishes in (outcome).]

## Write tools used

[The Arena write tools each step calls (write_tools). List a step with none as "none".]

| Step | Write tools |
|---|---|
| [step id] | [write tool names, or none] |

[The read tools the workflow as a whole may call (read_tools).]

## Spike dependencies

[The spikes, by their [Spike N] tag in the main design, whose tagged decisions this workflow relies on, or "None".]
