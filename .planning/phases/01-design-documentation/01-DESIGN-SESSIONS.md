# Phase 1: Design sessions log

This file records the Phase 1 design sessions. It is not part of the design, and it holds no tag list: a lookup of spike-dependent decisions is a search for the `[Spike N]` tag in `docs/design/`.

## Coverage map: components (D-04)

Where each of the five components is already described, what the design still lacks, and where an addition would go. Pointers are `file:line` into `docs/design/` as of the start of plan 01-05.

| Component | Already in the design (file:line) | Gap | Proposed section | Status |
|---|---|---|---|---|
| Arena MCP | 07_01:5-11 (own repo, no shared code), 07_01:30-103 (permit file contract, write permit, call log, `ARENA_HOME`), 07_14:7 (packaging and pinned version) | Small. Nothing says how the Arena MCP is versioned and released in its own repo, or how a pinned version is chosen | 07_01_how_pieces_fit.md | added |
| arena-workflows MCP | 07_01:5-28 (role, what it holds), 07_14:8 and 07_14:11 (the tool list), 07_05:47-54 (document tools), 07_04 (state layout) | Small. The tools and state are listed; the server's own lifecycle (start-up work, background check, what runs when) is spread across sections | 07_01_how_pieces_fit.md | added |
| Behavior skill and plugin | 07_05:24-39 (what the skill holds and does not), 07_12:39-50 (platform sync, `skill_version` guard), 07_14:9 and 07_14:44 (shipped as part of `dilon-arena-skills`; versioned) | Medium. No statement of how the skill is organised (one skill or several), what happens to the existing per-document skills, or how skill text is kept in step with the server | 07_05_entry_points.md | added |
| Installer | 07_14:3-20 (table of what it installs), 07_01:89-93 (sets `ARENA_PERMIT_FILE`), 07_12:33-35 (re-run to update server code), 07_04:6 (install root), 02_00:10 (installs and registers locally), 09_01:44-55 (Design A and B effect) | **Large.** The installer's pieces appear in tables and passing sentences in seven files. No place says what it does in order, what it needs, what it asks the user, what happens on re-run, or what a failed install leaves behind | 07_14_what_ships.md | added |
| Release path | 07_05:21-22 (one sentence: merge submissions, bump versions, cut the GitHub release), 07_12:3-10 (release contents), 07_14:41-43 (versions and where they live) | **Large.** What a release contains is described; how the developer produces one is not: which checks gate it, how `manifest.json` and hashes are made, how the plugin version and `VERSION.txt` stay equal, how Quality's review fits | 07_12_updates.md | added |

## Coverage map: data flows (D-05)

Where each of the three flows is already described and what is missing to follow it hop by hop. Hop numbers are the diagram's (1.x run, 2.x submission, 3.x release). Pointers are `file:line` into `docs/design/` as of the start of plan 01-06.

| Flow | Already in the design (file:line) | Gap | Proposed section | Status |
|---|---|---|---|---|
| Run | 07_06:1-21 (the seven steps), 07_06:23-38 (claims; no claim, no writes), 07_06:40-73 (environment, dry run, corrections), 07_06:75-107 (states, outcome check, unattended finish), 07_01:30-93 (permit contract, write permit, call log), 07_03:26-66 (document handler writes through a child Arena MCP) | **Large.** The steps are listed but not walked hop by hop. Not said: what the skill does at conversation start and when it is missing (1.1); whether the permit's `allowed_tools` covers the whole run or only the current step, and when it changes (1.3); what Claude and the user see when a write is refused or Arena returns an error, and how a failed step resumes (1.4, 1.5); what `end_run` does to the permit; two Arena MCP processes exist (07_03:52) but the figure draws one path. The dry-run question at 07_06:56-66 is still marked OPEN | 07_06_run.md | added |
| Submission | 07_11:18-38 (when offered, zip contents, Outlook draft, `mailto:` fallback), 07_04:34 (`outbox\`), 07_04:44-45 (unsent runs are kept), 10_00:40 (logs contain Arena content) | **Medium.** Not said: when a submission counts as *sent*, so that pruning and gates can treat its runs; the zip's size against attachment limits; what happens if the user never sends it; how the developer opens and reviews a received zip (07_11:40 starts at the merge). Spike 8 (how the developer is notified) is open | 07_11_gates_and_submission.md | added |
| Release | 07_11:40-46 (the developer's steps), 07_12:3 and 07_12:12 (release contents; producing a release), 07_12:56 (update check), 07_12:67 (the three update paths), 07_12:97 (apply-time rules), 07_12:125 (change notice) | **Small** after plan 01-05. Not said: whether `apply_update` is all-or-nothing when interrupted or the network drops; how GitHub's unauthenticated rate limit is handled; how the developer merges a submission into `shipped\` and checks it before cutting the release | 07_12_updates.md | added |

## Sessions

### 2026-12-04 Installer
Named by: developer (accepted the coverage map's largest gap)
Placed in: docs/design/07_14_what_ships.md
Commit: b06e44a
Verdict: approved

### 2026-12-04 Release path
Named by: developer (accepted the coverage map's next-largest gap)
Placed in: docs/design/07_12_updates.md
Commit: b9c3cda
Verdict: approved

### 2026-12-04 Behavior skill and plugin
Named by: developer (accepted the coverage map's remaining gap)
Placed in: docs/design/07_05_entry_points.md, docs/design/07_15_migration.md
Commit: 8c1f4a8
Verdict: approved

### 2026-12-04 Arena MCP
Named by: developer (accepted the coverage map's remaining gap)
Placed in: docs/design/07_01_how_pieces_fit.md, docs/design/07_15_migration.md
Commit: e7fc554
Verdict: approved

### 2026-12-04 arena-workflows MCP
Named by: developer (accepted the coverage map's remaining gap)
Placed in: docs/design/07_01_how_pieces_fit.md, docs/design/07_15_migration.md
Commit: e7fc554
Verdict: approved

### 2026-12-04 Run flow
Named by: developer (accepted the data-flow coverage map's first flow)
Placed in: docs/design/07_06_run.md, docs/design/07_02_workflow_file_format.md, docs/design/07_01_how_pieces_fit.md, docs/design/07_04_storage_and_run_record.md
Commit: b481d4b
Verdict: approved

### 2026-12-04 Submission flow
Named by: developer (accepted the data-flow coverage map's remaining flow)
Placed in: docs/design/07_11_gates_and_submission.md, docs/design/07_05_entry_points.md, docs/design/07_14_what_ships.md, docs/design/07_04_storage_and_run_record.md, docs/design/07_16_testing.md, docs/design/09_02_decisions_and_open_facts.md, docs/design/10_00_risks.md
Commit: 331805f
Verdict: approved

### 2026-12-04 Release flow
Named by: developer (accepted the data-flow coverage map's remaining flow)
Placed in: docs/design/07_12_updates.md, docs/design/07_11_gates_and_submission.md
Commit: 331805f
Verdict: approved

### 2026-12-04 Diagram placement
Named by: developer (answered the two placement questions)
Placed in: docs/design/07_01_how_pieces_fit.md (no change to the file)
Commit: none, no file changed
Verdict: the figure stays in 07_01 under How the Pieces Fit; the fenced text sketch stays beside it

### 2026-12-04 Diagram aligned with flows
Named by: plan 01-06 task 3 (no developer-named subject)
Placed in: docs/design/diagrams/learning_loop_overview.drawio
Commit: 0321a57
Verdict: pending final review in 01-08

## Completeness aid: v1 requirements without a design section (D-03)

Filled in by plan 01-07.

## Review packet

Filled in by plan 01-08.

## Approval

Filled in by plan 01-08.
