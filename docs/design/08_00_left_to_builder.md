## Left to the Builder {#sec:left-to-builder}

- Module layout of `arena-workflows` in this repo and of the Arena MCP in
  its own; tool signatures, error shapes.
- Packaging the Arena MCP as a Python package (project file, entry point, a
  wheel attached to each of its releases) and how the installer installs the
  pinned version into the venv, so no submodule is needed.
- JSON Schema (or equivalent) for the workflow file ([](#sec:workflow-file-format)) and the claim
  file ([](#sec:how-pieces-fit)), with a version field on both.
- How the permit check is attached to write tools (wrapping `mcp.tool`
  registration in `server/core.py` is the likely route) and how it
  classifies `audit_pack_*` and snapshot tools.
- How `arena-workflows` starts and supervises its child Arena MCP (launch
  command from `config.yaml`, startup time, per-call timeouts, restart on
  failure and at `start_run`, stdio hygiene on Windows), using the MCP
  Python SDK's client.
- Claim heartbeat interval and staleness threshold.
- Outlook COM draft creation and the `mailto:` fallback.
- Release download, hash verification, and the definitions-bundle layout.
- Text extraction libraries for docx/pdf and the diff algorithm, as long as
  clause numbers and headings are preserved.
- How trigger overlap is measured for the validator warning and the
  duplicate check.
- Run-folder pruning policy.
- Exact MCP prompt wording.
