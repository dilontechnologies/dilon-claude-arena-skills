## Goals, Non-Goals and Anti-Goals {#sec:goals}

### Goals {#sec:goals-list}

- Any user can define, run, refine, validate, export, import and submit
  workflows from Claude Desktop.
- Every workflow step is traceable to SOP clauses or documented practice.
- A new effective SOP revision is caught before a workflow runs, and the
  workflow is reconciled to it.
- Promotion to a default is driven by measured evidence plus developer and
  Quality review.
- On a standard install (permit check on), Arena writes only happen inside
  a claimed run, within the workflow's declared tools. *(Pending [Spike 4].)*

### Non-Goals {#sec:non-goals}

- Releasing workflows as controlled documents in Arena. The controlled
  pieces are the SOPs, which workflows read.
- Sharing workflows live between peers. Peers exchange exported files.
- Guiding the performance of product-specific procedures (testing,
  assembly, inspection). Workflows cover only the Arena side ([](#sec:workflow-scope)).
- Central usage analytics, dashboards, or per-user monitoring.
- Handing an in-progress run from one user to another.
- Supporting Claude Code as an end-user client.
- Defining a build order (deferred; see [](#sec:deferred)).

### Anti-Goals {#sec:anti-goals}

(failure even if it technically works)

- An unreviewed AI judgment becoming everyone's practice. (A user's own
  unreviewed AI-assisted refinement affects only that user's copy.)
- A user's local variant silently replacing a released default.
- Arena content (part numbers, ECO text, design details) leaving a laptop
  without the user seeing it first. The only path out is a submission email
  the user reviews before sending.
- Workflows that bypass Arena's own change routing and approvals.
