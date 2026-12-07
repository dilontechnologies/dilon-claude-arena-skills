# Dilon Arena Workflow Learning Loop

## What This Is

An evolution of Dilon's Arena PLM tooling from one engineer's ECO skill into a **learning loop**. Users (at most ~10 floor operators, reviewers and engineers, Claude Desktop only) define, run and refine **workflows** — the Arena-side steps that carry out Dilon SOPs, traced clause-by-clause to those SOPs — without the developer. A workflow that proves itself is emailed to the developer, reviewed with Quality, and released as a default for everyone through GitHub.

Two local MCP servers do the work: the existing Arena MCP (Arena REST only, plus a generic write-permit check and write call log) and a new `arena-workflows` MCP (workflow files, validation, runs and claims, document handling, SOP review, submission, updates). The design source is `docs/design/` (translated from the 2026-11-25 spec, revised 2026-12-03), treated as a **hypothesis** until the spikes finish.

## Core Value

A non-developer at Dilon can run an Arena change process from Claude Desktop with writes controlled and traceable to the SOP, without the developer present.

## Requirements

### Validated

<!-- Shipped and confirmed valuable. The existing code is mostly invalid under the new design (§7.15), so only what carries over is listed. -->

- ✓ Arena REST integration as a Python MCP server, split by Arena domain (items, changes, files, quality processes, etc.), with read/write tool tiers tested via `pytest` + `respx` — existing; moves to its own repository

### Active

<!-- Current scope. Hypotheses until shipped. Everything after the spike phase is PROVISIONAL: spikes 1, 4, 6 and 7 can overturn parts of the design. -->

**Early phases (in order)**
- [ ] Design documentation: the spec is translated into numbered section files under `docs/design/` (MAP_Manager layout) with a compile script that produces the docx, and the original spec is removed (done 2026-12-03; it stays in history at `bb076f9`). Still to do: extend the existing design in working sessions (component boundaries and data flow are first candidates), tag every spike-dependent decision `[Spike N]` in place, add a `workflows/` folder for per-workflow design documents, and get the developer's approval of the design's completeness
- [ ] Dev environment set up before deep development: repo split for the Arena MCP, venv, CI, stub Arena MCP for tests, secrets scanning (gitleaks) before any workflow release
- [ ] Spikes 1, 2, 3, 4, 5, 6 and 7 from the spec (§9), plus a developer-side mailbox spike (can Outlook COM or Microsoft Graph read the developer's inbox, and can a notification come from somewhere other than that inbox)
- [ ] Design revised from spike findings, and the spec amended where spikes overturn it

**Foundation (provisional)**
- [ ] Arena MCP in its own repository with an opt-in write permit (`ARENA_PERMIT_FILE`), an opt-in write call log, and state under `ARENA_HOME`; this repo pins a released version
- [ ] `arena-workflows` MCP in this repo: workflow file schema and validator, runs, claims, `run.json` and `log.jsonl`, SOP text and diff review, import/export, update check and apply, change notices
- [ ] Standard document handler reaching Arena only through the Arena MCP as a client, ported from `dilon-arena-eco-creator/scripts/`
- [ ] ECO creator and ECO canceler ported to shipped workflows (the only workflows in v1)
- [ ] Utility commands: download documents, find items, SOP index with drift notices
- [ ] Gates, `build_submission`, and an Outlook draft the user reviews before sending
- [ ] Developer-side submission verification: code checks that the logs support the proposed workflow (workflow hash, steps, declared tools, call-log consistency, recomputed gates); the Claude API then drafts a changelist for a modified workflow or an evidence-backed proposal for a new one, plus a plain-words summary, posted as an issue in a **private** repo. Advisory only; it never accepts or rejects. Trigger decided after the spikes
- [ ] Release flow: manifest, definitions bundle, installer zip, GitHub release; Update and change notice on first run
- [ ] Behavior skill `dilon-arena-workflows` in the existing plugin, with the `skill_version` handshake
- [ ] Legacy per-purpose skills and document standards retired once the ECO port works
- [ ] Agent-behavior test harness phase: dry-run replay of fixed scenarios against the stub Arena MCP, asserting on the Arena MCP call log, reporting pass rates over N runs, run on demand before releasing a shipped workflow
- [ ] v1 is done when the loop closes once: a user's refined workflow is emailed to the developer, released, and received by another laptop through Update with a change notice

### Out of Scope

<!-- Explicit boundaries. -->

- Workflows beyond the ECO creator and canceler in v1 — other workflows come from users after v1, and no dedicated user-discovery phase is planned
- Releasing workflows as controlled documents in Arena — the controlled pieces are the SOPs, which workflows only read
- Live workflow sharing between peers — peers exchange exported files
- Guiding product-specific procedures (testing, assembly, inspection) — workflows cover only the Arena side
- Central usage analytics, dashboards, per-user monitoring
- Handing an in-progress run from one user to another
- Claude Code as an end-user client — end users are Claude Desktop only
- Claude API calls on user laptops — each laptop would need a key and send run logs to Anthropic before the user reviews them
- Posting submission evidence, run logs or Quality sign-off in this public repo, its issues or its release notes — Arena content must not become public
- Gating releases on the AI verification result — it informs the developer and Quality, it does not decide
- Controlled or watermarked downloads — plain copies only (developer decision)

## Context

- **Users:** at most ~10 floor operators, reviewers and engineers on their own work laptops, Claude Desktop only, no GitHub accounts. The developer uses Claude Code. Quality signs off releases by email.
- **Demand is the developer's inference.** No operator or reviewer has been asked or observed. Accepted as a known risk; the ECO port is the one validated-by-developer workflow in v1.
- **Existing code is mostly legacy.** The per-purpose skills (`dilon-arena-eco-creator`, `-eco-canceler`, `dilon-arena-document-standard-*` and `-definer`) are superseded by workflows plus the standard document interaction (§7.15) and are retired once the ECO port works. Their scripts become the document handler's implementation; their content stays in git history.
- **Design documents:** the detailed design lives in `docs/design/` as numbered section files (same layout as `MAP_Manager/docs/design`) built into a Word document by `compile.ps1`. Section numbers match the original 2026-11-25 spec (revised 2026-12-03), which was removed after translation and remains in git history at `bb076f9`. In table cells, cross-references are titled links, because the compiler's live-number links only work in paragraphs. The design document's `doc_number` and whether it is an Arena-controlled document are undecided.
- **Every feature in the spec is v1** (developer decision). Items the spec itself excludes are in REQUIREMENTS.md Out of Scope.
- **The repo is public**, as is its history. Shipped workflows will be public. Git history was scanned heuristically on 2026-12-03 and found no credentials; run a proper scanner before the first workflow release.
- **Arena specifics:** SOPs are items in the "Standard Operating Procedure" category with `WORKING` / `EFFECTIVE` / `SUPERSEDED` revisions. No sandbox environment is available to users.
- **Open decisions (record, do not guess):** the dry-run placeholder design for dependent writes; which copy seeds the new Arena MCP repo (this diverged copy or the original `~/arena-mcp`); whether Quality treats this tooling as quality-system software (ISO 13485 §4.1.6, 21 CFR 820.70(i)); how the harness treats free-text fields (form checks, user-supplied text, or mixed per field); the submission-verification trigger.
- **Assumption to confirm:** an Anthropic API key and budget exist for the verification step and the test harness.
- **Testing client gap:** the harness likely drives Claude through the API or Claude Code, not Claude Desktop, so a pass is not evidence about Desktop until spike 1 shows how scriptable Desktop is.

## Constraints

- **Platform**: Windows laptops, Python venv built by the installer, Microsoft Word for docx-to-pdf, classic Outlook for COM drafts — the target environment
- **Client**: Claude Desktop only for end users — an MCP server has no UI surface and no conversation identity, so behavior comes from tools and a behavior skill
- **Credentials**: nothing on end-user laptops holds GitHub credentials; Arena credentials stay with the Arena MCP — the workflows MCP has no Arena REST code
- **Coupling**: the two MCP servers meet only through MCP tool calls and the permit file, and share no code — each must change and be tested alone
- **Arena MCP policy**: stays a REST integration with no Dilon policy; it gains only the two generic opt-in knobs
- **Privacy**: Arena content leaves a laptop only through a submission email the user reviews first
- **Testing**: `pytest` + `respx` with no live Arena access; tests for real logic, none for skill or prompt wording or UI layout; agent-behavior checks live in the separate on-demand harness
- **Branching**: `DEV/<name>/<description>` and `BUG/<name>/<description>` PR'd against the current `REL/v*.*.*` branch; never commit directly to `master`
- **Versioning**: `VERSION.txt` and `.claude-plugin/plugin.json` kept in sync (enforced by `tests/test_version_sync.py`)

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| Workflow logic as data files plus MCP tools, with a thin behavior skill | Skill code can't reach the laptop and end users can't author skills | — Pending (spike 5) |
| Second MCP (`arena-workflows`) rather than extending the Arena MCP | Talking to Arena and managing files/runs/compilation are different jobs | — Pending |
| Arena MCP checks a permit file to enforce allowed tools | Servers can't see each other's calls; enforcement belongs where writes execute | — Pending (spike 4) |
| Local versions plus email submission instead of SharePoint and a detector | OneDrive sync can't enforce a single version; at ≤10 users the developer is the merge point | — Pending |
| GitHub Releases from the public repo for distribution | No credentials to ship; public exposure accepted by the developer | — Pending |
| Arena MCP moves to its own repository | Decouples it from this repo's layout | — Pending |
| v1 ships the ECO creator and canceler only; other workflows come from users later | Demand is unvalidated; one workflow is enough to prove the loop | — Pending |
| v1 done = the loop closes once | The loop is the product | — Pending |
| First phases: high-level design, dev environment, spikes 1–7 plus a mailbox spike, then revise the design | Spikes can overturn the spec; the design must mark spike-dependent decisions and be revised after | — Pending |
| Include spikes 5 and 6 (previously deferred 2026-12-03) | Developer reversed the deferral; spike 6 can switch the design from installer-delivered (B) to plugin-delivered (A/A′) | — Pending |
| All three utility commands are in v1 | Developer's call; first thing to cut if the schedule slips, since none is needed to close the loop | — Pending |
| Submission verification is developer-side and advisory | Avoids an API key and unreviewed Arena content leaving laptops; AI judgment on a regulated procedure must not decide | — Pending |
| Verification issues go to a private repo | This repo is public and Arena content must not become public | — Pending |
| Agent-behavior harness is its own phase, on demand | Agent output varies, so it can't be a CI gate; it reports pass rates | — Pending |
| Skip codebase mapping at init | CLAUDE.md and the spec already describe the code, and the Arena MCP is about to move | — Pending |
| The agent-behavior harness has two tiers (automated API tier, by-hand Desktop tier); the stub Arena MCP is built from behaviors recorded in the developer's sandbox (Phase 1) | The API tier gives repeatable runs but no evidence about Desktop; recording real behavior first keeps the stub from being built on guesses | — Pending (Phase 8, spike 1) |
| Verification is code-only and sets only `viable` or `needs attention`; the developer sets every later status, Quality is consulted at `accepted`, and the merge refuses anything not `in progress` (Phase 1) | A person decides what enters a release, and the order is held by code. The Claude API drafts from code-made structure only. **Refines the two verification rows above, which need the developer's update** (they still say "avoids an API key" and "private repo"; the design now uses the API on the developer's side and a private local folder) | — Pending (spike 8) |
| Each workflow has a `uuid` created at Define as its identity, and the `id` is only its name (Phase 1) | Slug IDs can collide across laptops, so an update could archive an unrelated workflow | — Pending |
| A health check ships to every user as a tool and prompt of the one behavior skill (Phase 1) | A read-only installation check with a code-made result; a second shipped skill would break the single-skill rule | — Pending |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd-transition`):
1. Requirements invalidated? → Move to Out of Scope with reason
2. Requirements validated? → Move to Validated with phase reference
3. New requirements emerged? → Add to Active
4. Decisions to log? → Add to Key Decisions
5. "What This Is" still accurate? → Update if drifted

**After each milestone** (via `/gsd-complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-12-07 after Phase 1*
