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
  date, hash, run counts, a status ([](#sec:verification)) and a `replied`
  flag. Until [Spike 8] shows how the inbox can be read, the developer
  saves the attachment by hand. *(DECIDED, pending [Spike 8].)*

#### Verification and Release (Developer) {#sec:verification}

All of this runs on the developer's side, in Claude Code, on the files in the
private folder ([](#sec:gates-submission), 2.3). None of it ships to users.
*(DECIDED.)*

**Verification.** A step separate from intake, run by the developer on demand
for one saved submission. It is code only. It checks that:

- the logs match the workflow's hash and steps;
- every write in the call log is within the workflow's declared tools;
- every refused attempt is listed with its reason;
- the gates recompute from the run records to the values the submission
  claims.

Each check gives a pass or fail with a short reason, and the report is saved
in the private folder. *(DECIDED.)*

**What verification may and may not decide.** When all four checks pass, code
sets `viable`; when any fails, it sets `needs attention`. Those are the only
two things code ever sets. `viable` means the report is clean and nothing
more. Verification never accepts, declines or releases a submission; a person
always sets the outcome. *(DECIDED.)*

**The draft.** For a `viable` submission, the Claude API drafts a changelist
for a modified workflow, or a proposal for a new one. It sees only the
workflow file, the step-level diff (none for a new workflow), the metrics
table, the coverage report and the verification report. It never sees run
logs, call logs, the phrases users said or Arena identifiers, so it opens no
new path for Arena content to leave Dilon ([](#sec:risks)). The draft is
labeled AI-written and is kept in the private folder with the report. It
needs an Anthropic API key and budget, which is an unconfirmed assumption. A
`needs attention` submission gets no draft and there is no override in the
first version. *(DECIDED.)*

**Statuses.** A submission's status runs `received`, then `viable` or `needs
attention`, then `accepted` or `declined`, then `in progress`, `merged` and
`released`. The developer sets everything after `viable`. `accepted` means
taken into release consideration, and it can be set only from `viable`: a
`needs attention` submission can be declined or sent again, never accepted.
`declined` can be set from any status before `released`. *(DECIDED; the
`declined` range is Claude's call.)*

**Quality, twice.** The developer tells Quality by email; no tool does.

#. *At `accepted`, a consultation on whether the submission is worth
   pursuing.* Quality gets the AI-written changelist or proposal, the
   plain-words diff (for a new workflow, the whole definition in plain words:
   every step, the SOP clauses it traces and every write tool) and the
   coverage report. It never gets run logs or Arena content. If Quality says
   it is not worth pursuing, the developer sets `declined`. If Quality
   approves, the developer sets `in progress`. There is no separate record of
   Quality's answer; the status is the record. Every submission takes this
   path, new workflows and revisions alike. If Quality never replies the
   submission stays `accepted`, and the waiting list shows how long it has
   waited.
#. *The sign-off request on the merged release candidate,* with its dry-run
   result, before the version is bumped.

Quality's replies and sign-off are kept privately and never go in the public
repo or release notes ([](#sec:risks)). *(DECIDED.)*

**The merge.** The developer merges in the developer-only release entry point
([](#sec:entry-points)), which refuses to start on any submission that is not
`in progress` and says why. Claude shows each submission's step-level diff
against the shipped base and proposes a merged `workflow.yaml`. Where two
submissions change the same step, the developer decides; nothing is combined
silently. The merged file must pass the validator and a dry run
([](#sec:validate-workflow), [](#sec:run)) and ships as a new revision, which
resets the gates. The developer is the merge point ([](#sec:risks)).
*(DECIDED.)*

**A new workflow.** A workflow with no `base` takes the same path. Its
submission is the same bundle without the shipped base and the step-level
diff; it still carries the full `workflow.yaml` and the coverage report.
Verification skips the base comparison. It also reports any shipped workflow,
or any other waiting submission, with the same `id` or sharing SOP
references. It only reports; the developer decides. A new workflow ships under
the submitter's `uuid`, and by default under their `id`, so the update
archives the submitter's copy by `uuid` ([](#sec:updates)). The developer may
change the `id` to avoid a clash with another workflow; the `uuid` stays, so
the update still finds the submitter's copy. *(DECIDED.)*

**Replies and reminders.** No tool replies to a submitter or emails Quality;
the developer replies by hand to the original email. The intake tool's list of
waiting submissions shows each one's status, how long it has waited and any
reminder. At `accepted` the reminders are "reply to the sender" and "notify
Quality"; at `declined` it is "reply to the sender". A reminder stays until the
developer marks it done, and the reply is recorded in the `replied` flag. The
list is the minimum way the developer learns a submission is waiting; a
push notification depends on [Spike 8]. *(DECIDED, pending [Spike 8].)*

**Release.** After the merge and Quality's sign-off, the developer bumps the
version, sets it shipped in the repo, writes a **plain-words changelog
entry** for each changed workflow (users see it in the change notice,
[](#sec:updates)), and cuts a GitHub release. Quality's sign-off and the
submitted logs are **not** recorded in the public repo or release notes; the
developer keeps them privately.
