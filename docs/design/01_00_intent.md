## Intent {#sec:intent}

### Revision Note (2026-12-03) {#sec:revision-note}

Date: 2026-11-25. **Revised 2026-12-03** (see the revision note below).
Source discussion: `docs/brainstorming/learning-loop.md` (decision history
through grilling round 6; its SharePoint, redline, detector and GitHub-issue
sections are **superseded by this revision**).

The first version of this design used a shared SharePoint library, a
central redline per workflow, pseudonymous central run records, and a
promotion detector that opened GitHub issues. A review found that OneDrive
sync can't enforce "single version" (no cross-machine locking), and that at
most ten people will use this, so the machinery wasn't earning its cost.
This revision:

- **Removes** SharePoint/OneDrive, the central redline, central run records,
  pseudonymous IDs, the promotion detector, GitHub issues, the archive/
  removal gate, the `shared` trust level, trigger proposals, and the
  distinct-users gate.
- **Replaces** them with: each user has one local working version per
  workflow; when it passes its gates the user sends the developer an email
  (draft opened in Outlook) with the workflow and its run logs; the
  developer merges it and cuts a release on GitHub; users update from the
  release. *(Pending [Spike 3].)*
- **Splits** the work across **two local MCP servers**: the existing Arena
  MCP (talks to Arena only, plus two generic opt-in additions: a write-permit
  check and a write audit trail) and a new
  `arena-workflows` MCP (everything about workflows, runs and files).
  *(Pending [Spike 4].)*
- **Makes runs claimable**, so a conversation can resume a run and the Arena
  MCP can tell whether a write is permitted. *(Pending [Spike 4].)*

### What This Design Is For {#sec:intent-statement}

Dilon's Arena tooling today encodes one engineer's view of Arena: an ECO
creation skill and per-document-type standards, distributed as a Claude Code
plugin. The people who most need help with Arena — floor operators and
reviewers — work differently, use **Claude Desktop only**, and their
processes aren't known to the developer.

This design turns the tooling into a **learning loop**:

- Users define and refine **workflows** (the concrete Arena steps that
  carry out Dilon SOPs) as they work, without the developer's involvement.
- Workflows trace every step back to the SOP clauses (or documented
  practice) they implement, and detect when an SOP they depend on has a new
  effective revision.
- Usage is measured locally. When a user's workflow proves itself against
  defined gates, it is sent to the developer, who reviews it with Quality
  and releases it as a default for everyone.

The developer stays in the loop only at release. Creation, refinement and
testing happen without them.
