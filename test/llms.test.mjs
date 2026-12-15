// llms.txt and llms-full.txt are generated (tools/gen-llms.mjs) from these pages and the SDK's
// agent rules. When an SDK checkout is available they must match it.
import test from "node:test"; import assert from "node:assert/strict";
import {readFile} from "node:fs/promises";
import {join} from "node:path";
import {render} from "../tools/gen-llms.mjs";
import {findSdk} from "../tools/gen-reference.mjs";

test("llms.txt and llms-full.txt match the pages and the SDK", async t => {
  const sdk = await findSdk([]);
  if (!sdk) return t.skip("no SDK checkout (set SIXM_SDK)");
  try { await readFile(join(sdk, "template", "AGENTS.md")); }
  catch { return t.skip("the SDK checkout has no template/AGENTS.md yet"); }
  for (const [name, text] of await render(sdk))
    assert.equal((await readFile(new URL(`../${name}`, import.meta.url), "utf8")).replace(/\r\n/g, "\n"), text,
      `${name} is out of date: node tools/gen-llms.mjs --sdk <sdk>`);
});

test("llms-full.txt holds the agent rules and every namespace", async () => {
  const full = await readFile(new URL("../llms-full.txt", import.meta.url), "utf8");
  assert.match(full, /Identity comes from the connection/);
  assert.match(full, /online\.activities/);
  for (const ns of ["msix.store", "msix.economy", "msix.online", "msix.ui"]) assert.ok(full.includes(`Page: reference/${ns}.md`), ns);
});
