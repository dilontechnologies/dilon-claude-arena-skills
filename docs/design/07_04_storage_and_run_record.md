### Storage Layout {#sec:storage-layout}

Everything is local. There is no shared store.

```text
%LOCALAPPDATA%\Programs\DilonArena\         installer: both servers, venv, bundled Python,
                                             pandoc.exe, compiler, schema
%USERPROFILE%\.arena-mcp\                   ARENA_HOME: the Arena MCP's non-secret settings,
                                             environments.local\ (non-secret fields), active-
                                             environment state, snapshots\ (§7.1)
(Windows Credential Manager)                Arena credentials, one entry per environment (§7.1)
%USERPROFILE%\.dilon-arena\
    config.yaml                              production environment name, permit_check on/off,
                                             Arena MCP launch command, path to the bundled
                                             pandoc.exe, release repo, developer
                                             email address, Outlook mode, download_dir,
                                             max_download_mb, refresh intervals
    active-claim.json                        arena-workflows' own claim state (§7.6)
    permit.json                              the permit file the Arena MCP reads (§7.1)
    shipped\*.yaml, manifest.json            released workflows (from GitHub releases)
    acknowledged\<id>@<ver>.yaml             the shipped version the user last acknowledged,
                                             kept so a change notice can diff against it
    local\*.yaml                             the user's single working version per ID
    archive\*.yaml                           reverted or superseded local versions (never deleted
                                             automatically)
    update-state.json                        last acknowledged shipped version per workflow ID
    sop-reviews\*.yaml                       stored SOP reviews, one per (workflow, SOP, from_rev, to_rev)
    runs\<run_id>\                           one folder per run (§7.4.1)
        run.json                             identity, status, outcome, result; replaced atomically
        workflow.yaml                        snapshot of the revision the run started on
        log.jsonl                            append-only event log (arena-workflows MCP)
        arena-writes.<pid>.jsonl             one line per Arena write attempt (each Arena MCP process)
        documents\<document-id>\             files the run compiles; local only, never submitted
    outbox\<id>-r<rev>.zip                   built submissions
    update-cache.json                        last release check, and the time of the last success
    downloads.jsonl                          one line per document downloaded (§7.5.1)
    sop-index.json                           SOP metadata cache, refreshed from Arena (§7.8.1)
    logs\install.log, server.<pid>.log       the installer's log and one server log per process,
                                             size-capped, oldest records dropped first
```

- Run folders are **durable**, not temporary: waiting runs last weeks and the
  logs are the submission evidence. Closed run folders older than a
  configurable age may be pruned; those counted toward an unsent
  submission are kept.
- The run snapshot is what pins "a run finishes on the revision it started
  on."

#### The Run Record {#sec:run-record}

**Run ID:** `<UTC date>-<UTC time>-<workflow id>-<4 random characters>`, for
example `20261203-141502-floor-nc-report-k7q2`. It sorts by time, is readable,
and contains no Arena content. A dry run gets a `-dry` suffix and
`dry_run: true`.

**Who writes what.** Each file has one writer, so no locking is needed.

| File | Written by | How |
|---|---|---|
| `workflow.yaml` | `arena-workflows` | Copied once at start; its SHA-256 is recorded in `run.json`. |
| `run.json` | `arena-workflows` | Small current-state record; written to a temp file, then replaced, so a crash can't leave half a file. Gates read only these. |
| `log.jsonl` | `arena-workflows` | Append-only, one JSON event per line. The history of the run. |
| `arena-writes.<pid>.jsonl` | each Arena MCP process | Append-only, one line per write-tool attempt, allowed or refused. One file per process, so two processes never share a file. |
| `documents\<id>\` | document handler | Compiled files and their working copies. |

**`run.json`**

```json
{
  "schema": 1,
  "run_id": "20261203-141502-floor-nc-report-k7q2",
  "workflow": {"id": "floor-nc-report", "version": 4, "trust": "local",
               "base": "floor-nc-report@2", "sha256": "..."},
  "started_at": "2026-12-03T14:15:02Z",
  "ended_at": null,
  "environment": "production",
  "dry_run": false,
  "status": "waiting",
  "current_step": "route-ncr",
  "outcome": {"object": "quality_process", "ref": "QP-00231",
              "target_states": ["Closed"], "state_seen": "In Review",
              "verified": null},
  "result": null,
  "failure": null,
  "counts_toward_gates": true,
  "corrections": 1
}
```

`status` is `in_progress`, `waiting`, `completed`, `canceled` or `abandoned`.
`result` is `success`, `failure` or `neutral`, set only at the end.
`failure` is `user_declared`, `fallback` or `stopped_confirmed`.
`counts_toward_gates` is true only for a production, non-dry run on an
install with `permit_check: on`; `corrections` is the user-confirmed count
plus any marked `unconfirmed` ([](#sec:run)).

**`log.jsonl` events.** Every line has `seq` (1, 2, 3...), `ts` (UTC), `type`
and `source`, plus `step_id` where it applies. **`source` says how much to
trust a line:** `server` means code observed it; `claude` means Claude
reported it through `log_step`; `user` means the user confirmed it through a
tool. Promotion evidence leans on `server` lines.

| `type` | `source` | Key fields |
|---|---|---|
| `run_started` | server | workflow id, version, SHA-256, environment, dry_run, matched phrase, match_corrected |
| `validation` | server | result, errors, warnings |
| `sop_check` | server | SOP, validated_rev, effective_rev, outcome (current / newer / diverted) |
| `notice_shown` | server | kind (change, update, skill_outdated, unreviewed), version |
| `claim` | server | action (taken, released, takeover, stale), owner pid (pending [Spike 1]) |
| `step` | server | step_id, state (entered / completed / returned), revisit |
| `advance_refused` | server | step_id, the `done_when` items missing |
| `confirmation` | claude | step_id, confirmation id, the user's words |
| `input` | claude | step_id, input name, value (truncated) |
| `correction` | claude | step_id, kind (rejected_value, changed_write, redone, reordered), text |
| `corrections_confirmed` | user | which corrections were kept or dropped at `end_run` |
| `document` | server | document id, action (compiled, uploaded, attached, verified), item number, file name, revision |
| `dry_run_result` | user | passed, writes listed, user confirmed |
| `submitted` | server | zip name, SHA-256, recipient (the developer address), runs included |
| `status` | server | from, to, reason |
| `outcome_check` | server | object ref, state seen, matched, trigger (end_run / resume / startup) |
| `learned_trigger` | user | phrase, approved |
| `run_ended` | server | status, result, failure, corrections |
| `error` | server | where, message |

Example lines:

```text
{"seq":1,"ts":"2026-12-03T14:15:02Z","type":"run_started","source":"server","workflow":"floor-nc-report","version":4,"environment":"production","dry_run":false,"matched_phrase":"this part failed inspection","match_corrected":false}
{"seq":7,"ts":"2026-12-03T14:16:40Z","type":"step","source":"claude","step_id":"open-ncr","state":"entered"}
{"seq":9,"ts":"2026-12-03T14:17:30Z","type":"correction","source":"claude","step_id":"open-ncr","kind":"rejected_value","text":"Severity proposed as Minor; user chose Major"}
```

**`arena-writes.<pid>.jsonl` lines** (written by the Arena MCP's permit check
whenever a permit is live; the folder is `log_dir` in the permit file, and
`context` is copied from it):

```text
{"ts":"2026-12-03T14:16:55Z","pid":18244,"context":{"run_id":"20261203-141502-floor-nc-report-k7q2","step_id":"open-ncr"},"tool":"create_quality_process","decision":"allowed","dry_run":false,"args":{"template":"NCR","name":"NCR lot 1234"},"result":"ok","ids":{"quality_process":"QP-00231"}}
{"ts":"2026-12-03T14:17:02Z","pid":18244,"context":{"run_id":"20261203-141502-floor-nc-report-k7q2","step_id":"open-ncr"},"tool":"delete_item","decision":"refused","reason":"tool not allowed in step"}
```

This one file is the record of every write, whether Claude called the tool
directly or the document handler called it through its child Arena MCP, so
`log.jsonl` doesn't repeat them. Argument string values are truncated to 200
characters and upload bodies are never recorded. *(Claude's call, pending [Spike 7].)*

**Where the Arena call record comes from — DECIDED (developer): option A.**
The Arena MCP is ours to extend, so it gets the call log. B, C and D are
not adopted. Options considered, for the record: the Arena MCP has no
call log today. What it has: `snapshot_first` before-images of records it
changes (not creates, and not a call record), and `get_api_usage`, which
reads **Arena's own** server-side record of API calls for the workspace
(fields and retention not yet checked). The `arena-workflows` MCP sees only
the calls its own handler makes, not the ones Claude makes directly.

| Option | What it is | Gain | Cost |
|---|---|---|---|
| **A. Call log in the Arena MCP** (the lines above) | The permit check appends one line per write attempt to the permit's `log_dir`. Framed as a generic, opt-in knob like `snapshot_first`: it knows a path, not workflows. | Complete: every write, including refused ones and Claude's direct calls; mapped to a step. | The Arena MCP gains a (small) logging feature. |
| **B. All writes via a workflows proxy** | Desktop's Arena MCP instance refuses all writes; Claude writes through one `arena-workflows` tool that forwards to its child Arena MCP and logs. | The Arena MCP stays unchanged; one log. | Users' Desktop approvals show a generic proxy tool instead of the specific tool name; Claude passes arguments with no per-tool schema. |
| **C. Reconcile from Arena's own records** | At `end_run`, read the run's Arena objects' history (`get_change_history`, `get_item_history`) and optionally `get_api_usage` for the run's time window; store as `arena-history.json` in the run folder. | Arena's own audit trail, independent of us and of Claude; no Arena MCP change. | Doesn't map to steps or show refused attempts; needs to know which objects were touched. |
| **D. Snapshots into the run folder** | While a permit is live, `snapshot_first` writes its before-images under the permit's `log_dir`. | Reuses an existing feature; tiny change. | Before-images only; no call record. |

**Chosen:** A is the record of Arena writes. Reads are not logged (they are
high-volume, and their effect shows in `document` and `outcome_check`
events). C was rejected by the developer: no Arena-side history or API-usage
cross-check at `end_run`.

**How the files come to exist**

#. **`start_run`:** validate; create the folder; copy `workflow.yaml`; write
   `run.json` (`in_progress`); append `run_started`, `validation`,
   `sop_check` and any `notice_shown`; write the claim file and the permit file (with `log_dir` and `context`);
   append `claim`.
#. **Each step:** `advance_step` appends the `step` event (or
   `advance_refused`), updates `run.json` (`current_step`) and the claim's
   step, and replaces the permit. `log_step` appends `input`, `correction`
   and `confirmation` events. Either call from the owner renews the claim's
   heartbeat and the permit's `expires_at`.
#. **Arena writes:** the Arena MCP appends to its `arena-writes` file; the
   document handler appends `document` events and writes `documents\`.
#. **`pause_run`:** `status` event, `run.json` -> `waiting`, claim released.
#. **`claim_run`** (resume or takeover): `claim` event, `run.json` ->
   `in_progress`.
#. **`end_run`:** `outcome_check`; Claude lists the corrections and the user
   confirms them (`corrections_confirmed`); the result is classified ([](#sec:run));
   `run.json` is finalized (`ended_at`, `status`, `result`, `failure`,
   `counts_toward_gates`, `corrections`); `run_ended` is appended; the claim is
   released.
#. **Server startup:** for each open run, the abandonment and outcome checks
   ([](#sec:run)) append `outcome_check` and `status` events.

**Durability.** A log line is one write, flushed. A reader ignores an
incomplete final line. If `run.json` is missing or unreadable, it is rebuilt
by replaying `log.jsonl` and the run is marked recovered. The log is the
history; `run.json` is the current state.

**What reads it.** Gates ([](#sec:gates-submission)) scan each `run.json` for the workflow ID and
revision, so they never parse logs. `build_submission` copies, for each
counted run, `run.json`, `log.jsonl` and the `arena-writes` files, and
**never `documents\`**. The refinement flow ([](#sec:refinement)) reads `correction` events.

**What the files can contain** (all local until a submission is sent):
`run.json` has an Arena object reference; `log.jsonl` has the user's matched
phrase, input values and correction text; `arena-writes` has identifiers and
short values; `documents\` has product content and never leaves.

**Retention.** Closed runs, with their `documents\`, are pruned after a
configurable age (default 180 days) unless they count toward an unsent
submission. Waiting runs are never pruned.
