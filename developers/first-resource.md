# Create your first resource

This guide takes about ten minutes. You need a SixM server package (SixM 0.2.38 or later), set up
as in [Host your server](host-your-server.md). The commands use `sixm-server`; on Windows it is
`bin\sixm-server.exe` in the package, on Linux `bin/sixm-server`.

## 1. Create it

Run this in your server's data folder, the folder that holds `gameplay.toml` and `resources/`:

```text
sixm-server --new-resource acme.taxi --dir resources --ui
```

A resource id is 3 to 64 characters of lower-case letters, digits, `_` and `-`, in parts separated
by dots that each start with a letter. Start it with your own name (`acme.`), so it does not clash
with other people's resources. The folder name is always the id.

```text
resources/acme.taxi/
  resource.toml     the manifest: id, version, scripts, permissions, dependencies
  config.toml       settings, read as msix.config
  main.lua          the server script
  test.lua          offline tests
  README.md
  ui/taxi/          a page (only with --ui): manifest.json, api.json, index.html, app.js, style.css
```

With `--ui` (0.2.41), `resource.toml` also lists the page under `[client] ui`, so the server sends it
to every player who joins (F7 opens it), and `api.json` lists the method the page calls
(`acme.taxi.hello`): a page can call only the methods listed there. Without `--ui` you get the same
resource without the page.

## 2. Read the script

`main.lua` registers a command, listens to an event and defines an export:

```lua
local greeting = msix.config.greeting or "Hello"

msix.commands.register("acme-taxi-hello", "acme-taxi-hello <name>: greets and counts visits", function(args, invoker)
  local name = args[1]
  if name == nil or name == "" then return "Usage: acme-taxi-hello <name>" end
  local visits = msix.store.incr("visits:" .. name)       -- kept across restarts
  return string.format("%s, %s! (visit %d)", greeting, name, visits)
end)

msix.on("session.character_activated", function(e)
  msix.log.info("character " .. tostring(e.name) .. " is playing in session " .. tostring(e.session))
end)
```

Every function a resource calls is in the `msix` table. The [Lua API reference](api-reference.md)
lists them all.

## 3. Test it without a server

```text
sixm-server --test-resource resources/acme.taxi
```

```text
PASS hello greets and counts visits
PASS hello without a name shows the usage
PASS the greeting comes from the configuration
PASS other resources read the visits
PASS without the store permission the command fails
PASS the page method greets the caller and sends an event
SUMMARY 6 passed, 0 failed
```

Each test gets a fresh, fake server and a fresh copy of the resource:

```lua
test("hello greets and counts visits", function(s)
  test.eq(s:command("acme-taxi-hello", {"Ada"}), "Hello, Ada! (visit 1)")
  test.eq(s:store_get("visits:Ada"), 1)
end)
```

The fake server follows the real server's rules: event names, permissions, copied values and
dependencies. You move its clock with `s:advance(ms)`, add players with `s:player{...}`, stand in
for gameplay functions with `s:stub(...)` and read what was sent to players with `s:messages()`.
The full list is under [Testing](api-reference.md#testing).

A failure names the file and line:

```text
FAIL hello greets and counts visits: test.lua:5: expected "Hello, Ada! (visit 1)", got "Hi, Ada! (visit 1)"
```

The test runner uses the server's own Lua sandbox, so a resource that passes its tests loads the
same way on a server. It also runs with a plain Lua 5.4 interpreter, for continuous integration:
`lua5.4 sixm_test.lua resources/acme.taxi` (the file is `lua/sixm_test.lua` in the [SDK](https://github.com/PlaySixM/sdk)).

## 4. Grant its permissions

A resource lists the permissions it needs in `resource.toml`:

```toml
permissions = ["commands.register", "store", "ui.methods", "ui.events"]
```

Requesting a permission does not grant it. The server owner grants it in `gameplay.toml`:

```toml
[grants]
"acme.taxi" = ["commands.register", "store", "ui.methods", "ui.events"]
```

A resource gets only the permissions it requested **and** was granted. A call without the
permission fails with `<function> requires permission '<name>'`. When a resource requests
something that is not granted, the server says so at start, with the line to add:

```text
{"event":"resource_permissions_missing","resource":"acme.taxi","message":"acme.taxi requests 'store' but gameplay.toml [grants] does not grant it; ... To grant: [grants] \"acme.taxi\" = [...], then restart the server"}
```

Grants are read at start: restart the server after changing them.

## 5. Run it

In the server console:

```text
resource refresh            # finds the new folder
resource ensure acme.taxi   # starts it (or restarts it when it runs)
script acme-taxi-hello Ada  # runs its command as the console
```

Players run a command from the chat once it is listed in `gameplay.toml`:

```toml
[player_commands]
allowed = [..., "acme-taxi-hello"]
```

A player types `/acme-taxi-hello`. The server passes the player's own session as the first
argument, so the command knows who called it and a player can never act for someone else.

## 6. Edit with hot reload

```text
resource watch on
```

Now every saved file restarts its resource once the files stop changing. Resources that depend on
it restart too. When a script has an error, the console shows it with file and line, and the next
save tries again:

```text
{"event":"resource_reload","resource":"acme.taxi","ok":false,"message":"resource acme.taxi could not be restarted: start: acme.taxi/main.lua:12: '=' expected near 'greeting'"}
{"event":"resource_reload","resource":"acme.taxi","ok":true,"message":"reloaded acme.taxi after a file change"}
```

`resource info acme.taxi` shows its state, version, dependencies, granted and missing
permissions, counts of listeners, timers, commands and exports, and the last error. To have the
watcher on from the start of a development server, add this to `gameplay.toml`:

```toml
[development]
watch_resources = true
```

An official SixM Online server never reloads resources while it runs.

## 7. Before you share it

```text
sixm-server --check-resources resources
```

It checks every manifest, the dependencies (missing, versions, cycles), the Lua syntax of every
`.lua` file with file and line, and the permissions each resource requests against `[grants]`. It
exits with code 1 on errors, so it fits a CI job. [Package and share a resource](packaging.md)
covers versions and dependencies.

## Find the active settings

Use the world folder that contains both TOML files. A dedicated host usually keeps them in
`sixm-data/`. Put F8 access in `gameplay.toml` under `[menu]` and HUD settings under `[ui]`.
Define custom roles in `server.toml` under `[[roles]]`. Edit an existing table in place.
Repeating its header is a TOML error.

For a quick check, open the server console and run `resource info online.homes`.
A missing resource needs installation. An installed resource can still be stopped.
The built-in `online` mode starts homes. The `freeroam` mode omits them, and `roleplay`
uses apartments. The mode selector goes before the first table in `gameplay.toml`.
A label under `[listing]` only describes the server. Check startup arguments and
`SIXM_MODE` before editing the file because both can override the mode.

On SixM server 0.2.43.1 or later, run these commands
from your world folder, with the server binary on your path.

```text
sixm-server --print-config --data .
sixm-server --check-resources resources --config gameplay.toml
```

The summary shows the selected mode, startup list, menu policy, HUD, access settings and
script limits. It omits private settings and reflects the files before transport overrides.
Use `--mode online` on either command to preview a different mode without changing the world.
If `acme.taxi` is inactive, review its grants and extend the mode in `gameplay.toml`.

```toml
[resources]
"start+" = ["acme.taxi"]
```

Without a mode, add the id to an existing `start` list. If there is no list, installed
resources start automatically when `server.toml` enables resource autostart. Restart the server
after changing grants or mode. For subsequent Lua edits, use `resource ensure acme.taxi`. To reload on save in a community development world, use `resource watch on`. Run `resource watch off` when finished.

If the page is missing, check that `resource.toml` lists `ui/taxi` in `[client] ui`.
If the page opens but the button does nothing, look for `content_warning` in the server
log. Move inline JavaScript to `app.js`. Give `acme.taxi.hello` the exact permission
`app.call:acme.taxi.hello` in `ui/taxi/api.json` and grant it in `ui/taxi/manifest.json`.
The page must also have a matching method registered by the server resource.

For a separate empty development folder, `sixm-server --init-config --data scratch` creates
both commented files and an empty resources directory without starting a server. It refuses
nonempty folders. Use the packaged setup for a world with game resources and catalogues.

## Next

- Add a page: [UI pages that talk to your resource](ui-pages.md).
- Read real resources: [Example resources](examples.md).
