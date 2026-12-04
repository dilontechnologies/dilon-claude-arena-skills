### Decided, Pending [Spike 5]: Skills Delivered by the Plugin {#sec:decided-pending-spike-5}

The skills are described in [](#sec:entry-points).
*(Pending [Spike 5], deferred (developer's decision 2026-12-03).)* They
replace MCP `instructions` as the primary entry point, since Desktop may not
honor `instructions` ([Spike 1]). The skill does **not** carry workflow
definitions, so the public-repo exposure of shipped definitions ([](#sec:risks)) is
**still open**: moving definitions into the plugin would split the source
of truth between the plugin (off the laptop) and the MCP's local files, and
the change notice ([](#sec:updates)) needs local state a skill can't read.

### Facts From IT and the Claude Admin {#sec:facts-from-it}

- **Known (from Anthropic's docs):** Dilon is on a Team plan. Team can
  provision skills org-wide through an org **Owner**; group targeting is
  Enterprise-only, so provisioning goes to every member. Provisioned skills
  are enabled by default and appear in Desktop's Chat tab; members can
  toggle them off. An Owner must have "Cloud code execution and file
  creation" and "Skills" on in Organization settings > Plugins & skills >
  Policy (Team has code execution on by default).
- **Known (plugins):** an Owner can add a marketplace from a GitHub repo
  (`owner/repo`) with automatic syncing; each plugin gets an install setting
  (Installed by default / Available / Required / Not available); Required
  plugins install automatically and members can't edit them; changes reach
  members on their next session or refresh (up to ~30 minutes). Plugins
  appear in the Chat tab, Cowork and Claude Code. Cowork and Skills must both
  be enabled for the org to use marketplaces. Hooks and sub-agents run only
  in Cowork. Group targeting is Enterprise-only.
- **Not stated in the docs, ask the Owner / test:** whether Cowork is
  enabled for the org; what the skill
  sandbox can reach; whether a skill's instructions can drive the local
  Arena MCP tools [Likely, since a skill is instructions Claude reads, but
  untested]; and whether a plugin's `.mcp.json` reaches a local stdio server
  from the Chat tab.
- Who the org Owner is, and whether they'll add this repo as an org
  marketplace and set the plugin to Required (a one-time step, not per
  release, if auto-sync works).
- **Ask Quality (not IT):** whether this tooling counts as quality-system
  software ([](#sec:risks)). If it does, the plan gains validation deliverables.
  (Whether local workflows may write to production is decided: yes, after
  the interview, [](#sec:concepts).)
- Microsoft Word on users' work laptops (docx->pdf).
- Whether IT policy and antivirus allow a per-user, unsigned `setup.exe` that
  runs a bundled Python installer and `pandoc.exe` (no administrator rights
  are needed; [](#sec:what-ships)).
- Whether Windows Credential Manager is available and unrestricted in each
  user's Windows profile on work laptops.
- The attachment size limit on Dilon's mail, for the submission zip.
- Classic Outlook (COM) or new Outlook on users' laptops.
- Whether laptops can reach `api.github.com` and GitHub release downloads.
