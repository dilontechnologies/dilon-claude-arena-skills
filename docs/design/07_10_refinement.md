### Refinement {#sec:refinement}

- A refinement is any change to the workflow document. Changing a run's
  inputs (a different part number or item) is not a refinement.
- Refining a shipped workflow creates the user's single local version with
  `base` set. Refining a local workflow edits it. A user never has two
  local versions of one ID.
- Every refinement bumps `version`, adds a `changelog` entry, and **resets
  the gates** for the new revision.
- A refined revision needs a **passing dry run before its first real run**.
  Trigger-only changes are exempt (no step changes).
- **Learned triggers:** the local log records the phrase the user said,
  which workflow matched, and whether the user corrected the match. At the
  end of a run whose match was corrected, the user is shown the phrase and
  edits or approves it, and it is added to the local workflow's `triggers`.
  Phrases stay local until a submission carries them.
- **Revert to shipped:** moves the local version to `archive\`; the shipped
  version is used again.
