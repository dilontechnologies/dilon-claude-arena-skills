### Gates and Submission {#sec:gates-submission}

Gates are evaluated **by the server on the user's laptop at `end_run`**,
as plain code over that user's local runs for the current revision:

| Gate | Value |
|---|---|
| Runs on current revision (production environment, not dry-run) | >= 5 |
| Success rate (abandoned excluded) | >= 80% |
| Corrections per run, last 5 runs | <= 0.5 |
| No new revision for | 14 days |
| SOP refs current, validator passes | required |

Starting values; revisit after the first few submissions. The old
distinct-users and total-runs gates are gone: one laptop can't count other
users, and the developer sees how many people independently submit.

When every gate is met, `end_run` tells Claude to offer **Send to
developer**. The user may also send at any time below the gates; the email
is then labeled "below threshold." Nothing is sent without the user's
approval of the draft. After a send, the offer comes back only when new runs or
a new revision exist since that send. *(Claude's call.)*

**The submission** is a zip in `outbox\`, plus an email draft:

- the current `workflow.yaml` and, for a refinement, the shipped base and a
  step-level diff;
- for each run counted toward the gates, its `run.json`, `log.jsonl` and
  `arena-writes` files (full local records, so they contain Arena
  identifiers and the phrases users said; never the `documents\` folder, [](#sec:run-record));
- the metrics table, correction hotspots by step and SOP clause, and
  the Arena-verified outcome of each run;
- the validator's coverage report and the changelog;
- a plain-words summary of what changed and why. It is AI-written and
  labeled as such, so Quality can read it without reading YAML.

**The submission, hop by hop.** The numbers are those of Figure [](#fig:learning-loop-overview).
*(Pending [Spike 3].)*

- **2.1 Build.** `build_submission` makes the zip in `outbox\` and the draft.
  It checks the zip's size first and warns above a limit the builder sets;
  when the zip is too large, the fallback below applies. *(DECIDED.)*
- **2.2 Approve and send.** The draft is shown in the conversation: the email
  text and the contents (the files, the runs and their counts, the zip's
  SHA-256, and a plain note that the logs contain Arena identifiers and the
  phrases users said), with an offer to open the folder. The same contents,
  and the hash, are the email body. The user approves the draft there, and
  `send_submission` sends it through Outlook COM as the user. It sends only to
  the developer address in `config.yaml`, never to a recipient Claude supplies,
  only the zip just built, and only once, and code records a `submitted` event
  at the send. The user may instead have the draft opened in Outlook. Classic
  Outlook only (new Outlook has no COM). *(DECIDED, pending [Spike 3].)*
- **When it cannot send.** If Outlook is missing or the send fails, the zip
  stays in `outbox\`, nothing is recorded as submitted, and the fallback is a
  `mailto:` link with a short body and the path to the saved zip to attach by
  hand. *(Claude's call, pending [Spike 3].)*
- **2.3 Intake (developer).** A developer-side intake tool, built in Phase 12,
  reads the developer's inbox, verifies the zip's SHA-256 against the one in
  the body and flags a mismatch, detects duplicates by hash, flags mail that
  is not from a Dilon sender or lacks the submission subject tag, and
  extracts the zip without trusting paths inside it. It saves the files to a
  private folder outside this repo and never commits them, and keeps a local
  SQLite index with one row per submission: the workflow, revision, sender,
  date, hash, run counts and a status of received, reviewed, merged or
  released. Until [Spike 8] shows how the inbox can be read, the developer
  saves the attachment by hand. *(DECIDED, pending [Spike 8].)*

**Release (developer).** The developer reviews the submission, merges it
with any others for the same workflow, passes a dry run of the merged
workflow, gets Quality's approval by email,
bumps the version, sets it shipped in the repo, writes a **plain-words
changelog entry** for each changed workflow (users see it in the change
notice, [](#sec:updates)), and cuts a GitHub release. Quality's sign-off and the
submitted logs are **not** recorded in the public repo or release notes;
the developer keeps them privately.
