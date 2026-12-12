// Preload in the temporary OpenClaw process. No Nessie account or network required.
globalThis.fetch = async (url, init = {}) => {
  const body = JSON.parse(init.body || "{}");
  if (String(url).endsWith("/auth/otp/verify")) {
    return Response.json({ api_key: "sk_nes_v1_work" });
  }
  if (String(url) !== "https://mcp.nessielabs.com/mcp?client=openclaw" ||
      new Headers(init.headers).get("authorization") !== "Bearer sk_nes_v1_work") {
    throw new Error("Unexpected URL or credential");
  }
  if (init.method === "GET") return new Response(null, { status: 405 });
  if (body.method === "notifications/initialized") return new Response(null, { status: 202 });
  const result = body.method === "initialize"
    ? { protocolVersion: body.params.protocolVersion, capabilities: { tools: {} },
        serverInfo: { name: "fixture", version: "1.0" } }
    : { tools: [{ name: "nessie_grep", inputSchema: { type: "object" } }] };
  return Response.json({ jsonrpc: "2.0", id: body.id, result });
};
