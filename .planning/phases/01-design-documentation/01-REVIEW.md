---
phase: 01-design-documentation
reviewed: 2026-12-07T00:00:00Z
depth: standard
files_reviewed: 1
files_reviewed_list:
  - docs/design/compile.ps1
findings:
  critical: 0
  warning: 6
  info: 3
  total: 9
  necessity: 2
status: issues_found
---

# Phase 1: Code Review Report

**Reviewed:** 2026-12-07
**Depth:** standard
**Files Reviewed:** 1
**Status:** issues_found

## Summary

Reviewed `docs/design/compile.ps1` in full, with focus on the three Phase 1 commits (4b93387, dcab69c, 3c32e58). Empirically verified under Windows PowerShell 5.1: `Write-Error` under `$ErrorActionPreference = "Stop"` terminates the script with exit code 1 when run via `-File`, so the build-stopping behavior holds, and the `throw` in `Invoke-DilonCompiler` plus `try/finally` keeps `Push-Location`/`Pop-Location` balanced. The generated compiler (dilon-tools 2.0.3) exits 1 on its own errors, so a compiler failure does propagate through `$LASTEXITCODE`.

No blockers. The weaknesses are: a relative `-Compiler` path breaks only after the existence check passes (because of the new `Push-Location`), the stale-output protection applied to PNGs was not applied to the docx outputs or to orphaned PNGs, draw.io success is judged by file existence only, `-Path` (wildcard) vs `-LiteralPath` is used inconsistently so paths containing `[` fail, and several `exit 1` lines and reserved-path checks are unreachable or can never match.

## Warnings

### WR-01: Relative `-Compiler` / `DILON_DOC_COMPILER` path passes the existence check, then fails inside `Invoke-DilonCompiler`

**File:** `docs/design/compile.ps1:67-69, 77`
**Issue:** `Test-Path $Compiler` (line 77) resolves a relative path against the caller's current directory. `Invoke-DilonCompiler` then does `Push-Location $WorkingDirectory` (docs/design or docs/design/workflows, introduced by 4b93387) and runs `python ... $Compiler`, so python resolves the same relative path against the new directory and reports "can't open file". Before 4b93387 the main build also ran from `$DesignDir`, so this was latent; the per-workflow change added a second working directory but did not fix it. The failure is loud (non-zero exit) but misleading, because the existence check just said the path is fine.
**Fix:** Resolve to an absolute path once, right after the lookup:
```powershell
if (-not $Compiler -or -not (Test-Path -LiteralPath $Compiler)) { ... }
$Compiler = (Resolve-Path -LiteralPath $Compiler).ProviderPath
```

### WR-02: Stale PNGs are only protected for diagram sources that currently exist

**File:** `docs/design/compile.ps1:92-117`
**Issue:** The stale-PNG guard removes and re-exports `<BaseName>.png` only for each `.drawio` currently present. (a) If a `.drawio` is renamed or deleted, its old PNG stays in `diagrams/png/` (gitignored, so it persists on that machine) and any markdown still referencing it builds a docx with an outdated diagram and no error. (b) If `diagrams/` contains no `.drawio` files, the whole block is skipped (line 93), so no PNG is ever refreshed or checked, which is the same silent-stale scenario the comment at lines 94-96 argues against. The gap exists on the fresh-checkout/clean path too only in the opposite direction (missing image is not detected here at all; it depends on the compiler/pandoc to fail on a missing image, which this script does not verify).
**Fix:** Clear generated output before exporting, independent of the source count:
```powershell
Get-ChildItem -LiteralPath $PngDir -Filter "*.png" -File -ErrorAction SilentlyContinue |
    Remove-Item -Force
```
and run that before the `if ($DiagramFiles ...)` block.

### WR-03: draw.io success is judged only by PNG existence; exit code and size ignored

**File:** `docs/design/compile.ps1:109-115`
**Issue:** The GUI executable's exit code is never read (`| Out-Null` discards it and `$LASTEXITCODE` is not checked), and the check is just `Test-Path`. If draw.io is still writing when the pipe closes, or writes a zero-byte or truncated PNG on a partial failure, the check passes and the docx embeds a broken or truncated image. The "pipe makes PowerShell wait" behavior also depends on every Electron child process releasing the inherited stdout handle, which is an implicit rather than guaranteed contract.
**Fix:** Run it explicitly and check both signals:
```powershell
$Proc = Start-Process -FilePath $DrawioExe -Wait -PassThru -NoNewWindow `
    -ArgumentList @('-x','-f','png','--width','600','-o',"`"$PngPath`"","`"$($Diagram.FullName)`"")
if ($Proc.ExitCode -ne 0 -or -not (Test-Path -LiteralPath $PngPath) -or (Get-Item -LiteralPath $PngPath).Length -eq 0) {
    throw "draw.io failed to export $($Diagram.Name) (exit $($Proc.ExitCode))."
}
```

### WR-04: A failed or skipped compile leaves the previous docx in `out\` as if it were current

**File:** `docs/design/compile.ps1:138, 170` (and `out\` handling generally)
**Issue:** The same reasoning the commit dcab69c applied to PNGs is not applied to the docx outputs. If the compiler fails, the script exits non-zero but the prior `Arena_Workflow_Learning_Loop_Design.docx` or `<name>.docx` remains, indistinguishable by name from a fresh build, and a caller that ignores the exit code (or a person grabbing the file after scrolling past the error) ships stale content. Additionally, a workflow document that is renamed or deleted leaves its old `out\<name>.docx` behind permanently, and there is no post-compile check that the output file exists. Because the main docx is built first and a later workflow failure aborts the loop, a failure on workflow N leaves workflows N+1.. stale too.
**Fix:** Delete the target before compiling and verify after:
```powershell
Remove-Item -LiteralPath $OutputPath -Force -ErrorAction SilentlyContinue
# ... run compiler ...
if (-not (Test-Path -LiteralPath $OutputPath)) { throw "Compiler reported success but wrote no $OutputPath" }
```
Optionally clear `out\*.docx` at the start of the run so removed workflows do not linger.

### WR-05: `-Path` (wildcard-expanding) cmdlets break on directories or files containing `[ ]`

**File:** `docs/design/compile.ps1:67, 77, 82, 85, 92, 121, 132, 149, 150`
**Issue:** The script uses `-LiteralPath` for the PNG operations (106-112) but plain `-Path`/positional elsewhere. Verified under Windows PowerShell 5.1: `Push-Location '...\a[1]'` throws "Cannot find path ... because it does not exist" even though the directory exists, while `-LiteralPath` works. A repo cloned under a path containing `[` or `]`, or a section file named with brackets (`Get-Content $File.FullName`), fails the build with a confusing "path does not exist" error. This is a path-handling inconsistency the new `Invoke-DilonCompiler` introduced into a code path (Push-Location) that did not exist before 4b93387.
**Fix:** Use `-LiteralPath` consistently: `Push-Location -LiteralPath $WorkingDirectory`, `Test-Path -LiteralPath`, `Get-Content -LiteralPath $File.FullName`, `Get-ChildItem -LiteralPath $DesignDir -Filter "*.md" -File`, etc.

### WR-06: "Newest plugin version wins" is not guaranteed when cache folders are not parseable versions

**File:** `docs/design/compile.ps1:37-41`
**Issue:** Any folder name that does not cast to `[version]` (a commit SHA, `1`, `2.0.3-beta`, `unknown`) is mapped to `0.0`. If the plugin cache holds several such folders, or a mix, they all tie at `0.0` and `Sort-Object` returns an unspecified order among them, so an older compiler can be picked silently. `[version]"1"` also throws (a version needs at least two components), so a single-component folder is demoted below `0.1`.
**Fix:** Add a tie-breaker that reflects installation recency:
```powershell
Sort-Object @{Expression={ try { [version]$_.Name } catch { [version]'0.0' } }; Descending=$true},
            @{Expression={ $_.LastWriteTime }; Descending=$true}
```

## Info

### IN-01: `exit 1` after `Write-Error` is unreachable

**Category:** necessity
**File:** `docs/design/compile.ps1:78-79, 99-100, 113-114, 125-126, 167-168`
**Issue:** With `$ErrorActionPreference = "Stop"` set at line 20, `Write-Error` is a terminating error and the script ends before reaching `exit 1`. Verified under Windows PowerShell 5.1 with `-File`: a script of `Write-Error; Write-Host UNREACHABLE; exit 7` printed no `UNREACHABLE` and exited with code 1, not 7. The exit code is 1 only incidentally (host behavior for an uncaught terminating error), not because of the explicit `exit`. The intent reads as "explicit exit code" but the code that appears to do it never runs, and someone changing `$ErrorActionPreference` would flip the behavior unnoticed.
**Fix:** Pick one mechanism. Either keep the stop preference and drop every `exit 1`, or write the message with `[Console]::Error.WriteLine(...)`/`Write-Host` and keep an explicit `exit 1`. The latter makes the exit code deterministic.

### IN-02: Reserved-output check can only ever match the main docx

**Category:** necessity
**File:** `docs/design/compile.ps1:158-162`
**Issue:** Every workflow output ends in `.docx`. `$TempFile` is `combined.md` and the diagram entries are `*.png`, so neither can equal a `.docx` path; only `$OutputDoc` can collide. The loop that adds PNG paths and the `$TempFile` entry (and the `GetFullPath` mapping, since all paths are already absolute from `$PSScriptRoot`) are generality without an instance. The comment at lines 153-157 describes a broader protection than the code provides. Two workflow files colliding with each other cannot happen either (NTFS names are unique case-insensitively), so the check as written is correct but over-built. Evidence: all of `$ReservedOutputs` except `$OutputDoc` have extensions `.md` and `.png`; the output is built as `BaseName + ".docx"` on line 165.
**Fix:** Reduce to a direct comparison:
```powershell
if ($WorkflowOutput -ieq $OutputDoc) { Write-Error ... }
```

### IN-03: Stray `.md` in `docs/design/` is silently folded into the main design document

**File:** `docs/design/compile.ps1:121-122`
**Issue:** The main build takes every `*.md` directly in `docs/design/`. A README, scratch note, or editor backup copy such as `notes.md` sorts after the numbered files and is appended to the design document without any warning. The script sorts with `Sort-Object Name` (culture-aware), so ordering of non-numbered names is also unpredictable relative to the numbered convention.
**Fix:** Filter to the documented naming convention (e.g. `-Filter "[0-9][0-9]*.md"` or a `Where-Object { $_.Name -match '^\d\d(_\d\d)?_.+\.md$' }`) and warn on any non-matching `.md`.

---

_Reviewed: 2026-12-07_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
