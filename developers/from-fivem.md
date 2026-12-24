# Coming from FiveM

If you have written FiveM resources, most of SixM will feel familiar: resources, a manifest, events,
exports, commands, Lua 5.4. The big differences are that SixM resources run **on the server only**
for now, that **everything is default-deny** (the owner grants each resource its permissions), and
that **money and items go through server services** instead of your own SQL tables. SixM 0.2.46. Looking for ESX or QBCore? See [Frameworks](frameworks.md).

## Concepts

| FiveM | SixM | Notes |
|---|---|---|
| `fxmanifest.lua` | `resource.toml` | TOML, not Lua: [Resources and resource.toml](resources.md) |
| `fx_version`, `game`, `lua54` | Not needed | Always Lua 5.4 |
| `server_script(s)` | `scripts = [...]` | Run in order |
| `client_script(s)`, `shared_script(s)` | Not yet | Resources run on the server |
| `dependency` / `dependencies` | `[dependencies]` with version ranges | Also controls who may call your exports: [Exports](exports.md#dependencies) |
| `provide` | None | |
| `ui_page`, `files` | `[client] ui = ["ui/page"]` | Pages are sent and checked by SHA-256; shown in game by a later client: [Send your pages to players](client-content.md) |
| `server.cfg` | `server.toml` (identity, network, roles) and `gameplay.toml` (resources, grants, commands, world) | [Configuration reference](../hosting/configuration.md) |
| `ensure`, `start`, `stop`, `restart`, `refresh` | `resource ensure`, `start`, `stop`, `restart`, `refresh` | Plus `resource watch on` and `resource info` |
| `sv_gametype`, a framework's resource list | `mode = "roleplay"` | [Server modes](server-modes.md) |
| Convars (`GetConvar`) | `config.toml` and `[resource_config."<id>"]` | Read as `msix.config` |

## Scripting

| FiveM | SixM | Notes |
|---|---|---|
| `AddEventHandler`, `TriggerEvent` | `msix.on`, `msix.emit` | Queued, delivered after the call returns: [Events](events.md) |
| `RegisterNetEvent` + `TriggerServerEvent` (client to server) | A player command, or a page method | There are no client scripts to send net events. Players act through `/commands` and pages |
| `TriggerClientEvent` (server to client) | `msix.ui.emit` (to pages), `msix.players.notify` (a line of text) | |
| `source` | The session: `args[1]` of a player command, `msix.ui.call().session` in a page method | Taken from the connection, so it cannot be faked |
| `exports.res:fn()` | `msix.resources.call("res", "fn", ...)` | Only declared dependencies: [Exports](exports.md) |
| `exports("fn", f)` | `msix.exports.define("fn", f)` | `{allow = {...}}` restricts callers |
| `RegisterCommand(name, fn, restricted)` | `msix.commands.register(name, help, fn)` + `[player_commands] allowed` | Check player permissions with `msix.players.allowed`: [Commands and permissions](commands-and-permissions.md) |
| `CreateThread` + `Wait` loop | `msix.timer.every` | No `Wait`: [Timers](timers.md) |
| `SetTimeout` | `msix.timer.after` | |
| `GetGameTimer` | `msix.time.now_ms` | |
| `GetPlayers`, `GetPlayerName` | `msix.session.list()`, `msix.session.get{session}` | |
| `GetPlayerIdentifiers` (license, discord) | `account_id`, `character_id` | One SixM account per player; characters belong to the server |
| `GetEntityCoords(GetPlayerPed(src))` | `msix.world.player_pose{session}` | The server's authoritative position |
| Natives (`SetEntityCoords`, `CreateVehicle` ...) | The server's API only | Vehicles: `msix.vehicles.*`; time, weather and density: `msix.world.*`; health: `msix.players.*` |
| Routing buckets | Instances: `msix.instances.*` | |
| State bags | Not yet | Keep state in your resource; send it to pages with `msix.ui.emit` |
| `print` | `print`, `msix.log.*` | Tagged with the resource id |
| `json.encode`, `json.decode` | Rarely needed | Events, exports, the store and pages all take Lua tables |

## Permissions

| FiveM | SixM |
|---|---|
| `add_ace resource.x command allow` | `[grants] "x" = ["commands.register"]` in `gameplay.toml`: what a resource may do |
| `add_principal identifier.license:... group.admin` | `operator set <name> admin`, or `[access.assignments]` in `server.toml`: what a player may do |
| `add_ace group.police police.armory allow` | `[[roles]] name = "police"`, `permissions = ["acme.police.armory"]` in `server.toml` |
| `IsPlayerAceAllowed(src, "x")` | `msix.players.allowed{session, permission = "x"}` |
| txAdmin admins | Operators: owner, admin, developer, moderator, viewer ([Operators](../hosting/operators.md)) |

## Data

| FiveM | SixM |
|---|---|
| KVP (`SetResourceKvp`) | `msix.store.*`: tables as values, expiry, atomic counters ([The store](store.md)) |
| oxmysql tables you design | The store with keys you design, plus the gameplay services for characters, money, items and property. No SQL |
| ESX / QBCore `xPlayer.addMoney` | `msix.economy.grant` (creates money) or `msix.economy.transfer` (moves it), with a `request_key` |
| `xPlayer.removeMoney` | `msix.economy.take`, or a `transfer` to the shop or the state |
| Items (`ox_inventory`, `qb-inventory`) | `msix.inventory.*`, `msix.shops.purchase` (pay, stock and items in one transaction) |
| Jobs and grades | The `roleplay.jobs` resource ([Roleplay](roleplay.md)) |
| `citizenid`, characters | `character_id`; the server keeps characters (`msix.characters.*`) |
| `PerformHttpRequest` | `msix.http.request`, to the URLs the server owner allows in `gameplay.toml [http]` (0.2.40, [Outbound HTTP](http.md)) |

## UI (NUI)

| FiveM | SixM |
|---|---|
| `SendNUIMessage` | `msix.ui.emit{to = session, name, data}` |
| `RegisterNUICallback` + `fetch('https://res/cb')` | `msix.ui.register_method` + `msix.request('res.method', params)` in the page |
| `SetNuiFocus` | The page's `manifest.json`: `"kind": "panel"` and the `ui.focus` permission |
| A keybind that opens the page | `"hotkey": "F3"` in the page's `manifest.json` (F3 or F4) |
| `IsControlJustPressed(0, 38)` near a place, `ox_target` | [`msix.interact.show`](press-e.md) (0.2.46) |
| `lb-phone` messages, a notification with buttons | [`online.messages.send`](reach-players.md#a-text-with-replies) (0.2.46) |
| `TaskPlayAnim` | [`online.social.play`](reach-players.md#an-animation) (0.2.46) |
| `ui_page` and `files` in `fxmanifest.lua` (streamed NUI) | `[client] ui = ["ui/shop"]` in `resource.toml`: the server sends the page to every player ([Send your pages to players](client-content.md)) |
| `RegisterNUICallback` names | `api.json` in the page folder lists every method the page calls (`app.call:<method>`) |

The page talks to the server resource directly: there is no client script in between, and the
server knows who is calling. [UI pages that talk to your resource](ui-pages.md) has the details.

## Porting a resource

1. **Keep the server side.** Copy the server logic; leave the client scripts out. Whatever the
   client did to decide things (prices, rewards, who may do what) moves to the server.
2. **Replace net events.** Each `RegisterNetEvent` handler a player triggers becomes a player
   command or a page method. Take the player from the session, never from an argument.
3. **Replace loops.** Every `while true do Wait(n)` becomes `msix.timer.every(n, fn)`, ideally one
   timer for all players.
4. **Move money and items to the services.** Replace `addMoney`/`removeMoney` and item code with
   `msix.economy.*`, `msix.inventory.*` and `msix.shops.purchase`. Give every payment a
   `request_key` with the character id in it: a retry never pays twice.
5. **Move tables to the store.** Design keys per character (`"garage:" .. character_id`) and keep
   values small. Write when something changes, not every tick.
6. **List your permissions.** Put exactly what you call in `permissions`, and the `[grants]` line in
   your README.
7. **Write tests.** `test.lua` with the offline kit catches most porting mistakes before you start a
   server: [Testing](testing.md).

## Not in SixM yet

- Client-side scripts, and so net events, client natives, markers and keybinds from scripts.
- State bags.
- A resource monitor like `resmon` or a profiler. `resource info` shows errors and counts.
- SQL. The store and the gameplay services cover what resources need.

Some things are deliberately different: there is no escrow (resources are readable), and a
resource cannot reach another's data or the file system.

## What SixM does for you

- Per-resource budgets for time, instructions and memory: a runaway loop is cut off with an error
  and the server keeps running ([Performance and limits](performance.md)).
- Default-deny permissions and identity from the connection: no event a cheat menu can fire.
- Transactional money and items with request keys: no duplication from retries.
- Offline tests, hot reload and `--check-resources` in every server package.
