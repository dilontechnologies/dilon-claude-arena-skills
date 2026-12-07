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
  and the all-or-nothing swap of `shipped\`; and the health check
  ([](#sec:health-check)), with each of its checks failing on its own.
- **Developer intake tool (Phase 12):** hash verification and mismatch
  flagging, duplicate detection, and extraction against crafted zips that try
  to write outside the target folder; the four verification checks and the
  status rules (`viable` only from a clean report, `accepted` only from
  `viable`, and the merge refusing anything not `in progress`,
  [](#sec:verification)). *(Pending [Spike 8].)*
- **Release tooling (in this repo):** manifest generation, the hash checks,
  the definitions-version guard and the `requires_server` check, run against
  fixture release trees. The `setup.exe` itself is not tested automatically;
  the developer runs it on a clean laptop or virtual machine before a release
  is sent ([](#sec:updates)). *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Not tested by `pytest`:** MCP prompt wording, skill text (checked by the
  on-demand harness, [](#sec:harness)), the look of the Outlook draft (checked
  by [Spike 3]).

#### Agent-behavior harness {#sec:harness}

`pytest` cannot tell whether Claude follows the skill, so a separate harness
replays fixed scenarios (the ECO creator and the ECO canceler) and checks
what Claude actually did in Arena. It costs API budget and the developer's
time, and it is never part of CI. *(DECIDED.)*

**When it runs.** Before any release that changes a shipped workflow, the
skill, or a server tool a shipped workflow relies on. Each can change
Claude's behavior, and `pytest` catches none of them. *(DECIDED.)*

**Two tiers, one set of scenarios and assertions.** *(DECIDED.)*

- **API tier, automated.** A Claude API client connects over stdio to the real
  `arena-workflows` MCP and the stub Arena MCP, with the real behavior skill
  text loaded. Each scenario runs N times (a setting) and the report gives a
  pass rate. The model comes from a setting, and every report names the
  client and the model. This tier is evidence about the model, the skill text
  and the servers, **not about Claude Desktop**, and its reports say so. It
  needs an Anthropic API key and budget, which is an unconfirmed assumption.
- **Desktop tier, by hand.** The developer runs each scenario once in Claude
  Desktop, with the skill installed as users have it, using a developer-only
  replay skill kept in this repo and **not** in the shipped plugin, so
  operators never receive it. It is the only tier that shows how Desktop
  loads the skill and handles tool approval. A single run does not give a
  pass rate. *(Pending [Spike 1]. The skill's name and how it is installed on
  the developer's laptop are left to the builder.)*

**Who plays the user.** In the API tier, a user simulator (a second model run)
answers only from the scenario's fact sheet and approves only what the
scenario says to approve. Run-to-run variation is absorbed by the pass rate.
In the Desktop tier, the developer types the replies by hand from the same
fact sheet. *(DECIDED.)*

**The stub Arena MCP.** It speaks MCP over stdio and exposes only the tools in
`contract/arena-tools-used.json`. Reads come from canned fixture files keyed by
tool and arguments, and an unknown read is an error. A write is accepted only
with `dry_run=True` and returns the request body with no new identifier,
matching the real preview ([](#sec:run)). Every call goes in the same
call-log format as the real Arena MCP, and a contract test checks the stub's
tool and result shapes against the real one, run against the developer's
sandbox (see *Recordings*, below). *(DECIDED, pending [Spike 4].)*

In Desktop, the stub is registered as its own server entry. Before a test
the developer switches off the real Arena MCP and switches on the stub, and
reverses that afterward, so a test run cannot reach real Arena. The stub
refuses non-dry-run writes anyway, so this is a second guard. *(DECIDED,
pending [Spike 1].)*

**What counts as a pass.** Each scenario lists the required calls in order
with exact computed values (file name, revision, environment), the allowed
extra reads, and the forbidden calls, with no refused attempts at all.
Free-text fields are judged per field: computed values must match exactly,
convention-bound text (an ECO title) must pass a form rule, and
user-supplied text must contain the user's value verbatim. Text is never
compared between runs, and the first version has no model judge. The same
rules apply in both tiers. The verdict comes from the call log, read by
code, never from Claude's own statement that it did the steps. *(DECIDED.)*

**The cross-check.** In both tiers, the run record's events
([](#sec:run-record)) are compared with the call log. A step advanced or an
input recorded without the reads or writes that back it is flagged. In the
API tier only, a confirmation with no matching phrase from the simulator is
also flagged, because only that harness holds the conversation. Both records
are kept by the servers, so the Desktop tier needs no chat transcript.
*(DECIDED.)*

**The report.** The API tier gives a pass rate per scenario and per assertion.
The Desktop tier gives one pass or fail per scenario. Each report names the
client, the model, `skill_version`, the workflow version under test and the
workflow version of the recording. It is kept locally and not committed. N is
a setting, and there is no automatic release threshold. *(DECIDED.)*

**Recordings.** The stub is built from recorded behavior, not from guesses.
The developer first lists the Arena behaviors the scenarios need to replicate,
runs each one in their own Arena sandbox (users have none, [](#sec:run)),
and records the results. Those recordings are the input to the stub's
fixture files, and the same real behavior is what the contract test checks
the stub against. The developer also records each scenario by running it by
hand as a dry run in the sandbox, exports the call log, and curates it into
that scenario's assertions. A recording is a source for the rules above,
never a line-by-line comparison. A sandbox may hold copies of production
content, so real item numbers, names and any other identifiers are replaced
with synthetic but realistic ones before anything is committed, and the
developer reviews the diff first, so no production data reaches this public
repo. Assertions, fixtures and the expected log live in this repo next to the
replay skill, outside the shipped plugin, and each records the workflow
version it was made against. When a run fails, the report shows whether the
recording is out of date or Claude regressed. There is no automatic warning:
the developer re-records by hand when a release makes a recording stale.
*(DECIDED.)*
