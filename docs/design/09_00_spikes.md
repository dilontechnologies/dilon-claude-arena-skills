## Spikes and Facts Needed Before Building {#sec:spikes}

**Spikes** (each is a throwaway test; none should produce product code):

#. **[Spike 1] Desktop behavior:** are server `instructions` honored; do MCP prompts
   appear in the prompt picker; does Desktop run one server process shared by
   all chats or one per chat. (The claim design works either way, but the
   answer sets the heartbeat and takeover behavior.)
#. **[Spike 2] SOP clause extraction:** pull SOP-00004 Rev 26 and Rev 27 through
   `get_file_content` and recover clause numbers and headings from the docx.
   Auto-numbered Word headings often don't appear in extracted text.
#. **[Spike 3] Outlook COM:** create and display a draft with an attachment from a
   server process launched by Claude Desktop.
#. **[Spike 4] Permit check:** prove a wrapped write tool refuses without a claim and
   allows `dry_run=True` under a dry-run claim; then walk a dry ECO release
   through the handler with placeholders ([](#sec:run)).
#. **[Spike 5] [DEFERRED: not run now, developer's decision 2026-12-03] Plugin from
   an org marketplace driving the local MCP** (needs the org
   Owner): put a trivial test plugin in a **test** marketplace repo; its one
   skill says "call `whoami` on the Arena MCP and report the result." The
   Owner adds that repo as an org marketplace with auto-sync on. Confirm: it
   installs as Required; the skill appears in the Chat tab, triggers on its
   description, and calls the local tool; then push a changed version and
   time how long members take to receive it.
#. **[Spike 6] [DEFERRED: not run now, developer's decision 2026-12-03] Installing
   the MCP servers with the plugin:** full test plan and
   decision table in [](#sec:plugin-install-test-plan). The developer reports that plugins bundle an MCP
   server properly, and this Claude Code session shows plugin-bundled
   servers working, but that isn't yet shown for Claude Desktop's Chat tab or
   for *this* server (Python; local disk, Word and Outlook COM, Arena
   credentials). **Until [](#sec:plugin-install-test-plan) passes, the design assumes the installer
   delivers the servers (Design B, [](#sec:what-ships)).**
#. **[Spike 7] Arena MCP as a child of `arena-workflows`** ([](#sec:document-interaction)): with the MCP Python
   SDK's stdio client, start the Arena MCP from a server process that
   Claude Desktop launched on Windows; make a read call and a `dry_run=True`
   write call; confirm the permit check and the call log see them; kill the
   child and confirm the parent restarts it; confirm two Arena MCP processes
   don't interfere through the token or the persisted environment state.
#. **[Spike 8] Developer inbox and notification:** can the developer's inbox
   be read by Outlook COM or Microsoft Graph; and what, other than that
   inbox, can notify the developer that a submission is waiting.
   *(Added 2026-12-04 as a developer-side spike that is not in the
   2026-11-25 spec.)*
