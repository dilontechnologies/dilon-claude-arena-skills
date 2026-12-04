### Testing {#sec:testing}

Follows the repo's `pytest` + `respx` approach and its proportionality rules:
tests for real logic, none for wording or layout.

- **Arena MCP (in its own repo):** its existing read and write tiers move
  with it, plus the write permit (refuses without a live permit, refuses a
  tool not in `allowed_tools`, refuses an environment mismatch, allows only
  `dry_run=True` under `dry_run_only`), the call log it writes (allowed and
  refused, with `context` copied), and permit-file schema validation
  *(pending [Spike 4])*; and the credential store (secrets read from
  Credential Manager, none written to the environment files).
- **Contract (in this repo):** a test checks that the pinned Arena MCP
  release still provides every tool and field listed in
  `contract/arena-tools-used.json`. Fetching that release needs the CI access
  token for the private Arena MCP repository, in the test job as well as the
  release build ([](#sec:how-pieces-fit)).
- **`arena-workflows`, against a stub Arena MCP:** validator rules and SOP
  currency (including recorded reviews); gate computation from `run.json`
  files; run lifecycle, claim takeover and staleness *(pending [Spike 1])*; rebuilding `run.json`
  from the log; the change-notice diff; document-handler sequences and
  resume after interruption; `find_items` shaping; `download_documents`
  naming, sanitizing and size cap; SOP index refresh and drift scan; the
  submission zip (never contains `documents\`); start-up voiding of a permit
  that matches no live claim; the log size cap dropping the oldest records
  first; the submission size check; the send tool's limits (fixed recipient,
  one send per zip, a `submitted` event); the five-day connection warning;
  and the all-or-nothing swap of `shipped\`.
- **Developer intake tool (Phase 12):** hash verification and mismatch
  flagging, duplicate detection, and extraction against crafted zips that try
  to write outside the target folder. *(Pending [Spike 8].)*
- **Release tooling (in this repo):** manifest generation, the hash checks,
  the definitions-version guard and the `requires_server` check, run against
  fixture release trees. The `setup.exe` itself is not tested automatically;
  the developer runs it on a clean laptop or virtual machine before a release
  is sent ([](#sec:updates)). *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Not tested by `pytest`:** MCP prompt wording, skill text (checked by the
  on-demand harness before a release that changes the skill,
  [](#sec:entry-points)), the look of the Outlook draft (checked by [Spike 3]).
