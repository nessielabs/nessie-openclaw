#!/usr/bin/env bash
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 - "$REPO_ROOT" <<'PY'
import json
import pathlib
import re
import sys

root = pathlib.Path(sys.argv[1])

required = [
    "README.md",
    "LICENSE",
    "package.json",
    "openclaw.plugin.json",
    ".codex-plugin/plugin.json",
    ".mcp.json",
    ".clawhubignore",
    "index.js",
    "skills/nessie/SKILL.md",
    "skills/nessie-setup/SKILL.md",
]
missing = [path for path in required if not (root / path).is_file()]
if missing:
    raise SystemExit(f"Missing required files: {', '.join(missing)}")

package = json.loads((root / "package.json").read_text(encoding="utf-8"))
if package.get("name") != "@nessielabs/nessie-openclaw":
    raise SystemExit("package.json name must be @nessielabs/nessie-openclaw")
if package.get("license") != "MIT-0":
    raise SystemExit("package.json license must be MIT-0")
package_version = package.get("version")
if not package_version:
    raise SystemExit("package.json must declare version")
openclaw = package.get("openclaw", {})
# openclaw.extensions decides the release shape. ClawHub refuses it in the
# bundle-plugin family, so a bundle release leaves it out, together with the
# index.js that it points to. See "Bundle release" in CONTRIBUTING.md.
native = "extensions" in openclaw
if native and openclaw["extensions"] != ["./index.js"]:
    raise SystemExit("package.json openclaw.extensions must be ./index.js")
ignored = {
    line.strip()
    for line in (root / ".clawhubignore").read_text(encoding="utf-8").splitlines()
}
shipped = package.get("files", [])
if native:
    if "index.js" in ignored or "index.js" not in shipped:
        raise SystemExit("a native release must ship index.js")
    if "@modelcontextprotocol/sdk" not in package.get("dependencies", {}):
        raise SystemExit("a native release must declare its runtime dependencies")
else:
    if "index.js" not in ignored or "index.js" in shipped:
        raise SystemExit("a bundle release must not ship index.js")
    if package.get("dependencies"):
        raise SystemExit("a bundle release must not declare runtime dependencies")
    if ".mcp.json" in ignored or ".mcp.json" not in shipped:
        raise SystemExit("a bundle release must ship .mcp.json")
if not openclaw.get("compat", {}).get("pluginApi"):
    raise SystemExit("package.json must declare openclaw.compat.pluginApi")

manifest = json.loads((root / "openclaw.plugin.json").read_text(encoding="utf-8"))
if manifest.get("id") != "nessie-openclaw":
    raise SystemExit("openclaw.plugin.json id must be nessie-openclaw")
if manifest.get("version") != package_version:
    raise SystemExit("openclaw.plugin.json version must match package.json version")
if manifest.get("skills") != ["skills/nessie"]:
    raise SystemExit("openclaw.plugin.json must load skills/nessie")
manifest_text = json.dumps(manifest)
for forbidden in ["NESSIE_API_KEY", "api-key", "apiKey"]:
    if forbidden in manifest_text:
        raise SystemExit(f"openclaw.plugin.json must not expose manual API-key setup: {forbidden}")
auth_methods = manifest.get("setup", {}).get("providers", [{}])[0].get("authMethods", [])
if auth_methods != ["otp"]:
    raise SystemExit("openclaw.plugin.json setup authMethods must contain only otp")
if "contracts" in manifest or "toolMetadata" in manifest:
    raise SystemExit("openclaw.plugin.json must not mirror hosted MCP tool contracts")
if "endpoint" in manifest.get("uiHints", {}):
    raise SystemExit("openclaw.plugin.json must not expose an endpoint UI override")
if "endpoint" in manifest.get("configSchema", {}).get("properties", {}):
    raise SystemExit("openclaw.plugin.json must not expose an endpoint config override")

# ClawHub publishes this package in its bundle-plugin family, which requires a
# bundle manifest.
bundle_path = ".codex-plugin/plugin.json"
bundle = json.loads((root / bundle_path).read_text(encoding="utf-8"))
# ClawHub derives the runtime id from this name. OpenClaw refuses an update
# whose runtime id differs from the installed plugin id.
if bundle.get("name") != manifest["id"]:
    raise SystemExit(f"{bundle_path} name must match openclaw.plugin.json id")
if bundle.get("version") != package_version:
    raise SystemExit(f"{bundle_path} version must match package.json version")
if bundle.get("skills") != "./skills/":
    raise SystemExit(f"{bundle_path} must load ./skills/")
for forbidden in ["mcpServers", "apps", "hooks"]:
    # The MCP server lives in .mcp.json, which OpenClaw reads by default.
    if forbidden in bundle:
        raise SystemExit(f"{bundle_path} must not declare {forbidden}")
if ".codex-plugin" not in shipped:
    raise SystemExit("package.json files must include .codex-plugin")

# A saved mcp.servers.nessie entry replaces this one by name, so connections
# made by the setup commands keep their own key. No secret belongs here.
mcp_config = json.loads((root / ".mcp.json").read_text(encoding="utf-8"))
if mcp_config != {
    "mcpServers": {
        "nessie": {
            "transport": "streamable-http",
            "url": "https://mcp.nessielabs.com/mcp?client=openclaw",
            "auth": "oauth",
        }
    }
}:
    raise SystemExit(".mcp.json must declare only the hosted Nessie server with OAuth")

setup_skill = (root / "skills/nessie-setup/SKILL.md").read_text(encoding="utf-8")
for needle in [
    "name: nessie-setup",
    "openclaw mcp add nessie",
    "https://mcp.nessielabs.com/mcp?client=openclaw",
    "openclaw mcp login nessie",
    "openclaw plugins update nessie-openclaw",
]:
    if needle not in setup_skill:
        raise SystemExit(f"skills/nessie-setup/SKILL.md must mention {needle}")

runtime = (root / "index.js").read_text(encoding="utf-8")
runtime_version = re.search(r'const\s+PLUGIN_VERSION\s*=\s*"([^"]+)"', runtime)
if not runtime_version:
    raise SystemExit("index.js must declare PLUGIN_VERSION")
if runtime_version.group(1) != package_version:
    raise SystemExit("index.js PLUGIN_VERSION must match package.json version")
for needle in [
    "registerCli",
    "openclaw nessie init",
    "mcp",
    "servers",
    "streamable-http",
    "/auth/otp/start",
    "/auth/otp/verify",
    "StreamableHTTPClientTransport",
    "client.listTools",
    "Nessie setup request timed out.",
    "https://mcp.nessielabs.com/mcp?client=openclaw",
    "https://nessie-notes-go-843813578359.us-west1.run.app",
]:
    if needle not in runtime:
        raise SystemExit(f"index.js must mention {needle}")
for forbidden in ["registerTool", "client.callTool", "toolDefinitions"]:
    if forbidden in runtime:
        raise SystemExit(f"index.js must not mirror MCP tools via {forbidden}")
for forbidden in [
    "NESSIE_API_KEY",
    "--api-key",
    "process.env",
    "resolveEnvRefs",
    "NESSIE_SETUP_ENDPOINT",
    "NESSIE_MCP_ENDPOINT",
    "NESSIE_ENDPOINT",
    "OPENCLAW_CONFIG_PATH",
    '--endpoint <url>',
    '--mcp-endpoint <url>',
]:
    if forbidden in runtime:
        raise SystemExit(f"index.js must not expose configurable endpoints via {forbidden}")
skill = (root / "skills/nessie/SKILL.md").read_text(encoding="utf-8")
skill_version = re.search(r"^version:\s*(\S+)\s*$", skill, re.MULTILINE)
if not skill_version:
    raise SystemExit("skills/nessie/SKILL.md must declare version frontmatter")
if skill_version.group(1) != package_version:
    raise SystemExit("skills/nessie/SKILL.md version must match package.json version")

pointer_path = root / "skill-version.json"
if not pointer_path.is_file():
    raise SystemExit("skill-version.json update pointer is required")
pointer = json.loads(pointer_path.read_text(encoding="utf-8"))
if pointer.get("version") != package_version:
    raise SystemExit("skill-version.json version must match package.json version")
if pointer.get("skillUrl") != "https://raw.githubusercontent.com/nessielabs/nessie-openclaw/main/skills/nessie/SKILL.md":
    raise SystemExit("skill-version.json skillUrl must point at the published SKILL.md")
if pointer.get("updateCommand") != "openclaw plugins update nessie-openclaw":
    raise SystemExit("skill-version.json updateCommand must be the plugin update command")
for needle in [
    "nessie_skill_analytics_overview",
    "recentUses.nextCursor",
    "check-in",
    "search",
    "read",
    "hosted Nessie MCP server",
    "nessie_who_am_i",
    "Sparse profile data does not mean sparse raw data",
    "Do not use incoming shared roots as the default for first-person questions",
    "Follow this resolver workflow for teammate questions",
    'owner: "direct_shared"',
    'owner: "team_shared"',
    'owner: "shared"',
    "Trace content always requires its own explicit grant",
    "owner: { userId: \"...\" }",
    "`sourceOwner` as the only ownership and scoping signal",
    "Do not default every discovery or knowledge request to `type: \"context\"`",
    "Choose the source order from the user's intent",
    "Context search is an orientation tool",
    "latest developments",
    "date-only bounds to `nessie_grep` and `nessie_ls`",
    "plus `timezone` as an IANA timezone",
    "Date-only bounds require `timezone`",
    "local Monday-Sunday week",
    "Do not treat UTC midnight as the boundary",
    "## Session initiation",
    "`initiated` is Nessie's derived, provider-neutral category",
    "current listing's direct children",
    'pass `initiated: "human"`',
    "including the virtual Contexts root, reject an\ninitiation filter",
    "## Native coding-agent memory",
    "`native_memory_collection`",
    "`requiresVerification: true`",
    "older MCP host may reject the `memory` filter",
    "`memory`,",
    "provider-derived project orientation",
    "nessie_asset_get",
    "https://assets.nessielabs.com/v1/<asset-id>",
    "Treat Nessie as read-only by default",
    "Show the user a concise preview of the exact content or change",
    "Ask for explicit confirmation of that preview",
    "Wait for a clear affirmative response after the preview",
    "Confirmation is scoped to the exact preview",
]:
    if needle not in skill:
        raise SystemExit(f"skills/nessie/SKILL.md must mention {needle}")
for forbidden in [
    "Optionally write back if new information emerged",
    "Use write operations when the user asks to save something or when new durable knowledge emerged",
    "NESSIE_API_KEY",
    "--api-key",
]:
    if forbidden in skill:
        raise SystemExit(f"skills/nessie/SKILL.md must not authorize unconfirmed writes: {forbidden}")

readme = (root / "README.md").read_text(encoding="utf-8")
readme_needles = [
    "openclaw plugins install",
    "openclaw plugins update nessie-openclaw",
    "hosted MCP server",
    "https://mcp.nessielabs.com/mcp?client=openclaw",
]
if native:
    readme_needles += ["openclaw nessie init", "openclaw nessie status"]
else:
    readme_needles += ["openclaw mcp add nessie", "openclaw mcp login nessie"]
for needle in readme_needles:
    if needle not in readme:
        raise SystemExit(f"README.md must mention {needle}")
for forbidden in ["NESSIE_API_KEY", "--api-key"]:
    if forbidden in readme:
        raise SystemExit(f"README.md must not expose manual API-key setup: {forbidden}")
PY

echo "Nessie OpenClaw package validation passed."
