// Use the unpacked Hex package in CI and the checkout for local checks.
import assert from "node:assert/strict";
import { readFileSync, readdirSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import test from "node:test";

const root = resolve(process.env.JIDOKA_UI_PATH || ".");
const assets = join(root, "priv/static");

test("the package registers the hooks used by the components", async () => {
  const { hooks } = await import(pathToFileURL(join(assets, "jidoka_ui/hooks.js")));
  const used = new Set();
  const lib = join(root, "lib");

  for (const file of readdirSync(lib, { recursive: true })) {
    if (!file.endsWith(".ex")) continue;
    const source = readFileSync(join(lib, file), "utf8");
    // Include both literal names and conditional hooks such as {@autosize && "Autosize"}.
    for (const [, name] of source.matchAll(/phx-hook=(?:\{[^"\n]*)?"(\w+)"/g)) {
      used.add(name);
    }
  }

  assert.deepEqual(new Set(Object.keys(hooks)), used);
});

test("the stylesheet includes its local imports and font files", () => {
  const files = new Set([join(assets, "jidoka_ui.css")]);

  for (const file of files) {
    const content = readFileSync(file);
    assert.ok(content.length, file);
    if (!file.endsWith(".css")) continue;

    for (const [, path] of content.toString().matchAll(/(?:@import\s+|url\()["'](\.\.?\/[^"']+)["']/g)) {
      files.add(resolve(dirname(file), path));
    }
  }
});
