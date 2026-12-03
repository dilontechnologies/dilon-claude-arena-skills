## Approaches Considered {#sec:approaches}

| Decision | Options | Chosen | Why |
|---|---|---|---|
| Where workflow logic lives | Skills (one per workflow); data files + MCP tools; hybrid (data + a thin behavior skill) | **Data files + MCP tools** (plus a thin behavior skill delivered by the plugin, [Entry Points](#sec:entry-points); pending spike 5) | Skill code runs in a sandbox that can't reach the laptop, and end users can't author or update skills without uploading a zip; a local MCP server is the one thing that already reaches Arena, the disk, Word and Outlook. |
| One MCP or two | Add the workflow tools ([What Ships](#sec:what-ships)) to the Arena MCP; second MCP | **Second MCP (`arena-workflows`)** | The Arena MCP's job is talking to Arena; file management, runs and compilation are a different job. |
| Enforcing allowed tools | Claude follows instructions; Arena MCP checks a permit; the workflows MCP re-hosts all write tools | **Arena MCP checks a permit file** | Servers can't see each other's calls, so enforcement has to be where the writes execute. Re-hosting 100+ write tools is a bigger change for the same result. |
| Workflow syntax | A: strict YAML with fixed step vocabulary; B: frontmatter + prose; C: step IDs + free guidance | **C, pure YAML** | A is too rigid and needs a release per step type; B gives corrections nothing to attach to. Users never read the files. |
| Sharing and promotion | SharePoint library + detector + GitHub issues; local versions + email submission | **Local versions + email submission** | OneDrive sync can't enforce a single shared version; at ≤10 users the developer can be the merge point. |
| Distribution | Installer zip by hand; SharePoint; GitHub Releases | **GitHub Releases (public repo)** | No credentials to ship; one source for code and definitions. Public exposure accepted by the developer ([Risks](#sec:risks)). |
| Run identity | Per-conversation tokens on every call; process-level claim | **Process-level claim file** | The server can't identify conversations. One claim per laptop is enough for one user. |
| Document rules | Per-type skills; one standard interaction + per-workflow content | **One standard interaction; workflows own content, category and associations** | Documents are used differently per workflow; only PL/RE breaks the standard flow. |
