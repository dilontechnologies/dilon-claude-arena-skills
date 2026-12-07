### Updates {#sec:updates}

**Release contents** (GitHub Release of the public repo):
*(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*

- `manifest.json`: release version, definitions version, minimum server
  version, the pinned Arena MCP version (`arena_mcp_version`), SHA-256 of
  every shipped file.
- A definitions bundle (the shipped workflows).
- The full installer, `setup.exe` (both servers, compiler, installer).

**Producing a release (developer).** All of it is pending [Spike 6], deferred (developer's decision 2026-12-03):
CI produces the release contents above; nothing in them is built by hand.

- **Built in CI.** The release workflow runs on a Windows runner and builds
  the `setup.exe` ([](#sec:what-ships)), `manifest.json`, the hashes and the
  definitions bundle, and attaches them to the GitHub Release. The
  developer's laptop builds nothing and holds no release secrets. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Gates before it publishes.** The three checks that exist today (the tag
  is free, `plugin.json` equals `VERSION.txt`, the tests pass), plus five
  more: every shipped workflow passes `validate_workflow`; no shipped
  workflow has a `requires_server` newer than this release's server version;
  every built file matches its hash in `manifest.json`; the bundled
  Python installer and `pandoc.exe` match pinned SHA-256 values; and the
  skill's `skill_version` is not lower than the minimum the server needs. CI does not
  run the installer. Before sending a release, the developer runs it on a
  clean laptop or virtual machine. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Versions in `manifest.json`.** CI generates the file; nobody edits it. The
  release version is `VERSION.txt`. The definitions version is a number the
  developer bumps whenever `shipped\` changes, and CI fails the build if
  `shipped\` changed and the number did not, as the version-sync check does
  for the plugin. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **The pinned Arena MCP.** CI fetches the exact wheel named by
  `arena_mcp_version` and puts it inside `setup.exe`, so a laptop never
  contacts that repository. If that repository is private, CI needs an access
  token for it. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Testing a release.** Run the release workflow by hand with *pre-release*
  ticked (tag `v<version>-pr-<sha>`). The update check below asks for the
  latest release, which ignores pre-releases, so no user gets a notice.
  *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Withdrawing a bad release.** Delete the release, not just convert it to a
  pre-release, because a pre-release keeps its assets downloadable. Deleting a
  release leaves its tag, which is never reused, so the latest release falls
  back to the previous one; then publish a fixed release with a higher
  version. The update notice links to the latest-release page, never to a
  specific tag, so a withdrawn version cannot be downloaded from a cached
  notice. A laptop may show the withdrawn version number for up to a day,
  which is harmless because re-running the installer is safe. A laptop that
  already updated re-runs the installer from the fixed release; nothing
  downgrades a laptop automatically. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **What triggers it.** A merge to `master` publishes, as today. The
  `release` pull-request template gains a checkbox, "Quality's approval was
  received (kept privately)". CI cannot check an email, so the checkbox is the
  record that the developer did. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*

**Check.** When the `arena-workflows` server starts, it asks GitHub's
unauthenticated releases API for the latest release, in a background thread
with a short timeout; failure is silent. The result is cached in
`update-cache.json` (at most one check a day). `list_workflows` returns an
`update_notice` whenever the cache shows a newer release, and the skill
tells Claude to open every conversation with it until the user updates.
This is a reminder Claude relays, not a UI banner, and it repeats until the
update is applied. The server also keeps the time of the last *successful*
check. If more than 5 days pass without one, `list_workflows` returns a
`connection_notice` that Claude relays the same way; it says only that updates
could not be checked, and it blocks nothing. A new install counts its install
date as the last success. *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
*(Pending [Spike 5], deferred (developer's decision 2026-12-03);
pending [Spike 6], deferred (developer's decision 2026-12-03).)*

**Three things update, by three different paths.** A skill can't update
anything: Desktop manages skills, and skill code runs off the laptop, so only
the MCP can change files on it.

- **Definitions only** (data): the **Update** entry point downloads the
  bundle, verifies it against `manifest.json`, validates every workflow, and
  writes them to `shipped\`. No restart. Refuses a bundle whose
  `requires_server` is newer than the installed server and says to run the
  installer instead. The apply is all-or-nothing: it downloads to a temporary
  folder, verifies every hash, validates every workflow, and only then swaps
  `shipped\` as a whole. A failure before the swap leaves the old `shipped\`
  untouched and says why, and an apply that cannot reach GitHub fails with
  "try again later" and changes nothing. GitHub allows about 60 unauthenticated
  requests an hour from one address, far more than a daily check uses.
  *(DECIDED, pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Server code:** the notice tells the user to get the new `setup.exe` from
  the developer or download it from the release, re-run the installer, and
  restart Claude Desktop. The
  server never replaces its own code.
  *(Claude's call, pending [Spike 6], deferred (developer's decision 2026-12-03):
  Desktop is running the code, and automatic code replacement from a GitHub
  account would mean one compromised account runs code on every laptop.)*
- **The plugin and its skills:** updated by the platform, not by anything
  we build. The Owner turns on automatic syncing for the marketplace; when
  the repo changes, the platform re-reads the manifest and replaces the
  plugin, and members get it on their next session or plugin refresh (sync
  can take up to ~30 minutes, per Anthropic's docs). The plugin version in
  `plugin.json` is the release trigger, kept in sync with `VERSION.txt` as
  today. There is no "update skill" tool: nothing on the laptop can change a
  Desktop-managed plugin. As a cheap guard against a lagging sync or a
  member who toggled the plugin off, the skill declares a `skill_version`
  and passes it to `list_workflows`; the server returns a `skill_outdated`
  notice when it's behind the minimum the server needs.
  *(Pending [Spike 5], deferred (developer's decision 2026-12-03).)*

**When a shipped workflow updates** (at apply time):
*(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*

These rules run when the Update entry point applies a bundle and, after an
installer re-run has replaced `shipped\`, at the server's next start. The
installer itself carries no workflow logic.

- The new version is written to `shipped\`. The version the user last
  acknowledged stays in `acknowledged\` until they acknowledge the new one,
  so a diff is always available even if they skipped releases.
- A **local version** with the same `uuid` (a refinement, or the user's own
  workflow that the developer has now shipped) is **never deleted**. A local
  workflow that has only the same `id` is a name clash, not the same
  workflow; it is not archived, and the builder defines how it is resolved
  ([](#sec:workflow-file-format)). The same-`uuid` version moves to
  `archive\` and the shipped version becomes the working version. The
  shipped version is the one the developer and Quality reviewed, and the
  single-working-version rule holds; the archive lets the user compare and
  restore.
- Local versions that were never sent in a submission are listed, and the
  user is offered a submission first. This doesn't block the update.
- A local version whose content matches the new shipped version (ignoring
  version, trust, author and changelog) is archived with no prompt: the
  developer incorporated it as-is and nothing is lost. *(Claude's call; the
  builder defines the comparison.)*
- **Restore:** Refine can recreate an archived version as the local version.
  It counts as a refinement (revision bump, gates reset, dry run before its
  first real run), keeps `base` pointing at the version it was built on, and
  is flagged base-outdated. Automatic rebasing onto the new version is out
  of scope.

**First run after an update (change notice).** The release may not contain
what the user had, so the user is told what's different before first using
the new default.

- `update-state.json` records, per workflow ID, the last shipped version
  the user acknowledged.
- When the user runs a workflow whose current shipped version they haven't
  acknowledged (including one they've never run), `get_workflow` returns a
  `change_notice` and `start_run` refuses until
  `acknowledge_workflow_change(id, version)` is called. Claude shows the
  notice and gets the user's go-ahead first. Like the update notice, this
  relies on Claude relaying it. Dry runs are covered too.
- **The notice is computed by code, not recalled by Claude.** It contains:

  #. *New default vs. the version the user last acknowledged:* steps added,
     removed or reordered; changed guidance (before and after, per step); SOP
     pins that moved; **write tools added or removed**, called out; changed
     documents and outcome; changed description and triggers; and the
     developer's plain-words changelog entry for each version in between.
     Several skipped releases collapse into one diff.
  #. *If the user's local version was archived by this update: new default vs.
     their archived version*, what the default adds, what of theirs it
     doesn't contain, and the restore option.
  #. *For a workflow new to this user:* its description, steps and every
     write tool.

- Claude may put the notice in plain words but only from the returned diff,
  and says that it covers the workflow definition only. Changes in the
  server code (for example the document handler) are in the release notes
  behind the update notice, not here.
- A waiting run finishes on the revision it started on; on resume the user
  is told a newer default exists for their next run.
