### Updates {#sec:updates}

**Release contents** (GitHub Release of the public repo):
*(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*

- `manifest.json`: release version, definitions version, minimum server
  version, the pinned Arena MCP version (`arena_mcp_version`), SHA-256 of
  every shipped file.
- A definitions bundle (the shipped workflows).
- A full installer zip (both servers, compiler, installer).

**Check.** When the `arena-workflows` server starts, it asks GitHub's
unauthenticated releases API for the latest release, in a background thread
with a short timeout; failure is silent. The result is cached in
`update-cache.json` (at most one check a day). `list_workflows` returns an
`update_notice` whenever the cache shows a newer release, and the skill
tells Claude to open every conversation with it until the user updates.
This is a reminder Claude relays, not a UI banner, and it repeats until the
update is applied.
*(Pending [Spike 5], deferred (developer's decision 2026-12-03);
pending [Spike 6], deferred (developer's decision 2026-12-03).)*

**Three things update, by three different paths.** A skill can't update
anything: Desktop manages skills, and skill code runs off the laptop, so only
the MCP can change files on it.

- **Definitions only** (data): the **Update** entry point downloads the
  bundle, verifies it against `manifest.json`, validates every workflow, and
  writes them to `shipped\`. No restart. Refuses a bundle whose
  `requires_server` is newer than the installed server and says to run the
  installer instead.
  *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Server code:** the notice tells the user to download the installer zip
  from the release, re-run the installer, and restart Claude Desktop. The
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

- The new version is written to `shipped\`. The version the user last
  acknowledged stays in `acknowledged\` until they acknowledge the new one,
  so a diff is always available even if they skipped releases.
- A **local version** of that ID (a refinement, or the user's own workflow
  that the developer has now shipped) is **never deleted**. It moves to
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
