## Concepts {#sec:concepts}

- **SOP** — controlled procedure in Arena. Read live, never copied.
- **Workflow** — a repeatable way of changing Arena (defined in [](#sec:workflow-scope)),
  stored as a YAML file: the steps performed in Arena, the SOPs and clauses
  each step implements, the documents it produces, and which Arena tools it
  may call.
- **Trust level**
  - `shipped` — released by the developer after review and Quality sign-off;
    arrives through a GitHub release.
  - `local` — anything on the user's laptop that isn't shipped: their own
    workflow, their refinement of a shipped one, or an imported file. Used
    for real work, labeled "unreviewed" on every run. May write to
    production Arena once it has been through **the interview**: Define's
    plain-words review and a passing dry run (for an imported file, the
    import preview, the coverage report and a passing dry run on this
    laptop). *(DECIDED by the developer, pending [Spike 4]; the imported-file condition is
    Claude's call.)*
- **Working version** — each user has at most **one** version of a workflow
  in use: the shipped version, or their single local version (which, if it
  refines a shipped workflow, carries `base: <id>@<shipped version>`).
- **Run** — one execution of one workflow revision by one user, kept in a
  durable run folder.
- **Claim** — the lock that makes one run the active run on a laptop.
- **Refinement** — any change to a workflow document. Creates a new
  revision and resets its gates.
- **Gates** — local thresholds that tell the user a workflow is ready to
  send to the developer ([](#sec:gates-submission)).
- **Submission** — an email draft carrying the workflow, its metrics and its
  run logs to the developer. *(Pending [Spike 3].)*

### What a Workflow Is, and Isn't {#sec:workflow-scope}

A workflow is a **repeatable way of changing Arena**: a defined sequence of
steps that create, update, attach, route, release or close Arena records
(changes, items, files, quality processes) and the documents attached to
them, traced to the SOPs that govern that record-keeping. A step belongs in
a workflow only if it acts on Arena or collects what an Arena action needs
(an item number, a lot, a file from the user).

**In scope** — general Arena interactions that don't depend on the product:

- create an ECO / Deviation / Admin Correction, or cancel one;
- release a controlled document revision;
- upload verification or validation evidence to an item or change;
- open or close a nonconformance record.

**Not workflows** — performing the work itself:

- running a test, an assembly or manufacturing procedure, or an inspection;
- judging whether a result passes;
- anything specific to one product.

Those procedures are described in controlled Arena documents (WI, FTP, QCP)
and carried out outside Arena. A workflow may take their **results** as
input (the completed test record to upload) but never guides how they are
performed, and Claude never decides whether a result passes — the user
states it. In this spec, "procedure" means the work done outside Arena and
"workflow" means the Arena side of it.

Consequences, enforced in the design:

- **Workflows are general across products.** Product-specific things (item
  numbers, lots, test data) are run-time inputs, never written into the
  workflow. The validator warns when guidance names a specific item number.
- **Every workflow writes to Arena and ends in an Arena state**, so its
  outcome can always be checked by code ([](#sec:run)). A request that only reads
  from Arena isn't a workflow: Claude answers it with the Arena MCP's read
  tools, with no run and no claim. Reading from Arena and saving to the
  laptop (downloading documents) is likewise not a workflow; it is a utility
  command ([](#sec:download-documents)), as is searching for items ([](#sec:search-items)).
- **SOP scope** means the clauses about what is done and recorded in Arena.
  Clauses about performing the physical work are `out_of_scope_clauses`.
- **Document sections** ([](#sec:document-interaction)) describe structure that is the same across
  products, such as a form or report template. The product-specific content
  of a given document is supplied by the user at run time; the workflow
  never authors it. *(Claude's call: this narrows the earlier "workflows
  define the document structure" decision to general structure.)*
