### Testing {#sec:testing}

Follows the repo's `pytest` + `respx` approach and its proportionality rules:
tests for real logic, none for wording or layout.

- **Arena MCP (in its own repo):** its existing read and write tiers move
  with it, plus the write permit (refuses without a live permit, refuses a
  tool not in `allowed_tools`, refuses an environment mismatch, allows only
  `dry_run=True` under `dry_run_only`), the call log it writes (allowed and
  refused, with `context` copied), and permit-file schema validation.
  *(Pending [Spike 4].)*
- **Contract (in this repo):** a test checks that the pinned Arena MCP
  release still provides every tool and field listed in
  `contract/arena-tools-used.json`.
- **`arena-workflows`, against a stub Arena MCP:** validator rules and SOP
  currency (including recorded reviews); gate computation from `run.json`
  files; run lifecycle, claim takeover and staleness *(pending [Spike 1])*; rebuilding `run.json`
  from the log; the change-notice diff; document-handler sequences and
  resume after interruption; `find_items` shaping; `download_documents`
  naming, sanitizing and size cap; SOP index refresh and drift scan; the
  submission zip (never contains `documents\`).
- **Not tested:** MCP prompt wording, skill text, the look of the Outlook
  draft (checked by [Spike 3]).
