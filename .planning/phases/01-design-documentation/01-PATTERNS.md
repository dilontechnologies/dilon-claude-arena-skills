# Phase 1: Design documentation - Pattern Map

**Mapped:** 2026-12-03
**Files analyzed:** 5 groups (29 section files, compile.ps1, workflow stub, draw.io source, workflows/ folder)
**Analogs found:** 4 / 5 (draw.io source has no analog)

All paths are git-tracked under `docs/design/` (`out/` is gitignored and must not be cited).

## File Classification

| New/Modified File | Role | Data Flow | Closest Analog | Match |
|---|---|---|---|---|
| `docs/design/*.md` (29, edit in place) | doc section | transform (text) | themselves; tag styles in `07_01`, `07_14`, `09_00` | exact |
| `docs/design/compile.ps1` (modify) | build script | batch / file-I/O | itself (lines 75-104 main build) | exact |
| `docs/design/workflows/_template.md` (new; name is planner's call, see warning) | doc template | transform | `docs/design/00_meta.md` front matter | role-match |
| `docs/design/diagrams/<name>.drawio` (new) | diagram source | file-I/O | none (only `.gitkeep` + empty `png/`) | none |

## Pattern Assignments

### Section files: spike tags (D-07)

Status-tag styles in use today (exact):
- `(DECIDED)` inline bold-adjacent: `07_01_how_pieces_fit.md:6,8,80`, `07_14_what_ships.md:7,8`, `07_15_migration.md` (1). Example, 07_14:7: `| Arena MCP | **Own repository** (DECIDED). Gains ...`; 07_01:77: `*(DECIDED;` ... `)*`.
- `*(Claude's call.)*` italic parenthetical at end of a sentence/paragraph: 07_01 (x2, lines 67, 90), 07_03, 07_04, 07_05, 07_06 (x2), 07_08, 07_13, 07_15.
- `[DEFERRED: ...]` bold list-item lead, only in `09_00_spikes.md` lines 17 and 25:
  `#. **[DEFERRED: not run now, developer's decision 2026-12-03] Plugin from ...`
- Combined form with a spike dependency already exists (07_02:62-63, 07_05:31-32):
  ```
  SOP revision that renumbers clauses can be detected ([](#sec:sop-review)). *(Claude's
  call; pending the clause-extraction spike in [](#sec:spikes).)*
  ...
  short fallback repeating the two essential rules. *(Claude's call, pending
  spike 5.)* The skill holds ...
  ```
Recommended: extend this form to `*(Claude's call, pending [Spike 5].)*` / `*(DECIDED; [Spike N].)*`, so the tag is grep-able as `\[Spike \d\]`.

The 4 existing spike mentions to convert (all prose, none tagged):
1. `05_00_approaches_considered.md:5` - `(... delivered by the plugin, [Entry Points](#sec:entry-points); pending spike 5)` -> Spike 5 (deferred).
2. `07_02_workflow_file_format.md:63` - `pending the clause-extraction spike in [](#sec:spikes)` -> Spike 2 (SOP clause extraction).
3. `07_05_entry_points.md:32` - `*(Claude's call, pending\nspike 5.)*` -> Spike 5. Note the line break inside the sentence: grep must handle wrapped lines.
4. `07_16_testing.md:22` - `draft (checked by spike 3).` -> Spike 3 (Outlook COM).

Spike numbering (from `09_00_spikes.md`, numbered list using pandoc `#.`): 1 Desktop behavior, 2 SOP clause extraction, 3 Outlook COM, 4 Permit check, 5 Plugin from org marketplace [DEFERRED], 6 Installing ... [DEFERRED], 7 line 33 item is "Arena MCP as a child of `arena-workflows`" (spikes 7 and 8 follow; confirm numbering by reading the file, since `#.` auto-numbers and the file lists only 7 `#.` items in my grep; verify the eighth).
Spikes 5 and 6 label: "deferred (developer's decision 2026-12-03)" (D-09).

Caution: front matter and compile combine files with blank lines only; tags must not break pandoc cross-refs `{#sec:...}`.

### `docs/design/00_meta.md` front matter (exact, lines 1-16)
```yaml
---
title: "Arena Workflow Learning Loop: Software Design"
author: "Brennan Chaloux"
department: "Engineering"
doc_number: "TBD"
current_revision: "00"
department_head: "--"
signature_fields:
  - department: "Quality"
    name: "--"
revisions:
  - number: "00"
    description: "Initial release, translated from the 2026-11-25 design spec (revised 2026-12-03)"
    eco_number: "ECO-TBD"
    eco_date: "12-03-2026"
---
```

### `docs/design/compile.ps1` (modify; build script, batch)

Current structure (105 lines):
- Header comment lines 1-12: usage, output, compiler lookup order (param, `DILON_DOC_COMPILER` env, newest `dilon-tools` cache, marketplace checkout).
- Params (14-17): `[string]$Compiler = $env:DILON_DOC_COMPILER`, `[string]$DrawioExe = "C:\Program Files\draw.io\draw.io.exe"`. `$ErrorActionPreference = "Stop"`.
- Paths (21-26): `$DesignDir = $PSScriptRoot`, `$DiagramsDir`, `$PngDir` (diagrams\png), `$OutDir` (out), `$TempFile = out\combined.md`, `$OutputDoc = out\Arena_Workflow_Learning_Loop_Design.docx`. Add `$WorkflowsDir = Join-Path $DesignDir "workflows"` here.
- `Find-DilonCompiler` (31-44): picks newest version folder under `%USERPROFILE%\.claude\plugins\cache\dilon-claude-tools\dilon-tools` (sorted as `[version]`) containing `skills\dilon-document-compiler\scripts\generate_dilon_doc.py`; falls back to marketplaces path. Verified present: `...\dilon-tools\2.0.3\skills\dilon-document-compiler\scripts\generate_dilon_doc.py`.
- Out/png dir creation (52-57).
- draw.io export (59-73), only top-level `diagrams\*.drawio`, errors if exe missing:
  ```powershell
  $DiagramFiles = Get-ChildItem -Path $DiagramsDir -Filter "*.drawio" -File -ErrorAction SilentlyContinue
  if ($DiagramFiles -and $DiagramFiles.Count -gt 0) {
      if (-not (Test-Path $DrawioExe)) { Write-Error "draw.io desktop not found at $DrawioExe -- ..."; exit 1 }
      foreach ($Diagram in $DiagramFiles) {
          $PngPath = Join-Path $PngDir ($Diagram.BaseName + ".png")
          & $DrawioExe -x -f png --width 600 -o $PngPath $Diagram.FullName | Out-Null
      }
  }
  ```
  Note: with the first `.drawio` committed, a missing draw.io now hard-fails the build.
- Collection (75-78): `Get-ChildItem -Path $DesignDir -Filter "*.md" -File | Sort-Object Name` - non-recursive, so `workflows\*.md` is excluded from the main doc as D-11 says. A template named `_template.md` in `workflows\` is also excluded.
- Combine (87-91): `Get-Content -Raw -Encoding UTF8`, join with `` `n`n ``, write BOM-less UTF-8 to `out\combined.md`.
- Compile (93-102), run from `$DesignDir` so `diagrams/png/...` image paths resolve:
  ```powershell
  Push-Location $DesignDir
  try {
      python -W "ignore::UserWarning" $Compiler $TempFile $OutputDoc
      if ($LASTEXITCODE -ne 0) { throw "Compiler exited with code $LASTEXITCODE" }
  } finally { Pop-Location }
  ```
  Compiler CLI: `python <generate_dilon_doc.py> <input.md> <output.docx>`.

Extension recipe: after line 102 (or in a loop after the main build), `Get-ChildItem $WorkflowsDir -Filter *.md -File` (guard `Test-Path`; decide whether to skip `_`-prefixed template), and for each run the same `python ... $Compiler $File.FullName (Join-Path $OutDir ($File.BaseName + ".docx"))` call inside the same Push-Location. Each workflow file is standalone (own front matter), so no combined.md step. Workflow files referencing images would need cwd handling, but none are expected. Keep `exit 1` on compiler failure to match existing behavior.

### Workflow stub (new; template, transform)

**Analog:** `00_meta.md` front matter (above) for Dilon fields. Compiler front-matter keys are exactly those: `title, author, department, doc_number, current_revision, department_head, signature_fields[{department,name}], revisions[{number,description,eco_number,eco_date}]`. For the authoritative schema, read `C:/Users/bchaloux.DT/.claude/plugins/cache/dilon-claude-tools/dilon-tools/2.0.3/skills/dilon-document-writer/` (not opened by me; the cache path is a versioned, untracked install, so cite the skill by name, not path, in the plan).

Five headings, mapped to `07_02_workflow_file_format.md` YAML fields (the format doc has one heading, line 1 `### Workflow File Format {#sec:workflow-file-format}`, then a yaml block):
- Purpose <- `id`, `description`, `triggers`, `not_for`
- SOP clauses traced <- `sops:` (pinned `validated_rev`, `out_of_scope_clauses`) and per-step `sop_refs` (clause `id` + `heading`; `practice` refs with `evidence`)
- Steps <- `steps:` (`id`, `guidance`, `documents`) plus `outcome:` and `documents:`
- Write tools used <- per-step `write_tools` (and workflow-level `read_tools`)
- Spike dependencies <- inline `[Spike N]` tags that this workflow relies on

Warning: the stub heading levels must not collide with pandoc `{#sec:...}` ids if it ever were combined; it is not, so plain `##` headings are fine. Section files use `###` for the title line with `{#sec:...}` ids.

### Diagram (new): no analog
No `.drawio` exists. Constraints from compile.ps1: file must be directly in `docs/design/diagrams/` (non-recursive), output `diagrams/png/<basename>.png` at width 600 px, referenced from markdown as `diagrams/png/<basename>.png` (relative to `docs/design/`). Keep labels legible at 600 px.

## draw.io check

`C:\Program Files\draw.io\draw.io.exe` EXISTS (verified with `ls`; the folder also has license files and the uninstaller). compile.ps1 locates it only via the `-DrawioExe` param default (line 16); there is no env var or PATH search.

## Shared Patterns

- Tag style: parenthetical italic `*( ... )*` for decisions, bold `[DEFERRED: ...]` for deferred items; `[Spike N]` should sit inside the same parenthetical.
- Build safety: `$ErrorActionPreference = "Stop"`, explicit `Write-Error` + `exit 1` on missing prerequisites, `Push-Location`/`Pop-Location` in try/finally.
- Section numbering `NN_NN_<topic>.md`, name order = document order; `out/` is gitignored.

## No Analog Found

| File | Reason |
|---|---|
| `docs/design/diagrams/*.drawio` | no existing draw.io source in repo |

## Metadata

**Search scope:** `docs/design/`, dilon-tools plugin cache 2.0.3 (compiler script only)
**Pattern extraction date:** 2026-12-03
**Open item for planner:** confirm the eighth spike number and its title by reading `09_00_spikes.md` in full (spikes 7-8 mapping not fully read).
