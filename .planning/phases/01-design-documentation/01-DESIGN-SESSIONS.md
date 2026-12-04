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

Filled in by plan 01-06.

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

## Completeness aid: v1 requirements without a design section (D-03)

Filled in by plan 01-07.

## Review packet

Filled in by plan 01-08.

## Approval

Filled in by plan 01-08.
