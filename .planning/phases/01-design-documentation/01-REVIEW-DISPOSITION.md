---
phase: 01
review: 01-REVIEW.md
titles: json
findings:
  - id: WR-01
    severity: warning
    disposition: open
    title: "Relative `-Compiler` / `DILON_DOC_COMPILER` path passes the existence check, then fails inside `Invoke-DilonCompiler`"
  - id: WR-02
    severity: warning
    disposition: open
    title: "Stale PNGs are only protected for diagram sources that currently exist"
  - id: WR-03
    severity: warning
    disposition: open
    title: "draw.io success is judged only by PNG existence; exit code and size ignored"
  - id: WR-04
    severity: warning
    disposition: open
    title: "A failed or skipped compile leaves the previous docx in `out\\` as if it were current"
  - id: WR-05
    severity: warning
    disposition: open
    title: "`-Path` (wildcard-expanding) cmdlets break on directories or files containing `[ ]`"
  - id: WR-06
    severity: warning
    disposition: open
    title: "\"Newest plugin version wins\" is not guaranteed when cache folders are not parseable versions"
  - id: IN-01
    severity: info
    disposition: open
    title: "`exit 1` after `Write-Error` is unreachable"
  - id: IN-02
    severity: info
    disposition: open
    title: "Reserved-output check can only ever match the main docx"
  - id: IN-03
    severity: info
    disposition: open
    title: "Stray `.md` in `docs/design/` is silently folded into the main design document"
open: 9
total: 9
recorded: 2026-12-07T19:04:14.731Z
---

# Phase 01: Code Review Disposition

| Finding | Severity | Disposition | Source |
|---------|----------|-------------|--------|
| WR-01 | warning | open | - |
| WR-02 | warning | open | - |
| WR-03 | warning | open | - |
| WR-04 | warning | open | - |
| WR-05 | warning | open | - |
| WR-06 | warning | open | - |
| IN-01 | info | open | - |
| IN-02 | info | open | - |
| IN-03 | info | open | - |

Dispositions: `open` (recorded, not yet triaged), `fixed`, `skipped`, `deferred`.
Set `deferred` by hand and put the reason in the Source cell; both are preserved. A `|` in the reason is kept as prose and escaped on the next run.
Re-running the gate keeps every row it can. A row the current review no longer reports is kept and its Source cell flagged, so a finding does not leave this record silently. ONE exception: when a finding id is REUSED by a different finding, the earlier decision cannot keep a row — the id is taken — and it is dropped. A RECORDED decision (anything but `open`) is named on the console when that happens; a row still at `open` is replaced silently, because `open` records no decision to lose.
