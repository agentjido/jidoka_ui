// Runs the keyboard contract suites in headless Chromium with no npm packages.
// Usage: node scripts/contracts/run.mjs [base-url] [suite ...]
// Base URL defaults to http://localhost:4113. CHROME sets the browser binary.
// The script exits with status 1 when a row fails.
import { spawn } from "node:child_process";
import { readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join, dirname } from "node:path";
import { fileURLToPath } from "node:url";

const here = dirname(fileURLToPath(import.meta.url));
const source = readFileSync(join(here, "../../storybook/priv/static/preview/contracts.js"), "utf8");
const [base = "http://localhost:4113", ...only] = process.argv.slice(2);
const chrome =
  process.env.CHROME ||
  join(homedir(), "Library/Caches/ms-playwright/chromium_headless_shell-1255/chrome-headless-shell-mac-arm64/chrome-headless-shell");

const port = 9300 + Math.floor(Math.random() * 500);
const proc = spawn(chrome, [`--remote-debugging-port=${port}`, "--headless", "--window-size=1280,800", "about:blank"], {
  stdio: "ignore"
});

const sleep = (ms) => new Promise((r) => setTimeout(r, ms));

async function target() {
  for (let i = 0; i < 50; i++) {
    try {
      const list = await (await fetch(`http://127.0.0.1:${port}/json/list`)).json();
      const page = list.find((t) => t.type === "page");
      if (page) return page.webSocketDebuggerUrl;
    } catch {}
    await sleep(100);
  }
  throw new Error("Chromium did not start");
}

const ws = new WebSocket(await target());
await new Promise((r) => ws.addEventListener("open", r, { once: true }));
let id = 0;
const pending = new Map();
ws.addEventListener("message", (event) => {
  const msg = JSON.parse(event.data);
  if (msg.id && pending.has(msg.id)) {
    pending.get(msg.id)(msg);
    pending.delete(msg.id);
  }
});
const send = (method, params = {}) =>
  new Promise((resolve) => {
    id += 1;
    pending.set(id, resolve);
    ws.send(JSON.stringify({ id, method, params }));
  });
const evaluate = async (expression) => {
  const { result } = await send("Runtime.evaluate", { expression, awaitPromise: true, returnByValue: true });
  if (result.exceptionDetails) throw new Error(result.exceptionDetails.text);
  return result.result.value;
};

await send("Page.enable");
await send("Runtime.enable");
const names = only.length ? only : await (async () => {
  await send("Page.navigate", { url: `${base}/storybook` });
  await sleep(1000);
  await evaluate(source);
  return evaluate("Object.keys(JidokaContracts.suites)");
})();

const results = [];
for (const name of names) {
  await evaluate(source);
  const story = await evaluate(`JidokaContracts.suites[${JSON.stringify(name)}].story`);
  await send("Page.navigate", { url: base + story });
  await sleep(1500);
  await evaluate(source);
  results.push(...(await evaluate(`JidokaContracts.run(${JSON.stringify(name)})`)));
}

for (const r of results) console.log(`${r.pass ? "pass" : "FAIL"}  ${r.suite}: ${r.row}${r.error ? ` — ${r.error}` : ""}`);
const failed = results.filter((r) => !r.pass).length;
console.log(`${results.length - failed} of ${results.length} rows pass.`);
ws.close();
proc.kill();
process.exit(failed ? 1 : 0);
