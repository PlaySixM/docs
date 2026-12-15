// The cookbook shows the code that is tested: every recipe page shows its resource's main.lua,
// resource.toml and test.lua verbatim, and the tests pass with the SDK's offline test kit when
// Lua 5.4 and an SDK checkout are available (SIXM_SDK, or ../sdk or .sdk next to this checkout).
import test from "node:test"; import assert from "node:assert/strict";
import {readdir, readFile, access} from "node:fs/promises";
import {spawnSync} from "node:child_process";
import {fileURLToPath} from "node:url";
import {join, resolve} from "node:path";

const root = fileURLToPath(new URL("../", import.meta.url));
const cookbook = join(root, "cookbook");
const resources = join(cookbook, "resources");
const blocks = text => [...text.matchAll(/```[a-z]*\n([\s\S]*?)\n```/g)].map(m => m[1] + "\n");
const read = p => readFile(p, "utf8").then(t => t.replace(/\r\n/g, "\n"));

async function recipes() {
  const pages = (await readdir(cookbook)).filter(n => n.endsWith(".md") && n !== "README.md");
  const out = [];
  for (const page of pages) {
    const text = await read(join(cookbook, page));
    const ids = [...new Set([...text.matchAll(/\]\(resources\/([a-z0-9._-]+)\/\)/g)].map(m => m[1]))];
    out.push({page, text, ids});
  }
  return out;
}

test("every recipe is listed in the cookbook index and the front page", async () => {
  const index = await read(join(cookbook, "README.md"));
  const front = await read(join(root, "README.md"));
  const list = await recipes();
  assert.ok(list.length >= 10, "at least 10 recipes");
  for (const {page} of list) {
    assert.ok(index.includes(`](${page})`), `cookbook/README.md lists ${page}`);
    assert.ok(front.includes(`](cookbook/${page})`), `README.md lists ${page}`);
  }
});

test("recipe pages show their resources' files exactly as tested", async () => {
  const used = new Set();
  for (const {page, text, ids} of await recipes()) {
    const shown = new Set(blocks(text));
    for (const id of ids) {
      used.add(id);
      for (const file of ["resource.toml", "main.lua", "test.lua"]) {
        const content = await read(join(resources, id, file));
        assert.ok(shown.has(content), `${page} shows ${id}/${file} as it is in cookbook/resources`);
      }
    }
    // A block that starts with a file name comment is that file.
    for (const block of blocks(text)) {
      const m = block.match(/^(?:--|#|\/\/) ([\w.-]+\.(?:lua|toml|js))\n/);
      if (!m || ids.length !== 1) continue;
      const path = (await readdir(join(resources, ids[0]), {recursive: true})).map(p => p.replaceAll("\\", "/"))
        .find(p => p === m[1] || p.endsWith("/" + m[1]));
      assert.ok(path, `${page}: ${m[1]} is not a file of ${ids[0]}`);
      assert.equal(block, await read(join(resources, ids[0], path)), `${page}: ${m[1]} differs from the tested file`);
    }
  }
  for (const id of await readdir(resources)) assert.ok(used.has(id), `no recipe shows ${id}`);
});

test("every cookbook resource is granted in cookbook/gameplay.toml", async () => {
  const grants = await read(join(cookbook, "gameplay.toml"));
  for (const id of await readdir(resources)) {
    const manifest = await read(join(resources, id, "resource.toml"));
    const perms = manifest.match(/^permissions = (\[.*\])$/m)[1];
    assert.ok(grants.includes(`"${id}" = ${perms}`), `${id}: grants match its permissions`);
  }
});

async function findSdk() {
  for (const dir of [process.env.SIXM_SDK, resolve(root, "../sdk"), resolve(root, ".sdk")].filter(Boolean)) {
    try { await access(join(dir, "lua", "sixm_test.lua")); return resolve(dir); } catch {}
  }
  return null;
}
const lua = process.env.SIXM_LUA || "lua5.4";
const haveLua = spawnSync(lua, ["-v"]).status === 0;

test("the cookbook resources pass their tests with the offline test kit", async t => {
  const sdk = await findSdk();
  if (!sdk || !haveLua) return t.skip(`needs ${lua} and an SDK checkout (SIXM_SDK)`);
  for (const id of await readdir(resources)) {
    const r = spawnSync(lua, [join(sdk, "lua", "sixm_test.lua"), join(resources, id)], {encoding: "utf8"});
    assert.equal(r.status, 0, `${id}:\n${r.stdout}${r.stderr}`);
    assert.match(r.stdout, /SUMMARY [1-9]\d* passed, 0 failed/, id);
  }
});
