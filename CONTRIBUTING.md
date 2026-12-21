# Contributing

Thanks for improving `@nessielabs/nessie-openclaw`. This plugin is small and
mostly documentation (the Nessie skill), but every change ships as a versioned
npm package, so a few release mechanics apply. Most of them are automated.

## Setup

Run `npm install` once after cloning. Its `prepare` script points
`core.hooksPath` at `scripts/hooks`, which installs the pre-commit hook below.

## Versioning is automatic

This project follows [Semantic Versioning](https://semver.org/spec/v2.0.0.html).
When you stage a change to shipped plugin content (`skills/`, `index.js`,
`openclaw.plugin.json`, `.codex-plugin/`, or `.mcp.json`), the pre-commit hook
auto-bumps the **patch** version and keeps the six locations `scripts/validate.sh` enforces in
lockstep:

1. `package.json` - `"version"`
2. `openclaw.plugin.json` - `"version"`
3. `.codex-plugin/plugin.json` - `"version"`
4. `index.js` - `const PLUGIN_VERSION = "..."`
5. `skills/nessie/SKILL.md` - the `version:` frontmatter field
6. `skill-version.json` - `"version"`

You do not bump these by hand for a normal change.

**Minor or major bumps:** stage a hand-edited `package.json` version in your
commit. The hook sees `package.json` already staged and leaves your value alone
(including the other five files, so set them yourself to match).

## Bundle release

ClawHub lists this package in its `bundle-plugin` family. It refuses packages
in that family that declare `openclaw.extensions`, and only its maintainers can
change a package's family. Until they move this one to `code-plugin`, releases
are bundles:

- `.codex-plugin/plugin.json` is the bundle manifest. Its `name` must stay
  `nessie-openclaw`, because ClawHub derives the plugin's runtime id from it.
- `.mcp.json` declares the hosted server. A user's own `mcp.servers.nessie`
  entry replaces it, so existing connections are untouched.
- `skills/nessie-setup` explains how to connect without the setup commands. It
  is maintained here and is not part of the skill sync.
- `index.js` still holds the `openclaw nessie` commands and CI still tests them,
  but `.clawhubignore` keeps the file out of the release.

To bring the setup commands back once the family is `code-plugin`:

1. In `package.json`, add `"extensions": ["./index.js"]` under `openclaw`, move
   `devDependencies` back to `dependencies`, add `index.js` to `files`, and set
   `minGatewayVersion` back to `2026.4.25`.
2. Remove `index.js` from `.clawhubignore`.
3. Remove `skills/nessie-setup` and `.mcp.json`, with their checks in
   `scripts/validate.sh`, and restore the `openclaw nessie` steps in `README.md`.
4. Publish with `--family code-plugin`.

`scripts/validate.sh` reads `openclaw.extensions` to decide which shape to check.

## The CHANGELOG is auto-stubbed

The same hook prepends a dated entry to `CHANGELOG.md` for the new version with a
default bullet derived from what changed. **Refine that bullet into a concise,
user-facing line before pushing** - the changelog ships inside the published
package (it is listed in `package.json` `files`). Keep the existing format:

```
## X.Y.Z - YYYY-MM-DD

- Skill: one line per user-visible change.
```

Use a hyphen (not an em dash) in the header, matching the rest of the file.

## Before you push

Run the validator, which checks the required files, the cross-file version
match, and the plugin contract:

```
npm run validate
```

## Releasing

Each release is tagged `vX.Y.Z` on the commit that carries that version, matching
the `CHANGELOG.md` header. Tagging happens at release time, not in the feature
PR.
