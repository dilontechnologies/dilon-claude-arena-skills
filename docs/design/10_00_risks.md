## Risks {#sec:risks}

- **The repo is public, so shipped workflows are public.** DECIDED by the
  developer. The repo is already public (verified), and it already holds
  process documentation (`docs/requirements/`), SOP numbers and document
  standards; shipped workflows will add SOP-derived step guidance to that.
  Rules that follow: Quality sign-off records, submitted logs and anything
  from a user's Arena content never go in the repo, its issues or its
  release notes; no credentials or Arena workspace identifiers in
  definitions. Git history is public too. A heuristic scan of history on
  2026-12-03 found no token-shaped credential values (only code expressions
  and short placeholders); run a proper secrets scanner (for example
  gitleaks) before the first workflow release, since a leaked secret can't
  be unpublished.
- **Unreviewed workflows in real use.** DECIDED by the developer: local
  workflows may write to the production Arena environment once they have been
  through the interview ([](#sec:concepts)), labeled unreviewed. Arena's change routing is
  the backstop for change records; workflows that don't end in a routed
  change have none. Still open for Quality: whether the tool counts as
  "software used in the quality system" (ISO 13485 §4.1.6; 21 CFR
  820.70(i)). If it does, the plan gains validation deliverables.
- **Divergent SOP reviews.** Each user's AI review of a new SOP revision is
  independent and may differ. Mitigated by the immediate `sop-review`
  submission and by affecting only that user's copy; not prevented. The SOP
  index's developer-side drift report ([](#sec:sop-index)) lets the developer release a
  reconciled version before users hit the change, which removes most of the
  divergence for shipped workflows.
- **The developer is the merge point.** Several users may refine the same
  shipped workflow and each submit it. Acceptable at ≤10 users.
- **The workflow/procedure boundary will be tested at the edges.** Some
  steps sit on the line (for example, recording an NCR disposition: a
  judgment made outside Arena, or an Arena sign-off). Define's scope check is
  Claude's judgment; the validator catches only the structural cases (no
  write tool, literal item numbers).
- **Gates measure satisfaction, not correctness.** A workflow that skips an
  SOP clause but works smoothly passes every gate. The coverage report and
  the developer + Quality review are the real control.
- **Any change resets gates.** A workflow refined often may never reach the
  threshold; the user can send below threshold.
- **Logs in submissions contain Arena content.** The user approves the draft
  before it is sent, and it goes to the developer inside Dilon's tenant.
- **Sending is automatic once the user approves.** The Outlook click is gone,
  and code cannot hear the user, so Claude could call the send without the
  user's approval. The recipient is fixed to the developer address, only the
  zip just built can be sent, and only once, so the worst case is a submission
  the user had not approved arriving inside Dilon's tenant
  ([](#sec:gates-submission)). *(Pending [Spike 3].)*
- **Producer definitions for the ECO workflow are new territory.** Until
  most documents are produced by workflows, ECO releases mostly take the
  fallback and ask the user for category and associations.
- **A new default can silently regress a user's own improvements.** The
  change notice, the archive and Restore reduce this but don't prevent it:
  if the developer merged a submission differently than the user would
  have, the user finds out only if they read the notice.
- **Code updates are manual** (Design B). A bug in the validator, permit
  check or document handler needs an installer re-run on each laptop. Design
  A/A′ ([](#sec:plugin-install-test-plan)) would remove this, at the cost of depending on the platform's
  sync: on Windows, a sync that replaces files a running server has open
  may fail or half-apply (check 7).
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **The installer is unsigned and carries unsigned binaries.** Windows shows
  "Unknown publisher" once for the `setup.exe`, and the bundled Python
  installer and `pandoc.exe` may draw antivirus attention on a managed laptop.
  The developer sending the installer is the trust signal; a certificate, if
  obtained, removes the first warning only ([](#sec:what-ships); ask IT,
  [](#sec:facts-from-it)). *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **The public release redistributes pandoc, which is GPL-licensed.** The
  licence text ships beside it, and whoever signs off the first release
  confirms the notice ([](#sec:what-ships)).
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **The release build holds a token for the private Arena MCP repository.** CI
  uses it to fetch the pinned wheel, in the release build and in the test job
  ([](#sec:how-pieces-fit)). A leaked token exposes that repository, so it is
  scoped to read access on that repository alone. *(Claude's call, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Arena credentials sit in Windows Credential Manager.** It encrypts at rest
  and ties the secret to the user's Windows login, but any program running as
  that user can read it. The credentials can modify Arena, so each user has
  their own, issued by the Arena administrator, which keeps a write traceable
  to one person and revocable on its own ([](#sec:how-pieces-fit)).
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **The plugin sync is the platform's, not ours.** Auto-sync can lag
  (~30 minutes per Anthropic's docs), requires Cowork and Skills to be
  enabled for the org, and members can toggle a non-Required plugin off. The
  `skill_version` handshake detects a stale or missing skill but can't
  repair it. A locally edited plugin file makes the client warn before
  overwriting; members can't edit org-managed plugins.
  *(Pending [Spike 5], deferred (developer's decision 2026-12-03).)*
- **Server-side enforcement is name-level.** The permit check restricts which
  write tools run, not which items they touch. *(Pending [Spike 4].)*
