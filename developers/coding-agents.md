# Using a coding agent with SixM

Claude Code, Cursor, GitHub Copilot and Codex write good SixM resources when they work from the
real API and know the rules a SixM server enforces. This page sets that up and gives prompts that
work. SixM 0.2.39.

## Set up a project

```sh
git clone https://github.com/PlaySixM/sdk
sdk/tools/new-project.sh my-resources acme.taxi       # Windows: .\sdk\tools\new-project.ps1 -Path my-resources -Id acme.taxi
cd my-resources
```

The project has everything an agent needs:

| File | Read by | Holds |
|---|---|---|
| `AGENTS.md` | Codex, Cursor, Copilot, most agents | The rules below, the layout and the test commands |
| `CLAUDE.md` | Claude Code | Imports `AGENTS.md` |
| `.github/copilot-instructions.md` | GitHub Copilot | A short version, pointing to `AGENTS.md` |
| `.cursor/rules/sixm.mdc` | Cursor | The same short version, applied to `.lua` and `.toml` files |
| `.luarc.json` | VS Code Lua extension | Completion and type checks for every `msix.*` function, from `../sdk/lua` |
| `resources/acme.taxi/test.lua` | You and the agent | Tests to copy from |

For an existing project, copy those files from the SDK's [`template/`](https://github.com/PlaySixM/sdk/tree/main/template).

## Give the agent the API

The agent should never guess a function. Two ways to give it the whole API:

- **In the project:** the SDK next to it (`../sdk/lua/sixm.lua`, `../sdk/api/*.json`). Agents
  that read files find it through `AGENTS.md`.
- **One file:** [llms-full.txt](https://raw.githubusercontent.com/PlaySixM/docs/main/llms-full.txt)
  holds the rules, the manifest, the test kit and every `msix.*` function with its permission and
  errors. Paste its URL or attach the file in a chat agent. [llms.txt](https://raw.githubusercontent.com/PlaySixM/docs/main/llms.txt)
  is the index of these docs.

## The rules it must follow

`AGENTS.md` has the full list. The ones agents get wrong most:

1. **Identity comes from the connection.** A player command's `args[1]` is the caller's own
   session; a page method reads `msix.ui.call()`. Never act on an id or name the player sent.
2. **Do not trust client values.** Check type, length and range; positions come from
   `msix.world.player_pose`; prices and rewards come from config.
3. **Fewest permissions,** listed in `resource.toml` and granted in `gameplay.toml [grants]`.
4. **Money in cents, only through the services, with a unique `request_key`.** On SixM Online
   servers, only `online.activities` pays, from its reward ledger
   ([SixM Online](sixm-online.md)).
5. **Headings are degrees** (clockwise from +Y) in Lua. The game's natives take radians, and SixM
   converts. An agent that "fixes" this in Lua breaks spawns and cameras.
6. **No loops that wait:** `msix.timer.every`.
7. **Tests for every change,** run with `sixm-server --test-resource` or `lua5.4 sixm_test.lua`.

## Prompts that work

Start each task by pointing at the rules and asking for tests. Replace `acme` with your name.

**A new resource**

```text
Read AGENTS.md. Create a SixM resource acme.fuel in resources/acme.fuel: players at a fuel
station (positions in config.toml) type /acme-fuel to refuel their own car for a price from
config.toml, paid with msix.economy.transfer from their cash to the station owner (to_owner from
config.toml). Use only
functions in ../sdk/lua/sixm.lua. Request the fewest permissions. Write test.lua with the normal
case, no character, not at a station, not enough money and a retry that must not pay twice. Run
lua5.4 ../sdk/lua/sixm_test.lua resources/acme.fuel and fix until it passes. List the grant and
player command lines for gameplay.toml at the end.
```

**A change to an existing resource**

```text
Read AGENTS.md and resources/acme.taxi. Add a 30 second cooldown per character to /acme-taxi-call,
kept in memory (msix.time.now_ms), refused with error("too-fast: ...", 0). Add tests for the
refusal and for a call after 30 s (s:advance). Run the tests. Do not change anything else.
```

**A review**

```text
Read AGENTS.md. Review resources/acme.bank against it: every place a player value is trusted,
an id from input is used as the actor, money moves without a request_key or twice, a permission
is requested but not used, or a function is called that is not in ../sdk/lua/sixm.lua. List
each finding with file and line. Do not edit.
```

**An activity on SixM Online**

```text
Read AGENTS.md and https://github.com/PlaySixM/docs/blob/main/developers/sixm-online.md.
Create acme.darts as an activity type of online.activities: register the type (ignore "conflict"
after a reload), create an instance per board from config.toml with cash and RP rewards by
position, and report finishes with finish(). The resource never calls msix.economy itself.
Stub msix.resources.call in test.lua and test that a finish is reported once per player.
```

**A page**

```text
Read AGENTS.md and https://github.com/PlaySixM/docs/blob/main/developers/ui-pages.md. Add a
page ui/fuel to acme.fuel with a method acme.fuel.prices served by the resource. The caller comes
from msix.ui.call(). Refusals return msix.ui.error(code, message). Test the method with s:ui().
```

## Check the agent's work

- `sixm-server --test-resource resources/<id>` passes, and the tests cover the refusals.
- `sixm-server --check-resources resources` reports 0 errors.
- Every `msix.*` call appears in [the reference](../reference/README.md). Hover it in VS Code: an
  unknown function shows as an undefined field.
- `permissions` in `resource.toml` lists only what the code calls.
- Run it on a [local server with test logins](quickstart.md) and read the console for
  `resource_permissions_missing` and script errors.
