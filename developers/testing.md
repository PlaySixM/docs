# Testing with --test-resource

A resource keeps its tests in `test.lua`, next to `resource.toml` and outside the `scripts` list,
so the server never runs it. The test runner loads the resource into a fake server that follows
the real server's rules, drives it, and checks what it did. No game, account or database is
needed. SixM 0.2.47.

```text
sixm-server --test-resource resources/acme.taxi
```

```text
PASS hello greets and counts visits
PASS without the store permission the command fails
SUMMARY 2 passed, 0 failed
```

The same runner works with a plain Lua 5.4 interpreter, for continuous integration:

```text
lua5.4 sdk/lua/sixm_test.lua resources/acme.taxi
```

`sixm_test.lua` is in the [SDK](https://github.com/PlaySixM/sdk). Both exit with code 1 when a
test fails.

## A test file

```lua
-- test.lua
local function server(s)
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:stub("session.character", function(q)
    if q.session == "s1" then return "c1" end
    error("no-character: still choosing", 0)
  end, "sessions.read")
end

test("a note is kept for the character", function(s)
  server(s)
  test.eq(s:command("note", {"s1", "Meet", "Bo"}), "Saved note 1.")
  test.eq(s:store_get("notes:c1")[1].text, "Meet Bo")
end)

test("a player without a character is told so", function(s)
  server(s)
  test.eq(s:command("note", {"s2", "hi"}), "Choose a character first.")
end)
```

Each `test(name, fn)` case gets a **fresh** fake server `s` and a fresh copy of the resource. The
resource's scripts run when the case first needs them: a command, an event, a page call, `s:start()`.

## The fake server

**Set up** (before the resource starts):

| Call | Does |
|---|---|
| `s:stub(name, fn [, permission])` | Stands in for a server function the fake does not have: `s:stub("economy.grant", fn, "economy.admin")` |
| `s:dependency(id, {exports = {name = fn}})` | Provides a declared dependency and its exports |
| `s:config{key = value}` | Overrides keys of `config.toml` |
| `s:deny(permission)` | A server that did not grant it |
| `s:menu{mode, roles, features}` **0.2.43** | The server's `[menu]` table for `msix.menu.*`; `s:player{roles = {...}}` gives a player roles, `s:menu_policy(session)` and `s:menu_set(session, t)` call `msix.menu.*` as the resource would. `s:player{game_wallet = {...}}` is what `msix.players.game_wallet` returns. Stub `msix.npcs.*`, `msix.powers.*`, `msix.hoverbike.*` and `msix.combat.raise_wanted` with `s:stub` |
| `s:player{session, name, character_id?, account_id?}` | A player who is online (any time) |

**Drive:**

| Call | Does |
|---|---|
| `s:command(name, args [, invoker])` | Runs a command and returns its reply; an error fails the test. For a player command, put the session first in `args` and pass `{name = "Ada", console = false}` |
| `s:try_command(name, args [, invoker])` | Returns `ok, reply_or_error` |
| `s:emit(event, payload [, source])` | A server event, `session.*` included. With `source` (**0.2.46**) it comes from that other resource, so you can test your `info.source` check |
| `s:cut(name [, nth])` **0.2.47** | Ends a call at its time limit at a place you choose: `s:cut("economy.grant")` lets the next payment go through and stops the script right after it. `pcall` does not help, as on a real server. Use it to test that nobody is paid twice or not at all |
| `s:advance(ms)` | Moves the clock; due timers fire in order |
| `s:ui(method, params, session)` | Calls a page method as that player: `{ok = true, result}` or `{ok = false, code, message}` |
| `s:export(name, ...)` | Calls one of the resource's exports |

**Look:**

| Call | Returns |
|---|---|
| `s:messages{name, to, kind}` | What was sent to players: `ui.emit`, `ui.send` and `notify` entries |
| `s:store_get(key)`, `s:store_set(key, value)` | The resource's store |
| `s.logs`, `s.errors`, `s.emitted` | Log lines, script errors, events the resource emitted |
| `test.config`, `test.manifest` | The resource's `config.toml` and `resource.toml` |

**Assert:** `test.eq(actual, expected [, message])` compares tables deeply; `test.ok(value [, message])`;
`test.fails(fn, text)` expects an error containing `text`.

A script error in an event handler, timer or page method fails the case, unless the case calls
`s:expect_errors()` first.

## What the fake checks for you

The fake server applies the server's rules, so a resource that passes behaves the same on a
server:

- permissions: a function without its grant raises the same error;
- event names, reserved prefixes and copied values;
- exports only between declared dependencies;
- page method and event names under your resource id, and `msix.ui.call()` only inside a page call;
- the store's keys, expiry and counters.

The gameplay services (characters, economy, inventory, shops, property, world positions) are not
simulated: stub the functions you call, and make the stub behave like the service, including its
errors (`error("insufficient-funds: ...", 0)`).

## Write good tests

- Test what players see: command replies, page results and refusal codes, messages sent.
- Test the refusals: no character, no permission, bad input, not enough money.
- Test time: shifts that end, cooldowns that expire, timers that stop.
- Test that money moves once: give each payment a `request_key` and assert the keys differ.

The [cookbook](../cookbook/README.md) resources each come with a `test.lua` to copy from.

## Continuous integration

```yaml
# .github/workflows/test.yml
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-24.04
    steps:
      - uses: actions/checkout@v4
      - uses: actions/checkout@v4
        with: {repository: PlaySixM/sdk, path: sdk}
      - run: sudo apt-get install -y lua5.4
      - run: |
          for r in resources/*/; do lua5.4 sdk/lua/sixm_test.lua "$r" || exit 1; done
```

Add `sixm-server --check-resources resources` when you have a server package in CI: it checks the
manifests, dependencies, the syntax of every Lua file and the grants.

## Run every test at once

Your resources, in a project made from the [SDK template](https://github.com/PlaySixM/sdk#start-a-project):

```sh
for r in resources/*/; do [ -f "$r/test.lua" ] && sixm-server --test-resource "${r%/}"; done
```

```powershell
Get-ChildItem resources -Directory | Where-Object { Test-Path "$($_.FullName)\test.lua" } |
  ForEach-Object { sixm-server --test-resource $_.FullName }
```

**The server's own resources** have tests too. Run them after you change one (in your data
folder) or to see how a larger resource is tested:

| Where | Resources with tests |
|---|---|
| Server package: `presets/freeroam/resources/` | `online.activities`, `online.races`, `online.homes`, `online.garage`, `online.creator`, `online.progression`, `online.sessions` |
| Launcher install folder: `examples\` | The same (`$kit\examples`, see the [quickstart](quickstart.md)) |
| [Resources repository](https://github.com/PlaySixM/resources) | The examples and the roleplay base: `lua5.4 tools/sixm_test.lua resources/<id>`; older plain scripts in `tests/` run with `lua5.4 tests/<id>.lua` |

```powershell
Get-ChildItem "$kit\examples" -Directory | Where-Object { Test-Path "$($_.FullName)\test.lua" } |
  ForEach-Object { "$($_.Name): " + (& "$kit\sixm-server.exe" --test-resource $_.FullName | Select-Object -Last 1) }
```

Then check the whole data folder the way the server will load it:

```sh
sixm-server --check-resources <data>/resources --config <data>/gameplay.toml
```

It exits with code 1 on errors: unknown or missing dependencies, a Lua syntax error (file and
line), or a manifest problem. Missing grants are warnings that print the `[grants]` line to add.

## Editor support

The SDK's `lua/sixm_test_meta.lua` describes `test`, `test.eq` and the fake server `s` for your
editor: completion inside `test.lua` works once the SDK's `lua` folder is your editor's library
([editor setup](https://github.com/PlaySixM/sdk#editor-setup-vs-code)).
