### Migration {#sec:migration}

- **First: move the Arena MCP to its own repository** (DECIDED), keeping
  history (`git filter-repo` over `arena_mcp/` and its tests). Open: it was
  originally copied from `~/arena-mcp`; whether to seed the new repo from
  this copy (which has diverged) or from the original is undecided. Until the
  old skill scripts are retired, `skills/dilon-arena-eco-creator/scripts/
  _arena_import.py`, which imports `arena_mcp_server` by a path inside this
  repo, is changed to import the installed package so the current ECO
  process keeps working.
- `dilon-arena-eco-creator` and `dilon-arena-eco-canceler` are ported to
  shipped workflows. The ports are developer-authored, so gates are waived,
  but they go through the normal path: dry run, Quality email sign-off,
  release. *(Claude's call.)*
- Once the ECO port works, the old per-purpose skills under `skills/`
  (`dilon-arena-eco-creator`, `-eco-canceler`, the document standards) are
  retired (content stays in git history). Not before, so there is always a
  working ECO process. The **plugin and marketplace stay**: they become the
  delivery vehicle for the behavior skill(s) ([](#sec:entry-points)), keeping the
  `VERSION.txt` / `plugin.json` sync test.
  *(Pending [Spike 5], deferred (developer's decision 2026-12-03).)*
- `dilon-arena-document-standard-*` and `-definer` are retired. The
  common rules become the standard document interaction; PL/RE's reissue
  rule moves into it; category and association knowledge informs the
  ported workflows' document definitions.
