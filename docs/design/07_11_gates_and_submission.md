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
is then labeled "below threshold." Nothing is sent without the user.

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

**Sending.** The draft is created through Outlook COM, **displayed, not
sent**, so the user reviews exactly what leaves the laptop. Classic Outlook
only (new Outlook has no COM). Fallback: a `mailto:` link with a short body
and the path to the saved zip to attach by hand. *(Pending [Spike 3].)*

**Release (developer).** The developer reviews the submission, merges it
with any others for the same workflow, gets Quality's approval by email,
bumps the version, sets it shipped in the repo, writes a **plain-words
changelog entry** for each changed workflow (users see it in the change
notice, [](#sec:updates)), and cuts a GitHub release. Quality's sign-off and the
submitted logs are **not** recorded in the public repo or release notes;
the developer keeps them privately.
