### Entry Points {#sec:entry-points}

User-callable, by plain request or as an MCP prompt in Desktop's prompt
picker (served by the `arena-workflows` MCP) *(Pending [Spike 1].)*:

| Entry point | Does |
|---|---|
| **Run** | Finds and executes the matching workflow ([Run](#sec:run)); offers to resume open runs first. |
| **Browse** | Lists available workflows with trust level. |
| **Define** | Interviews the user into a new local workflow ([Define](#sec:define)). |
| **Refine** | Changes the user's working version; also offered after a run with corrections ([Refinement](#sec:refinement)). Includes **revert to shipped** and **restore an archived version** ([Updates](#sec:updates)). |
| **Validate** | Syntax + SOP currency check on demand ([Validate Workflow](#sec:validate-workflow)). |
| **Export** | Writes one standalone validated file to send by email or Teams. |
| **Import** | Validates a received file, shows a preview, saves it as `local` ([Import Safety](#sec:import-safety)). |
| **Send to developer** | Builds a submission, shows the draft for the user's approval and sends it ([Gates and Submission](#sec:gates-submission); pending [Spike 3]). |
| **Update** | Applies a pending definition update ([Updates](#sec:updates)). |
| **Download documents** | Fetches documents from Arena into the user's Downloads folder ([Download Documents (Utility Command)](#sec:download-documents)). A utility command, not a workflow. |
| **Search items** | Finds items in Arena and shows a compact list ([Search Items (Utility Command)](#sec:search-items)). A utility command, not a workflow. |
| **SOP index** | Lists, searches and refreshes the SOP index ([SOP Index](#sec:sop-index)). A utility command, not a workflow. |
| **Health check** | Checks the installation on the user's laptop and reports what works ([Health Check (Utility Command)](#sec:health-check)). A utility command, not a workflow. |

Developer-only (Claude Code): **intake and verification** of submissions
(statuses, reminders), and **release** — merge `in progress` submissions,
bump versions, cut the GitHub release ([](#sec:verification)).
Developer-only (Claude Desktop): the
**replay skill** for the harness's Desktop tier ([](#sec:harness)), which is not
in the shipped plugin.

**Behavior layer: skills delivered by a plugin.** This repo is already a
plugin marketplace (`.claude-plugin/marketplace.json`, plugin
`dilon-arena-skills`). The plugin keeps that role but carries the new
behavior skill instead of the per-document skills. The org Owner adds
this repo as an organization marketplace with the plugin set to
**Required**, and members receive it and its updates through the platform's
own sync ([](#sec:updates)). The `arena-workflows` server's `instructions` stay as a
short fallback repeating the two essential rules. *(Pending [Spike 1].)*
*(Claude's call, pending [Spike 5], deferred (developer's decision 2026-12-03).)*
The skill holds the stable how-to: call `list_workflows`
(passing the skill's own `skill_version`) before any Arena task, how to run,
define and refine a workflow, how to relay `update_notice` and
`change_notice`, and the [](#sec:workflow-scope) scope rules. It holds **no workflow
definitions and no per-workflow content**; those live in the MCP's local
files ([](#sec:storage-layout)). Don't rely on plugin hooks or sub-agents: they run only in
Cowork, not in Chat.

**The behavior skill: one skill, its version, its limits, its check.**
*(Pending [Spike 5], deferred (developer's decision 2026-12-03).)*

- **One skill.** The plugin carries exactly one behavior skill,
  `dilon-arena-workflows`. A long skill is split into reference files inside
  its own folder, loaded only when needed, not into extra skills: each
  skill's description decides when Claude loads it, so several would compete
  for the same request, and the text specific to one entry point already
  lives in the MCP prompts above. *(DECIDED.)*
- **`skill_version`.** A whole number, bumped only when the skill must
  change because the server changed (a tool renamed, a notice added). It is
  separate from the plugin version, which still bumps every release
  ([](#sec:updates)). The server holds the minimum it needs, and
  `list_workflows` compares against it. A skill that passes no `skill_version`
  is treated as version 0, so as outdated. *(DECIDED.)*
- **An outdated skill is a notice, not a block.** When `list_workflows`
  returns `skill_outdated`, Claude tells the user to refresh the plugin in
  Claude Desktop and to tell the developer if it persists. The server keeps
  working. The rules that matter, the claim and the permit file
  ([](#sec:how-pieces-fit)), are enforced by the server, so a stale skill can
  make a conversation clumsier but cannot make a write unsafe. *(DECIDED.)*
- **How the skill is checked.** By a separate on-demand harness that replays
  scripted scenarios, run by the developer before a release and never part of
  CI or the `pytest` suite ([](#sec:harness)). *(DECIDED.)*

#### Download Documents (Utility Command) {#sec:download-documents}

Gets documents from Arena and saves them to the user's Downloads folder. It
is read-only toward Arena, so it is **not a workflow**: no run, no claim, no
run folder ([](#sec:workflow-scope)).

**Where it lives.** In the `arena-workflows` MCP, as the tool
`download_documents` and an MCP prompt. The Arena MCP stays an Arena-only
integration and doesn't write to disk. `arena-workflows` calls the Arena
MCP's read tools as a client ([](#sec:document-interaction)), receives the file bytes, and writes the
file. The bytes travel between the two servers and never through Claude's
conversation, which avoids the problem `get_file_content` warns about (its
base64 payload otherwise lands in the context). *(Claude's call, pending
[Spike 1] and [Spike 7].)*

**What can be requested** (resolved by code, not by Claude):

- one file, by file number or GUID;
- an item, by item number: its primary file or all its files, at the
  effective revision or a named one;
- later, if wanted: the files attached to a change.

If a request matches more than one file, the tool returns the list and Claude
asks the user which.

**Rules**

- **Destination:** the Windows Downloads known folder, resolved with the
  Windows API rather than assuming `%USERPROFILE%\Downloads`, since OneDrive
  folder redirection can move it. `download_dir` in `config.yaml` overrides.
- **File name:** the Arena file's name, which already follows the standard
  `<Item Number> Rev <Revision>.<ext>`, sanitized (no path separators, no
  reserved Windows names). It never overwrites: an existing name gets
  ` (1)`, ` (2)`, and so on.
- **Revision:** effective by default. A WORKING or SUPERSEDED revision only
  when named, and the result always says which revision was fetched.
- **Size:** refuses files above `max_download_mb` (default 100), showing the
  size so the user can raise it. `get_file_content` returns base64, so about
  1.33 times the file size sits in memory in each server. Very large files
  would need a streaming download tool in the Arena MCP (not adopted).
- **Log:** each download appends one line to `.dilon-arena\downloads.jsonl`:
  time, item number, file GUID, file name, revision, size, SHA-256 and the
  saved path. Local only.
- **Plain copies.** A download is the file's content as Arena returns it
  (`get_file_content`). There is no watermarking or controlled-copy handling.
  *(DECIDED by the developer: uncontrolled copies are out of scope.)*

#### Search Items (Utility Command) {#sec:search-items}

Finds items in Arena and returns a compact list. It is read-only, so like
downloading it is **not a workflow**: no run, no claim, no run folder ([](#sec:workflow-scope)).

**Why a command, when the Arena MCP already has `search_items`.** That tool
returns raw Arena records, up to 100 per page, and every record lands in
Claude's context. `find_items`, in the `arena-workflows` MCP, calls
`search_items` through the Arena MCP client ([](#sec:document-interaction)) and returns one short row
per item. A search then costs little context, and the rows have a stable
shape that other commands can take as input. *(Claude's call, pending
[Spike 7]. The alternative is a `compact` option on the Arena MCP's own `search_items`; I
chose one place that shapes results for the user-facing commands.)*

**Input:** free text, plus optional filters: an item-number pattern
(`WI-*`), name, category **name**, lifecycle phase name, revision, owner.
Code resolves category and phase names to the GUIDs Arena filters on, so
Claude never has to look them up.

**Output:** at most 25 rows (configurable; an offset pages through more).
Each row has the item number, name, category, revision, lifecycle phase, and
the last-modified date if Arena returns it (the builder confirms the
fields). It also gives the total match count when Arena provides it, and
"25 or more" when it doesn't.

**Follow-ups:** the item number in a row is the input that
`download_documents` ([](#sec:download-documents)) and workflows accept, so "find it, then
download it" is two commands.

**Out of scope for now:** searching files, changes, quality processes or
suppliers. The Arena MCP already has search tools for those, and the same
wrapper can be added later.

**Not logged.** A read that changes nothing and isn't part of a run leaves
no record, unlike downloads, which write a file to the laptop ([](#sec:download-documents)).

#### Health Check (Utility Command) {#sec:health-check}

Checks the installation on the user's laptop and reports what works and what
does not. It reads and never writes to Arena, so it is **not a workflow**: no
run, no claim, no run folder ([](#sec:workflow-scope)). Every user has it.
*(DECIDED.)*

**Where it lives.** In the `arena-workflows` MCP, as one tool (`health_check`,
name not settled) and an MCP prompt, like the other utility commands. It is
not a second skill: the plugin carries exactly one behavior skill (above). That
skill tells Claude to run the tool and relay the result as it is, without
interpreting or repairing anything. The result comes from code, not from
Claude's opinion: one pass or fail per check, each with a short reason in
plain words. The tool reaches the Arena MCP as a client, as the other utility
commands do ([](#sec:document-interaction)). *(Claude's call, pending
[Spike 1] and [Spike 7].)*

**The checks.** *(Claude's call.)*

- both servers start and answer (the tool starts the Arena MCP child if it is
  not running, [](#sec:how-pieces-fit));
- the Arena `whoami` call succeeds with the user's own credentials;
- the active Arena environment is the production environment named in
  `config.yaml` ([](#sec:run));
- `list_workflows` answers, and the result says whether the skill is outdated
  (`skill_outdated`, relayed as above). A result that reaches Claude also shows
  the skill is installed and Claude can call the tools;
- the `.dilon-arena\` folder is writable (the tool creates and removes one
  small file);
- Word and Outlook start through COM and then quit. It quits only an
  instance it started itself and leaves one the user already had open
  *(pending [Spike 3])*.

**What it never does:** write to Arena, claim a run, start a run, or change
any file other than the small file in the writable check.

**Install-time `check_deps`.** The installer's post-install `check_deps`
([](#sec:what-ships)) checks the compiler dependencies once, at install. The
health check runs on demand at any time and does not replace it.
