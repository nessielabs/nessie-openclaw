# Nessie OpenClaw

Nessie OpenClaw is the public OpenClaw plugin for connecting an OpenClaw agent
to a user's Nessie context library.

It is published on ClawHub as a bundle: the Nessie skill, a setup skill, and the
address of Nessie's hosted MCP server. After you sign in, OpenClaw's MCP client
discovers the hosted Nessie tools directly from
`https://mcp.nessielabs.com/mcp?client=openclaw`.

The `client=openclaw` marker uses the same hosted MCP route as every other
Nessie connector. It only provides a bounded client-surface label for usage
telemetry.

## Install

This release needs OpenClaw 2026.6.1 or later.

```bash
openclaw plugins install clawhub:@nessielabs/nessie-openclaw
openclaw plugins enable nessie-openclaw
```

For local development:

```bash
openclaw plugins install --link .
openclaw plugins enable nessie-openclaw
```

Newer OpenClaw releases stop and ask you to approve what a plugin adds. This one
adds the two skills and the hosted Nessie server. After reviewing them, run the
same command again with `--accept-capabilities`.

Restart the OpenClaw gateway/session after installation so the bundled skills
are loaded.

## Connect to Nessie

Save the hosted server with browser sign-in, then sign in:

```bash
openclaw mcp add nessie --url "https://mcp.nessielabs.com/mcp?client=openclaw" --transport streamable-http --auth oauth --no-probe
openclaw mcp login nessie
```

Open the URL that `login` prints, sign in to Nessie, and approve access. If your
browser is on another device, follow the command's output to finish with the code
from the address of the last page. OpenClaw stores the sign-in in its own state
folder.

You can also ask OpenClaw to connect Nessie, and it will follow the setup skill.

### If you connected with an earlier release

Releases up to 0.1.51 connected with `openclaw nessie init`. That command and
`openclaw nessie status` are not in this release. Your saved connection is
separate from the plugin and keeps working after the update. If it ever stops
working, switch it to browser sign-in:

```bash
openclaw mcp configure nessie --auth oauth
openclaw mcp login nessie
```

The Nessie backend remains authoritative for access control. Each sign-in
or saved key maps to a Nessie user server-side, and each MCP request is still
checked against the user's Pro/trial entitlement.

## Agent Behavior

The bundled skill teaches OpenClaw to:

- run a Nessie check-in when the user asks for it;
- search Nessie before answering questions about prior work, decisions,
  projects, conversations, notes, or saved context;
- use read-only Claude Code and Codex native memory to orient project research,
  then verify it against transcripts or repository files;
- read full sources before making strong claims;
- create or update Nessie contexts only when the user asks to save durable
  knowledge.

This package does not duplicate or reimplement Nessie's MCP tool schemas.
OpenClaw discovers the tool names, descriptions, and parameters from the hosted
MCP server after setup.

Future releases can be picked up with:

```bash
openclaw plugins update nessie-openclaw
```

Updating from 0.1.51 or earlier can ask for the same approval, because the setup
skill and the hosted server are new.

## Validate

```bash
npm run validate
```
