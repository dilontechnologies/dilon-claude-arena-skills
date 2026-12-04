### Standard Document Interaction {#sec:document-interaction}

The default way the agent handles any document in Arena, implemented as
code in the `arena-workflows` MCP's document handler, which reaches Arena
only through the Arena MCP (below). *(Pending [Spike 7].)* A workflow says *what* goes in the
document; the standard says *how* it gets into Arena.

- **Naming:** file `name` `<Item Number> Rev <Revision>.<ext>`; file
  `title` `<Item Number> <Item Name>`.
- **Revision scheme:** full releases numeric (`"00"`, `"01"`, ...);
  prototype releases `<next>-<letter>`.
- **Files:** whatever the workflow's document produces. Default
  docx (non-primary) + pdf (primary) when compiled from Dilon markdown; a
  workflow with `compile: none` uploads the files it names (e.g. xlsx,
  `.drawio` + exported pdf).
- **Mechanics:** reuse existing Arena file records (Update Edition) rather
  than creating new ones; ask the user before creating any new Arena object;
  verify documents before submission.
- **The one exception — PL/RE reissue:** once a completed report exists
  against a Test Plan, the next issue is a **new item** under the same base
  number with a sequence suffix (`PL-00004` -> `PL-00004-01`;
  `RE-00023` -> `RE-00023-02`), not a new edition.
- **Per workflow, not in the standard:** file category and Affected-Items
  associations. At run time the user may add extra associations.

**All Arena access goes through the Arena MCP — DECIDED (developer; pending [Spike 7]).** The
`arena-workflows` MCP contains no Arena REST code, imports nothing from the
Arena MCP's package, and holds no Arena credentials. Whenever it needs
Arena, it calls the Arena MCP's tools as an **MCP client**: it starts the
Arena MCP as a child process over stdio (the launch command comes from
`config.yaml`, written by the installer) and keeps one session open. Reads
(SOP currency, SOP text, GUID resolution, outcome checks, document
verification) and writes (document sequences) all go this way. This does two
things: the permit check sees every write, and the two servers stay
decoupled, so each can change and be tested on its own, with the Arena MCP's
tool names and result shapes as the only interface. The handler's writes are
the same tools Claude would call, so they must be in the step's
`write_tools` and the handler needs no allowlist exemption. *(Correction: an
earlier draft said one MCP server can't call another. It can, as a client.)*

The handler does the deterministic work in code: it resolves GUIDs,
computes file names, revision numbers and the file-attach decision, then
makes the writes in order through the Arena MCP (create the file record,
upload content, attach to the item, add to the change, submit), checks each
result, and verifies the finished documents by reading Arena. Each call is
recorded in the run log, so an interrupted sequence resumes at the first
call not yet done. In a dry run its write calls are made with
`dry_run=True` and nothing is sent. *(Pending [Spike 4].)* A validator that reads through the Arena
MCP itself, rather than trusting revisions Claude relays, stays
deterministic.

*Costs of this decision:* two Arena MCP processes run on a laptop (the one
Desktop launches and the handler's child), each with its own token and its
own in-memory copy of the active Arena environment. *(Pending [Spike 7].)*
The claim records the
environment and the permit check refuses a write when they differ; the
`arena-workflows` MCP restarts its child at `start_run`, so it picks up any
environment switch. The Arena MCP's tool names and result shapes become a
contract: its tests must keep them stable, and `arena-workflows` is tested
against a stub Arena MCP. Because the two now live in different repos,
`contract/arena-tools-used.json` in this repo lists the Arena MCP tools and
result fields `arena-workflows` relies on. When it starts its child, it
checks the child's version and tool list against that file and refuses runs
with a clear message on a mismatch. The child starts on first need
([](#sec:how-pieces-fit)), so a mismatch is reported at first use, never at
server start-up.

**The handler declares the write tools it needs.** For each document action
(create the file record, upload content, update an edition, attach to the
item, add to the change, create item connections, submit) the handler has a
fixed list of the Arena MCP write tools it will call. Define step 6 takes
the union of those lists for each document step and puts it in the step's
`write_tools` itself, showing it in plain words; Claude never infers them.
Otherwise the permit check would refuse the handler's own calls halfway
through a sequence. *(Claude's call, pending [Spike 7].)*

**Documents produced by one workflow, released by another — DECIDED:**
generic workflows like the ECO don't define the documents they release. A
document's definition (category, associations, and any type-specific rules
such as "Test Plans are never prototype-released") belongs to the
**workflow that produced it**. The ECO workflow uses that producer's
definition when one exists; otherwise it falls back to the general
principles above and asks the user for whatever the principles don't cover.

How the definition travels with the document *(Claude's call)*: the
producing workflow writes a `document_definition` block — producer workflow
ID and version, file category, associations, type-specific rules — into the
Dilon markdown YAML front matter of the source it creates. The document
handler reads it at release time. Documents written outside any workflow, or
whose markdown source isn't available at release time (the ECO process
already allows that), have no block and take the fallback — expect the
fallback to be common.

In the schema, a generic workflow's document entry uses
`item: from_input` and `definition: from_producer` instead of fixed
`file_category` / `associations`.

The existing `dilon-arena-eco-creator/scripts/` become this handler's
implementation. The computing and verifying scripts (GUID resolution,
revision numbering, file-attach decision, lifecycle-phase lookup, document
verification, docx->pdf) port as they are, with their Arena reads going
through the Arena MCP. The scripts that write today (`submit_change.py`,
`sync_item_connections.py`) currently import the server module and call
Arena with their own authentication; they are rewritten to make the same
calls through the Arena MCP. *(Pending [Spike 7].)*
