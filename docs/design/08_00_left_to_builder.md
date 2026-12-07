## Left to the Builder {#sec:left-to-builder}

- Module layout of `arena-workflows` in this repo and of the Arena MCP in
  its own; tool signatures, error shapes.
- Packaging the Arena MCP as a Python package (project file, entry point, a
  wheel attached to each of its releases) and how the installer installs the
  pinned version into the venv, so no submodule is needed.
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- The Inno Setup script, the CI wheelhouse build (pinned, hash-checked wheels)
  and the silent install of the bundled Python into its private folder.
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- The vendored document compiler (`dilon-tools@2.0.3`) must accept an explicit
  pandoc path from `config.yaml`. It is refreshed from `dilon-tools` only by the
  developer's deliberate update, with `vendored_from` recording the version.
- The Credential Manager entry naming and `keyring` backend for the Arena MCP's
  credential store, and how `save_as` stores a secret there.
- JSON Schema (or equivalent) for the workflow file ([](#sec:workflow-file-format)) and the claim
  file ([](#sec:how-pieces-fit)), with a version field on both.
- How the permit check is attached to write tools (wrapping `mcp.tool`
  registration in `server/core.py` is the likely route) and how it
  classifies `audit_pack_*` and snapshot tools. *(Pending [Spike 4].)*
- How `arena-workflows` starts and supervises its child Arena MCP (launch
  command from `config.yaml`, startup time, per-call timeouts, restart on
  failure and at `start_run`, stdio hygiene on Windows), using the MCP
  Python SDK's client. *(Pending [Spike 7].)*
- Claim heartbeat interval and staleness threshold. *(Pending [Spike 1].)*
- Outlook COM draft creation and the `mailto:` fallback. *(Pending [Spike 3].)*
- Release download, hash verification, and the definitions-bundle layout.
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- Text extraction libraries for docx/pdf and the diff algorithm, as long as
  clause numbers and headings are preserved. *(Pending [Spike 2].)*
- How trigger overlap is measured for the validator warning and the
  duplicate check.
- Run-folder pruning policy.
- How a name clash is resolved on a laptop: a local workflow with the same
  `id` as a newly shipped one but a different `uuid` ([](#sec:workflow-file-format)).
  Also how an imported file's `uuid` is handled, and whether `update-state.json`
  is keyed by `id` or `uuid`.
- The developer-side tools' internals ([](#sec:verification)): the intake
  index schema, the shape of the verification report, and how the waiting list
  shows reminders and waiting time.
- Exact MCP prompt wording. *(Pending [Spike 1].)*
