### Validate Workflow {#sec:validate-workflow}

A tool in the `arena-workflows` MCP (`validate_workflow`), deterministic
code, called before Run, Define-save, Export, Import, refinement saves,
submission and release.

#. **Syntax:** the rules in [](#sec:workflow-file-format).
#. **SOP currency:** each SOP in `sops:` against its current EFFECTIVE
   revision. Newer effective -> divert to SOP review, unless `sop-reviews\`
   holds a no-impact review for that revision. Newer WORKING ->
   informational note only.
#. **Coverage report:** every in-scope clause against the steps that cover
   it, uncovered clauses, and steps with no SOP basis. Deterministic output;
   included in every submission ([](#sec:gates-submission)). *(Pending [Spike 2].)*

#### SOP Index {#sec:sop-index}

A cached list of the SOPs in Arena, kept current from Arena itself, so the
rest of the system can reason about SOPs without a live lookup every time.

**Where it lives, and what it is.** Not in the skill: a plugin is static
content that syncs on its own schedule, and an index that is out of date is
worse than none. It lives on each laptop (`.dilon-arena\sop-index.json`),
built by the `arena-workflows` MCP from Arena through the Arena MCP ([](#sec:document-interaction)).
The skill's instructions tell Claude to consult it. It is a cache and an
accelerator, **never the source of truth**: `validate_workflow` and SOP
review still read Arena live ([](#sec:validate-workflow), [](#sec:sop-review)), so a stale index can delay a
warning but can't make a workflow pass.
*(Claude's call, pending [Spike 5], deferred (developer's decision 2026-12-03).)*

**Contents, per SOP:** item number, title, item GUID, the effective revision
(revision and effective date), the working revision if there is one, the
status of each revision, and `checked_at`. That is all: the index is a list
of what exists. It never downloads SOP files or reads their text.

**How it is built.** Find the Standard Operating Procedure category by name,
page through `search_items` over it, then `get_item_revisions` per SOP to
separate the effective revision from a working one. A full refresh costs
about one call per SOP plus the search pages, which counts against Arena's
API quota; the builder paces it and refreshes incrementally where Arena's
modified times allow.

**When it refreshes**

- at server start, when it is older than 24 hours, in the background and
  never blocking;
- while the server runs, every 24 hours (configurable);
- at `start_run`, live, for the SOPs that workflow pins;
- on request ("refresh the SOP index").

Whenever the index is shown or used it states how old it is.

**What uses it**

- **Define** (step 3) searches it by topic to propose SOPs, then reads the
  chosen SOP's text live.
- **Validate** pre-checks each `sops:` pin against it and warns when a pinned
  SOP no longer exists or is no longer effective. The authoritative check is
  still live.
- **Proactive drift scan.** After each refresh the server compares every
  workflow's `sops:` pins (shipped and local) with the index. When an SOP's
  effective revision has moved, `list_workflows` returns an `sop_notice`
  ("SOP-00004 Rev 27 became effective on `<date>`; these workflows will need
  an SOP review: ..."), which the skill tells Claude to relay at the start
  of the conversation, like the update notice. Users hear about a change
  before a run diverts, not during it.
  *(Pending [Spike 5], deferred (developer's decision 2026-12-03).)*
- **Developer-side report.** The same scan, run in Claude Code over the
  shipped workflows only, tells the developer which shipped workflows are
  behind a changed SOP, so a reconciled version can be released before each
  user runs their own review ([](#sec:risks)).
- **Commands:** `find_sops(query)` and `refresh_sop_index`, the "SOP index"
  entry point ([](#sec:entry-points)).

**Not in the index:** SOP files, SOP text or clause outlines (read live only
when Define or SOP review needs them, [](#sec:define), [](#sec:sop-review)), and anything from
workflows.
