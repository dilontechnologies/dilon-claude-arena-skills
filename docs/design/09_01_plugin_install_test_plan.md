### Test Plan: Install the MCP Servers With the Plugin (Deferred) {#sec:plugin-install-test-plan}

*[Spike 6], deferred (developer's decision 2026-12-03): the design stays on Design B until this is run.*

**Why:** if the plugin can carry the servers, server code and shipped
definitions update through the plugin sync, the installer shrinks to a
one-time setup, and two risks ([](#sec:risks) "Code updates are manual", the
GitHub-release update machinery in [](#sec:updates)) largely go away.

**Setup (throwaway, nothing sensitive):** a separate **test marketplace
repo** (not this one), added by the Owner as an org marketplace with
auto-sync on and the plugin set to Required. The test plugin contains:

- a `.mcp.json` declaring a trivial stdio server `probe` (Python) with one
  tool, `probe_env`, and a second server `probe-b`;
- a skill that tells Claude to call `probe_env` and report;
- a small bundled file `definitions\probe.yaml`.

`probe_env` reports: operating system and user home path; whether it can
create `%USERPROFILE%\.dilon-arena\probe.txt`; whether it can start Word and
Outlook through COM (then quit them); its own plugin directory and whether it
can read `definitions\probe.yaml`; the Python version and whether `mcp`,
`httpx` and `pyyaml` import; and whether it can read a credential-shaped
value from a user-level environment variable and from a file in
`.dilon-arena\` (never from the plugin).

Before the Owner adds the test marketplace, run the `plugin-dev`
`plugin-validator` agent on the test plugin, so structure errors don't get
mistaken for platform behavior.

**Expected mechanics** (from the `plugin-dev` plugin's MCP and structure
guidance, which describes **Claude Code**; Desktop is what this test
verifies):

- `.mcp.json` at the plugin root (or `mcpServers` in `plugin.json`). A stdio
  entry takes `command`, `args` and `env`. Paths into the plugin use
  `${CLAUDE_PLUGIN_ROOT}`; user environment variables expand as `${VAR}`.
- Servers start when the plugin is enabled; configuration changes need a
  restart.
- Bundled tools are named `mcp__plugin_<plugin>_<server>__<tool>`.
- The guidance is silent on provisioning Python dependencies (check 4).

**Code changes the plugin route would need** (found in
`arena_mcp/server/config.py` and `installer/Install-ArenaMCP.ps1`):

- `load_dotenv()` finds `.env` by searching from the server's own folder,
  which under a plugin is the directory a sync replaces. Credentials must
  come from `env` entries in `.mcp.json` (user-level environment variables)
  or from an explicit path in `.dilon-arena\`. Credentials never go in the
  repo.
- `ENVIRONMENTS_DIR` and `ACTIVE_ENV_STATE_FILE` are fixed under the install
  root with no override; `snapshots\` already honors `ARENA_SNAPSHOT_DIR`.
  All three move to `.dilon-arena\`.
- The installer writes a `claude_desktop_config.json` entry for the server.
  Under Design A it must stop doing so (or the installer-registered and
  plugin-bundled copies collide, check 9).

**Checks (record pass/fail and what was observed):**

#. **Install:** the plugin reaches a member's laptop and appears in the Chat
   tab with no manual member action.
#. **Launch location:** the server runs on the laptop, not in a Cowork VM
   (home path is the user's Windows profile; can write to `.dilon-arena\`).
#. **Local capabilities:** Word and Outlook COM start (and which Outlook:
   classic or new).
#. **Dependencies:** try (a) the system Python with a one-time venv created
   outside the plugin directory, and (b) a launcher that needs no setup
   (for example `uv run` with inline dependencies, if `uv` is allowed).
   Record which works without admin rights, and the first-launch time
   against any startup timeout.
#. **Plugin directory:** the server finds its own directory and reads the
   bundled file. A file the server writes inside the plugin directory is
   **lost** on the next sync (confirms state must live outside it).
#. **Credentials:** the server reads secrets from outside the plugin; if
   Desktop offers a per-user prompt for plugin settings, test that too.
#. **Update:** push version 2 (changed tool output and changed bundled
   file). Record: time to reach the laptop; whether a running session keeps
   the old server until Desktop restarts; whether the sync fails or
   half-applies while the server is running (Windows locks files in use);
   that `.dilon-arena\` contents survive.
#. **Two servers:** both start, and both can read and write one shared file
   in `.dilon-arena\` (the permit-file contract, [](#sec:how-pieces-fit)).
#. **Tool names:** record how bundled tools are named to Claude (the
   installer-registered server appears as `mcp__arena__*`; plugin-bundled
   ones as `mcp__plugin_<plugin>_<server>__*`) and confirm the skill text
   and the permit check, which use bare tool names, still work. Also check
   a plugin-bundled and an installer-registered copy of the same server
   don't collide.
#. **Real server, read-only:** repeat 1–3 and 5–7 with the real Arena MCP
   in the test plugin, calling only read tools (`whoami`, `get_item`)
   against the developer's own environment. No writes, no claim.

**Decision:**

| Result | Design |
|---|---|
| Checks 1–9 pass | **Design A:** the plugin carries the skills, both servers and the shipped definitions. The installer becomes one-time setup (prerequisites, credentials). Server state moves out of the install root. The change notice ([Updates](#sec:updates)) diffs the plugin's bundled definitions against `acknowledged\`; the GitHub-API check, `apply_update` and manifest hashes are dropped. |
| Launch works, but dependencies or credentials fail (4 or 6) | **Design A′:** the plugin carries skills, server code and definitions; the installer remains for the venv, dependencies and credentials, and the plugin's `.mcp.json` points at that venv. |
| The server doesn't launch on the laptop or isn't reachable from the Chat tab (1 or 2) | **Design B (current text):** installer plus GitHub Releases deliver servers and definitions; the plugin carries the skills only. |
