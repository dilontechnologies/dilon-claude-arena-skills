## Design {#sec:design}

### How the Pieces Fit {#sec:how-pieces-fit}

Two local MCP servers run on each laptop, launched by Claude Desktop. The
Arena MCP lives in **its own repository** (DECIDED). `arena-workflows` lives
in **this repo**, with the skill and the installer, because it holds the code
this repo depends on (DECIDED). They share the laptop's Python environment,
which the installer builds, but **neither imports code from the other**: they
meet only through MCP tool calls and the permit file.
*(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*

![Components, boundaries and the three flows: run (1.x), submission (2.x) and release (3.x). Grey elements are outside this design.](diagrams/png/learning_loop_overview.png){#fig:learning-loop-overview}

```text
Claude Desktop
   |                                   |
   v                                   v
arena-workflows MCP (new)         Arena MCP (existing, + permit check)
 - workflow files, validator       - Arena REST tools only
 - runs, claims, logs              - write tools refuse unless the
 - SOP text + diff                   active claim permits them
 - document handler, compiler
 - import / export / submission
 - update check
   |   writes                          ^  reads
   +--> %USERPROFILE%\.dilon-arena\active-claim.json
```

**The permit file is the contract between the two servers.** The Arena MCP
defines it, generically: it knows nothing about workflows, runs or steps.
`arena-workflows` keeps its own claim state in `active-claim.json` ([](#sec:run)) and
regenerates the permit file, `%USERPROFILE%\.dilon-arena\permit.json`,
whenever the claim changes. The Arena MCP learns the file's path from the
environment variable `ARENA_PERMIT_FILE`. The schema is versioned and
**owned by the Arena MCP's repository**; this repo keeps a pinned copy and
validates what it writes against it (`vendored_from: arena-mcp@<version>`).
Fields:

- `schema`: the version;
- `allowed_tools`: the write tools permitted right now: only the current
  step's `write_tools`, and none when the run has no current step ([](#sec:run));
- `dry_run_only`: true when writes may only be previewed *(pending [Spike 4])*;
- `environment`: the Arena environment writes must target;
- `expires_at`: a UTC time after which the permit is void. The owner renews
  it on every step (default window 30 minutes), so if the owner dies the
  permit lapses by itself;
- `log_dir`: where the call log goes (below);
- `context`: opaque key/values that the Arena MCP copies into every log
  line without interpreting them (`arena-workflows` puts the run ID and
  step ID here).

**Arena MCP changes.** Three opt-in features, generic, in the same family as
the existing `dry_run` and `snapshot_first` knobs. None is on unless an
environment variable turns it on.

*Write permit* (`ARENA_PERMIT_FILE`). Every write tool first reads the
permit file *(Pending [Spike 4].)*:

- A tool is a **write** unless its name starts with `get_`, `list_`,
  `search_`, or is `whoami` — the same rule `tests/test_read_tools.py`
  already uses. The builder classifies `audit_pack_*` and snapshot tools.
- No permit file, an unreadable one, or an expired one -> refuse.
- Tool not in `allowed_tools` -> refuse.
- Arena environment differs from `environment` -> refuse.
- While a permit is live, environment-changing tools (`set_environment`,
  `switch_environment`, `delete_environment`) and `restore_from_snapshot`
  are refused.
- With `dry_run_only`, a write tool is allowed only when called with
  `dry_run=True` (the Arena MCP's existing preview), so each write a run
  *would* make is reported without being sent. *(Claude's call, pending [Spike 4].)*
- Reads are never restricted by the Arena MCP. `read_tools` in the workflow
  is declared for the import preview and documentation.

*Call log* (`ARENA_CALL_LOG_DIR`, or `log_dir` in a live permit file, which
wins). It appends one JSON line per write-tool attempt, allowed or refused,
to `arena-writes.<pid>.jsonl` in that directory, copying `context` from the
permit file into each line. Reads aren't logged unless
`ARENA_CALL_LOG_LEVEL=all`. It is independent of the permit: it can be on
without one (for example, to log an engineering install's calls to a fixed
folder). The Arena MCP has **no call log today**; this adds one. *(DECIDED;
see "Where the Arena call record comes from" in [](#sec:run-record).)*

*Credential store* (an environment variable turns it on). The Arena MCP reads
its Arena credentials from Windows Credential Manager, one entry per Arena
environment, instead of from files. `environments.local\<name>.json` then
holds only non-secret fields (`token_url`, `api_base` and the like), and
`set_environment(..., save_as=...)` stores the secret in Credential Manager,
not in the file. It is generic and carries no Dilon policy. It adds a pinned
`keyring` dependency. Credential Manager encrypts at rest and ties the secret
to the user's Windows login, but any program running as that user can still
read it ([](#sec:risks)). *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*

*Decoupling from this repo.* DECIDED: the Arena MCP moves to **its own
repository**. It takes everything it needs from environment variables and its
own directory, never from this repo's layout. `ARENA_HOME` (default
`%USERPROFILE%\.arena-mcp`) holds its non-secret settings, `environments.local\`,
active-environment state and `snapshots\`, instead of the install root.

*The Arena MCP's own repository.* It is a **private** Dilon repository,
seeded from this one with `git filter-repo` over `arena_mcp/` and its tests,
which keeps its history; the original `~/arena-mcp` has no history and
identical code, so it adds nothing. It follows the same governance and checks
as this repo: the branch model, a version file, CI that runs `pytest` with
`respx`, and the version checks. It has no installer and no plugin. Its
version file is edited in a pull request, and the version is tagged only when
that merges to its `master`, as in this repo; the release workflow then
attaches a built wheel to the release. This repo's
release build fetches that wheel with a CI access token ([](#sec:updates)).
*(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*

*The pin.* The Arena MCP version this repo records (`arena_mcp_version`,
which CI copies into `manifest.json`) changes only by a deliberate commit from
the developer, made after this repo's tests pass against that Arena MCP
release. It never tracks the latest release automatically.
*(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*

The installer sets `ARENA_PERMIT_FILE` for the Arena MCP entries it
registers and records `permit_check: on` in `config.yaml`. An engineering
install may leave it off (`permit_check: off`); runs on such an install are
marked `counts_toward_gates: false`, because their write record would rest on
Claude's own reports. *(Claude's call, pending [Spike 6], deferred (developer's decision 2026-12-03).)*

The Arena MCP does not manage workflows or talk to the `arena-workflows`
MCP. It reads the permit file and appends to the log directory it is given.

**All Arena access goes through the Arena MCP's tools** ([](#sec:document-interaction)). The
`arena-workflows` MCP reaches it as an MCP client, has no Arena REST code
or credentials of its own, and imports nothing from it. *(Pending [Spike 7].)*
The permit file is
a versioned **data** contract (a JSON Schema owned by the Arena MCP repo),
not shared code.

**`arena-workflows` at start-up, and its own log.**

- **Start-up.** It answers Claude Desktop at once, and its start-up work runs
  in the background after that: the update check ([](#sec:updates)), the SOP
  index refresh when the index is older than 24 hours ([](#sec:sop-index)),
  and the outcome and abandonment checks of open runs ([](#sec:run)). The
  child Arena MCP starts on first need and restarts at `start_run`
  ([](#sec:document-interaction)); a version or tool-list mismatch in the
  child is reported at first use, never at start-up. No permit file is
  written until a claim exists. *(DECIDED, pending [Spike 7]; the update check is pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **A leftover permit.** At start-up, and again whenever a claim is taken
  over, the server voids any permit file that does not match a live claim it
  owns, so a crash cannot leave writes permitted for a dead run.
  *(DECIDED.)*
- **Its own log.** Each process writes diagnostics to its own file,
  `%USERPROFILE%\.dilon-arena\logs\server.<pid>.log`, because several
  processes can run at once. The size cap is small, and once it is reached the
  oldest records are dropped first; the oldest files are pruned too. It
  records lifecycle events and errors only, never Arena content, credentials
  or file bytes. It is separate from the run record and the Arena call log,
  and a submission never includes it automatically. *(DECIDED.)*
