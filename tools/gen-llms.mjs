// Generates llms.txt (an index of these docs, https://llmstxt.org) and llms-full.txt (the rules
// for coding agents, the scripting manual's core pages and the whole scripting reference in one
// file, for an agent to load at once).
//
//   node tools/gen-llms.mjs [--sdk ../sdk]           write llms.txt and llms-full.txt
//   node tools/gen-llms.mjs [--sdk ../sdk] --check   exit 1 when either is out of date
//
// The agent rules come from the SDK's template/AGENTS.md ("## Rules"). Regenerate after changing
// any page listed below, the reference or the SDK's rules.
import {readFile, writeFile} from "node:fs/promises";
import {fileURLToPath} from "node:url";
import {resolve, join} from "node:path";
import {findSdk} from "./gen-reference.mjs";

const root = fileURLToPath(new URL("../", import.meta.url));
const RAW = "https://raw.githubusercontent.com/PlaySixM/docs/main/";
const VERSION = "0.2.49";

// [section, [[path, summary]]]: the pages llms.txt lists, in order. llms-full.txt includes the
// pages marked full.
const SECTIONS = [
  ["Start", [
    ["developers/quickstart.md", "A local server with test logins and a resource running, Windows and Linux", true],
    ["developers/coding-agents.md", "Project files for coding agents, the rules, ready prompts", true],
    ["getting-started/script-developers.md", "What a resource is and the developer loop"],
    ["developers/first-resource.md", "Create, test, grant, run and hot reload a resource"],
  ]],
  ["Concepts", [
    ["developers/resources.md", "Resources, resource.toml, configuration, files and the sandbox", true],
    ["developers/commands-and-permissions.md", "Console and player commands, grants, player roles", true],
    ["developers/events.md", "msix.on, msix.emit and the server's events", true],
    ["developers/exports.md", "Exports and dependencies", true],
    ["developers/store.md", "The per-resource key-value store", true],
    ["developers/timers.md", "Timers instead of loops that wait", true],
    ["developers/ui-pages.md", "Pages that call Lua methods and receive events", true],
    ["developers/press-e.md", "Press-E prompts at people, players, places and objects (msix.interact, 0.2.46)", true],
    ["developers/reach-players.md", "Texts with replies, GPS routes, tasks, animations and opening a page for one player", true],
    ["developers/http.md", "Outbound HTTP to your own backend (msix.http), the owner's allow list", true],
    ["developers/sixm-online.md", "SixM Online: realms, msix.online, rewards through online.activities, apartments, races, PvP protection, robberies, player actions", true],
    ["developers/frameworks.md", "Frameworks: ESX and QBCore mapped to SixM, the built-in base, building your own framework", true],
    ["developers/property.md", "Homes for sale, garages, furniture and staff money in any mode (experimental)"],
    ["developers/menu-policy.md", "The F8 menu's policy: [menu], msix.menu, sixm.menu.blocked", true],
    ["developers/game-wallet.md", "The game's own wallet: read, mirror or sync it with SixM cash ([economy])", true],
    ["developers/shared-world.md", "Shared pedestrians, traffic, police, NPC sites (msix.npcs), weapons and paint (experimental)", true],
    ["developers/weapons-and-control.md", "A player's weapons, handcuffs, hands up, the engine, the account id (0.2.49)", true],
    ["developers/voice-channels.md", "Radio channels and calls (msix.voice, 0.2.49)", true],
    ["developers/npc-drivers.md", "Cars with a driver that follow a script's orders (0.2.49)", true],
    ["developers/server-modes.md", "Server modes: freeroam, online, roleplay, your own"],
    ["developers/roleplay.md", "The roleplay base"],
    ["developers/client-content.md", "Send a resource's pages to players: api.json and no inline scripts", true],
  ]],
  ["Workflow", [
    ["developers/testing.md", "test.lua, the fake server, CI and the server's resource tests", true],
    ["developers/hot-reload.md", "Save a file, the resource restarts"],
    ["developers/packaging.md", "Versions, dependencies and checks before you share"],
    ["developers/performance.md", "Every budget and limit a resource has", true],
    ["developers/from-fivem.md", "FiveM concepts mapped to SixM"],
    ["developers/upgrading.md", "What changed in 0.2.49 and the versions before it: updating, breaking changes, grants, player commands and settings", true],
    ["developers/lua-api-spec.md", "The resource contract and the compatibility policy"],
    ["developers/client-and-tools.md", "For tool authors: key binding files, client capabilities, log lines"],
    ["developers/examples.md", "Example resources with tests"],
    ["cookbook/README.md", "Short tested recipes"],
  ]],
  ["Reference", [
    ["developers/api-reference.md", "The whole Lua API on one page, the manifest and the test harness", true],
    ["reference/README.md", "One page per msix.* namespace (all included in llms-full.txt)"],
    ["reference/events.md", "Server events"],
    ["reference/permissions.md", "Every permission"],
    ["reference/ui-methods.md", "Methods and events for UI pages"],
  ]],
];

const strip = text => text.replace(/<!--[\s\S]*?-->\n?/g, "").replace(/\r\n/g, "\n").trim();

export async function render(sdk) {
  const ref = JSON.parse(await readFile(join(sdk, "api", "namespaces.json"), "utf8")).namespaces
    .map(n => `reference/${n.name}.md`);
  const agents = await readFile(join(sdk, "template", "AGENTS.md"), "utf8");
  const rules = strip(agents.slice(agents.indexOf("## Rules")));

  const index = [`# SixM scripting`, "",
    `> SixM is a multiplayer platform in public alpha. Servers run resources: Lua 5.4 scripts on the server (like FiveM resources, server side only) that call the msix.* API under permissions the server owner grants. These docs describe SixM ${VERSION}.`, "",
    "Use only functions, fields, events and permissions these pages list. The SDK (https://github.com/PlaySixM/sdk) has the same API as JSON (api/*.json) and as editor annotations (lua/sixm.lua).", ""];
  for (const [title, pages] of SECTIONS) {
    index.push(`## ${title}`, "");
    for (const [path, summary] of pages) {
      const h = (await readFile(join(root, path), "utf8")).match(/^# (.+)$/m)[1].trim();
      index.push(`- [${h}](${RAW}${path}): ${summary}`);
    }
    index.push("");
  }
  index.push("## Optional", "", `- [Everything above in one file](${RAW}llms-full.txt): the agent rules, the core pages and every reference page`,
    "- [SDK catalogue](https://github.com/PlaySixM/sdk/tree/main/api): api/*.json", "- [Example resources with tests](https://github.com/PlaySixM/resources)", "");

  const full = [`# SixM scripting: the whole API for coding agents (SixM ${VERSION})`, "",
    "SixM servers run resources: Lua 5.4 scripts on the server, like FiveM resources but server side only. This file holds the rules a resource must follow, the core guides and every msix.* function with its permission and errors. If something is not in this file, it does not exist: ask instead of inventing it.", "",
    `Source: ${RAW} (generated by tools/gen-llms.mjs). SDK: https://github.com/PlaySixM/sdk`, "",
    "# Rules for SixM resources", "", rules.replace(/^## Rules\n+/, ""), ""];
  const included = [...SECTIONS.flatMap(([, p]) => p.filter(x => x[2]).map(x => x[0])), ...ref,
    "reference/events.md", "reference/permissions.md", "reference/ui-methods.md"];
  for (const path of included) {
    full.push("---", "", `Page: ${path}`, "", strip(await readFile(join(root, path), "utf8")), "");
  }
  return new Map([["llms.txt", index.join("\n")], ["llms-full.txt", full.join("\n").replace(/\n+$/, "\n")]]);
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const sdk = await findSdk();
  if (!sdk) { console.error("SDK not found: pass --sdk <path to a PlaySixM/sdk checkout>"); process.exit(2); }
  const files = await render(sdk);
  if (process.argv.includes("--check")) {
    let stale = false;
    for (const [name, text] of files) {
      const current = await readFile(join(root, name), "utf8").catch(() => "");
      if (current.replace(/\r\n/g, "\n") !== text) { console.error(`${name} is out of date: node tools/gen-llms.mjs`); stale = true; }
    }
    process.exit(stale ? 1 : 0);
  }
  for (const [name, text] of files) await writeFile(join(root, name), text);
  console.log(`wrote llms.txt and llms-full.txt from ${sdk}`);
}
