---
name: nessie-setup
description: Connect or reconnect OpenClaw to the user's Nessie account, or update the Nessie plugin. Use when the user asks to connect Nessie, when Nessie tools are missing or return an authentication error, and in place of any `openclaw nessie` command.
---

# Connect OpenClaw to Nessie

## Replaced instructions

The `nessie` skill still gives commands that do not work in this release. This
skill takes precedence wherever the two differ:

- **"Authentication Failures":** never run or suggest
  `openclaw nessie init --email <email>`, with or without `--code <code>`, or
  `openclaw nessie status`. The commands are not in this release. Follow
  "Connect" below.
- **"Skill Updates":** do not run
  `openclaw plugins update @nessielabs/nessie-openclaw`. Follow "Update the
  plugin" below.

## Check the connection

Run `openclaw mcp status` and look for `nessie`. If Nessie tools already work,
change nothing. Connections made with an earlier release keep working.

Never print the OpenClaw config file or a saved key into the chat.

## Connect

1. If `openclaw mcp status` does not list `nessie`, save the server:

   ```bash
   openclaw mcp add nessie --url "https://mcp.nessielabs.com/mcp?client=openclaw" --transport streamable-http --auth oauth --no-probe
   ```

   If it lists `nessie` but Nessie tools return an authentication error, switch
   the saved server to browser sign-in:

   ```bash
   openclaw mcp configure nessie --auth oauth
   ```

2. Start sign-in, and give the user the URL that the command prints:

   ```bash
   openclaw mcp login nessie
   ```

3. The user opens the URL, signs in to Nessie, and approves access. If their
   browser is on another device, the last page may not load. In that case the
   command output says how to finish sign-in from the address of that page. Ask
   the user to run that step in their own terminal, because the address holds a
   one-time code.

4. Start a new OpenClaw session, then run a Nessie check-in to confirm that the
   tools are available.

Do not ask the user for a Nessie API key or tell them to configure one
manually. An entitlement error means that the account needs a Nessie plan or
trial, and signing in again will not fix it.

## Update the plugin

Use the plugin id. The package name does not work for ClawHub installs:

```bash
openclaw plugins update nessie-openclaw
```

If OpenClaw says that the plugin requires capability consent, tell the user what
is new and ask before running the same command again with
`--accept-capabilities`.
