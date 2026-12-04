### Migration {#sec:migration}

- **First: move the Arena MCP to its own repository** (DECIDED), keeping
  history (`git filter-repo` over `arena_mcp/` and its tests). The new repo is
  seeded from this copy: the original `~/arena-mcp` has no history and
  identical code ([](#sec:how-pieces-fit)). The old ECO
  scripts keep their `_arena_import.py`, which imports `arena_mcp_server` by a
  path inside this repo and so stops working after the move; they are
  archived next and the archive is reference only.
- `dilon-arena-eco-creator` and `dilon-arena-eco-canceler` are ported to
  shipped workflows. The ports are developer-authored, so gates are waived,
  but they go through the normal path: dry run, Quality email sign-off,
  release. *(Claude's call.)*
- **Second: archive the old skills** (DECIDED). Right after the Arena MCP has
  moved, the old per-purpose skills under `skills/` (`dilon-arena-eco-creator`,
  `-eco-canceler`, the document standards) move to `archive/` together with
  `tests/eco_creator_scripts/`, and `pytest` skips `archive/`. The folder lies
  outside `skills/`, so nothing in it is delivered. The document handler's
  code is *copied* out of the archived scripts when it is written in
  `arena-workflows` ([](#sec:what-ships)). The developer is the only current
  user of those skills; an ECO needed before the port is done is run by
  pointing Claude Code at the archived skill by hand. Until the behavior
  skill ships, the plugin delivers no skills, which is harmless while the org
  marketplace is not live. This step also updates the descriptions in
  `plugin.json` and `marketplace.json`, which still say "ECO creation", to
  describe the behavior skill; the plugin name `dilon-arena-skills` stays, so
  the org marketplace entry is not broken. *(Unchecked: that a plugin with no skills loads
  cleanly in Claude Code. Pending [Spike 5], deferred (developer's decision 2026-12-03).)*
- **Delete the archive** (DECIDED) in one ordinary commit, only once the
  ported ECO workflow has passed its dry run and Quality's email sign-off and
  has been released. The content stays in git history.
- The **plugin and marketplace stay**: they become the delivery vehicle for
  the behavior skill ([](#sec:entry-points)), keeping the `VERSION.txt` /
  `plugin.json` sync test.
  *(Pending [Spike 5], deferred (developer's decision 2026-12-03).)*
- `dilon-arena-document-standard-*` and `-definer` are retired. The
  common rules become the standard document interaction; PL/RE's reissue
  rule moves into it; category and association knowledge informs the
  ported workflows' document definitions.
