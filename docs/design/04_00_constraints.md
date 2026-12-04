## Constraints {#sec:constraints}

- An MCP server has no UI surface in Desktop and no conversation identity.
  Anything shown to the user is relayed by Claude.
- MCP servers cannot see each other's tool calls.
- Nothing on end-user laptops holds GitHub credentials.
- SOPs live in Arena as items in the "Standard Operating Procedure"
  category; revisions are `WORKING` / `EFFECTIVE` / `SUPERSEDED`. Example:
  SOP-00004 "Change Management", Rev 26 effective, Rev 27 working (as of
  2026-11-25); its effective revision carries a pdf (primary) and a docx.
- The Arena MCP stays a REST integration with no Dilon policy. It gets two
  generic opt-in knobs (a write-permit check and a write audit trail, [](#sec:how-pieces-fit)),
  not workflow knowledge. *(Pending [Spike 4].)*
- Tests use `pytest` + `respx` with no live Arena access (existing suite).
