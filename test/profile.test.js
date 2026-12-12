import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { mkdirSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";
import { fileURLToPath } from "node:url";
import JSON5 from "json5";

const pluginPath = fileURLToPath(new URL("../", import.meta.url));
const fixture = new URL("./hosted-fixture.mjs", import.meta.url);

test("setup and status use OpenClaw's active JSON5 profile", (t) => {
  const home = mkdtempSync(join(tmpdir(), "nessie-profiles-"));
  t.after(() => rmSync(home, { recursive: true, force: true }));
  const personal = join(home, ".openclaw", "openclaw.json");
  const work = join(home, ".openclaw-work", "openclaw.json");
  mkdirSync(join(home, ".openclaw"));
  mkdirSync(join(home, ".openclaw-work"));
  const original = JSON.stringify({ mcp: { servers: { nessie: {
    headers: { Authorization: "Bearer sk_nes_v1_personal" },
  } } } });
  writeFileSync(personal, original);
  const otherAuth = "Bearer ${OTHER_MCP_TOKEN}";
  const otherToken = "fixture-other-token";
  writeFileSync(work, `{
    // OpenClaw accepts comments, unquoted keys and trailing commas.
    plugins: {
      slots: { memory: "none" },
      allow: ["nessie-openclaw"], load: { paths: [${JSON.stringify(pluginPath)}] },
      entries: { "nessie-openclaw": { enabled: true } },
    },
    mcp: { servers: { other: {
      url: "https://example.invalid/mcp",
      transport: "streamable-http",
      headers: { Authorization: ${JSON.stringify(otherAuth)} },
    } } },
  }`, { mode: 0o600 });

  function run(...args) {
    const output = execFileSync("openclaw", ["--profile", "work", ...args, "--json"], {
      cwd: home,
      env: {
        PATH: process.env.PATH,
        HOME: home,
        NODE_OPTIONS: `--import=${fixture.href}`,
        NO_COLOR: "1",
        OTHER_MCP_TOKEN: otherToken,
      },
      encoding: "utf8",
      timeout: 90_000,
    });
    return JSON.parse(output);
  }

  const setup = run("nessie", "init", "--email", "test@example.invalid", "--code", "123456");
  assert.equal(setup.connected, true);
  assert.equal(readFileSync(personal, "utf8"), original);
  assert.equal(statSync(work).mode & 0o777, 0o600);

  // Read the saved JSON5 directly because OpenClaw can resolve references in memory.
  const saved = readFileSync(work, "utf8");
  const other = JSON5.parse(saved).mcp.servers.other;
  assert.equal(other?.headers?.Authorization, otherAuth, "setup must preserve the other server's Authorization header");
  assert.ok(!saved.includes(otherToken), "setup must not write the resolved token to disk");

  const status = run("nessie", "status");
  assert.equal(status.connected, true);
  assert.equal(status.toolCount, 1);
  // Independent check: OpenClaw itself must see the server.
  assert.deepEqual(Object.keys(run("mcp", "list")).sort(), ["nessie", "other"]);
});
