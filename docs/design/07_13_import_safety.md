### Import Safety {#sec:import-safety}

- Imported files are validated, then shown as a preview: trust level,
  author, SOP refs, and every write tool. The user must say yes.
- Imports land as `local` (labeled unreviewed, `origin: imported`). An
  imported file with a shipped workflow's `uuid` is accepted only as a refinement
  (`base` must match) and replaces the user's local version after
  confirmation.
- Banned tools and the permit check apply as everywhere else.
  *(Pending [Spike 4].)*
- An imported file has not been through the interview ([](#sec:concepts)). Before its first
  real run the user sees the import preview and the validator's coverage
  report, and it needs a passing dry run on this laptop. *(Claude's call.)*
