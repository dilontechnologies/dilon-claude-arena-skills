## Users and Environment {#sec:users-environment}

- **End users:** at most ~10 floor operators, reviewers and engineers.
  Claude Desktop only — no Claude Code, no GitHub accounts.
- **Install scope:** one install per user, on that user's own work laptop,
  used only by them.
- **Arena access:** through the Arena MCP server, which is moving to its own
  repository (plain Arena communication, with opt-in permit and logging
  features and no tie to this repo). This repo pins a released version;
  the installer (a `setup.exe` built from `installer/Install-ArenaMCP.ps1`)
  installs it locally and registers it with Claude Desktop. *(Pending [Spike 6], deferred (developer's decision 2026-12-03).)*
- **Distribution:** this repository, which is **public** (confirmed
  2026-12-03; DECIDED by the developer that it stays public), read without
  credentials: the org plugin marketplace syncs the plugin from it ([](#sec:updates))
  and GitHub Releases carry the installer and definitions bundle.
  *(Pending [Spike 5], deferred (developer's decision 2026-12-03); pending [Spike 6], deferred (developer's decision 2026-12-03).)*
  See [](#sec:risks) for what may and may not go into it.
- **Developer:** Claude Code with this repo; maintains the project with AI
  assistance. Receives submissions by email.
- **Quality:** signs off releases by email; no GitHub access.
