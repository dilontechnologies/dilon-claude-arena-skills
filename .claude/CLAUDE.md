<!-- GSD:project-start source:PROJECT.md -->

## Project

**Dilon Arena Workflow Learning Loop**

An evolution of Dilon's Arena PLM tooling from one engineer's ECO skill into a **learning loop**. Users (at most ~10 floor operators, reviewers and engineers, Claude Desktop only) define, run and refine **workflows** — the Arena-side steps that carry out Dilon SOPs, traced clause-by-clause to those SOPs — without the developer. A workflow that proves itself is emailed to the developer, reviewed with Quality, and released as a default for everyone through GitHub.

Two local MCP servers do the work: the existing Arena MCP (Arena REST only, plus a generic write-permit check and write call log) and a new `arena-workflows` MCP (workflow files, validation, runs and claims, document handling, SOP review, submission, updates). The design source is `docs/design/` (translated from the 2026-11-25 spec, revised 2026-12-03), treated as a **hypothesis** until the spikes finish.

**Core Value:** A non-developer at Dilon can run an Arena change process from Claude Desktop with writes controlled and traceable to the SOP, without the developer present.

### Constraints

- **Platform**: Windows laptops, Python venv built by the installer, Microsoft Word for docx-to-pdf, classic Outlook for COM drafts — the target environment
- **Client**: Claude Desktop only for end users — an MCP server has no UI surface and no conversation identity, so behavior comes from tools and a behavior skill
- **Credentials**: nothing on end-user laptops holds GitHub credentials; Arena credentials stay with the Arena MCP — the workflows MCP has no Arena REST code
- **Coupling**: the two MCP servers meet only through MCP tool calls and the permit file, and share no code — each must change and be tested alone
- **Arena MCP policy**: stays a REST integration with no Dilon policy; it gains only the two generic opt-in knobs
- **Privacy**: Arena content leaves a laptop only through a submission email the user reviews first
- **Testing**: `pytest` + `respx` with no live Arena access; tests for real logic, none for skill or prompt wording or UI layout; agent-behavior checks live in the separate on-demand harness
- **Branching**: `DEV/<name>/<description>` and `BUG/<name>/<description>` PR'd against the current `REL/v*.*.*` branch; never commit directly to `master`
- **Versioning**: `VERSION.txt` and `.claude-plugin/plugin.json` kept in sync (enforced by `tests/test_version_sync.py`)

<!-- GSD:project-end -->

<!-- GSD:stack-start source:STACK.md -->

## Technology Stack

Technology stack not yet documented. Will populate after codebase mapping or first phase.
<!-- GSD:stack-end -->

<!-- GSD:conventions-start source:CONVENTIONS.md -->

## Conventions

Conventions not yet established. Will populate as patterns emerge during development.
<!-- GSD:conventions-end -->

<!-- GSD:architecture-start source:ARCHITECTURE.md -->

## Architecture

Architecture not yet mapped. Follow existing patterns found in the codebase.
<!-- GSD:architecture-end -->

<!-- GSD:skills-start source:skills/ -->

## Project Skills

No project skills found. Add skills to any of: `.claude/skills/`, `.agents/skills/`, `.cursor/skills/`, `.github/skills/`, or `.codex/skills/` with a `SKILL.md` index file.
<!-- GSD:skills-end -->

<!-- GSD:workflow-start source:GSD defaults -->

## GSD Workflow Enforcement

Before using Edit, Write, or other file-changing tools, start work through a GSD command so planning artifacts and execution context stay in sync.

Use these entry points:
- `/gsd-fast` for a trivial task inline, with no subagents and no PLAN.md
- `/gsd-quick` for small fixes, doc updates, and ad-hoc tasks
- `/gsd-debug` for investigation and bug fixing
- `/gsd-execute-phase` for planned phase work

Do not make direct repo edits outside a GSD workflow unless the user explicitly asks to bypass it.
<!-- GSD:workflow-end -->

<!-- GSD:profile-start -->

## Developer Profile

> Profile not yet configured. Run `/gsd-profile-user` to generate your developer profile.
> This section is managed by `generate-claude-profile` -- do not edit manually.
<!-- GSD:profile-end -->
