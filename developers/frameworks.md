# Frameworks: ESX, QBCore and SixM

Coming from FiveM, the first question is usually: **is there an ESX or QBCore for SixM, a roleplay
framework, core resources?** The short answer:

- **SixM has a built-in roleplay base.** The server itself provides what ESX and QBCore spend most
  of their code on: characters, money accounts with a ledger, items, shops, properties, vehicles,
  jobs, permissions and pages. `mode = "roleplay"` turns it into a working roleplay server with three
  small resources you can read and replace ([Roleplay](roleplay.md)).
- **There is no ESX or QBCore port, and FiveM scripts do not run as they are.** SixM resources run on
  the server only (no client scripts yet), call the `msix.*` API instead of game natives, and keep
  data in the server's services and store instead of MySQL ([Coming from FiveM](from-fivem.md)).
- **Your own framework is a thin resource.** Because the hard parts are services, a framework on
  SixM is a few hundred lines that shape them into the API your other resources call. The
  [resource template](https://github.com/PlaySixM/resource-template) has a tested skeleton,
  `acme.core`, and a resource built on it. This page shows how it works and maps every ESX and
  QBCore concept to SixM.

This page describes SixM 0.2.43. Labels: **Implemented** (tested, on every server),
**Experimental** (works in tests, not yet played in game), **Planned** (designed, not built).

## What SixM gives you today

| Layer | What | Status |
|---|---|---|
| **Server services** (always on, transactional, with request keys) | Characters and their data (`msix.characters`, `msix.session`), money accounts per character and per owner (`msix.economy`: cash and bank, currencies, ledger), items (`msix.inventory`: containers, stacks, equip), shops (`msix.shops`), properties (`msix.property`: buy, rent, access, storage), vehicles (`msix.vehicles`: owned records, keys, seats), instances (`msix.instances`: FiveM's routing buckets), vitals, world, a key-value store per resource (`msix.store`) | Implemented |
| **Character selection** | `gameplay.characters`, in every server package: new accounts get a character, others choose one (up to 3) | Implemented |
| **Roleplay resources** (`mode = "roleplay"`) | `roleplay.core`: starting money, `/money`, `/pay`, `/deposit`, `/withdraw`, `/id`, `/use` and its item hook; `roleplay.jobs`: jobs with grades, duty and salaries, `/hire`, `/promote`, `/fire`; `roleplay.chat`: `/me`, `/do`, `/ooc`, ranges | Implemented |
| **SixM Online resources** you can start in any mode | `online.bank` (staff money), `online.homes`, `online.property`, `online.garage`, `online.furniture` ([Homes, garages and money](property.md)); `online.activities` (rewards paid once, escrow for bets); `online.creator` (character looks) | Implemented; homes, garages and furniture Experimental (0.2.43) |
| **Platform** | Permissions per resource, operators and server roles (`msix.players.allowed`), exports and events with dependencies, player commands, pages sent to players (`[client] ui`), the F8 menu's policy (`msix.menu`), outbound HTTP, hot reload, offline tests | Implemented |
| **Shared world** | Pedestrians, traffic, police and NPC sites the same for everyone (`[population]`, `msix.npcs`), weapon and paint sync | Experimental ([Shared world](shared-world.md)) |
| **Inventory v2** | Slots, weight, metadata, hotbar, trunks, stashes, drops, hooks, a drag-and-drop page | Planned ([below](#planned-inventory-v2)) |
| **Client-side scripts** | Lua on the player's game | Not yet |

## ESX and QBCore, mapped to SixM

| ESX / QBCore | SixM | Notes |
|---|---|---|
| `ESX.GetPlayerFromId(src)`, `QBCore.Functions.GetPlayer(src)` | `msix.session.character{session}`, then your framework's `get_player` export | The session comes from the connection: `args[1]` of a player command, `msix.ui.call().session` in a page method |
| `exports['qb-core']:GetCoreObject()`, `ESX = exports['es_extended']:getSharedObject()` | `msix.resources.call("acme.core", "get_player", session)` | List `"acme.core" = "^0.1"` under `[dependencies]` ([Exports](exports.md)) |
| `esx:playerLoaded`, `QBCore:Server:PlayerLoaded` | `session.character_activated {session, character_id, name, resumed}` | Your framework loads its player and emits its own event |
| `playerDropped`, `QBCore:Server:OnPlayerUnload` | `session.character_deactivated`, `session.closed` | A short disconnection is `session.suspended`, then `resumed = true` |
| Multicharacter (`esx_multicharacter`, `qb-multicharacter`) | `gameplay.characters`, or your own with `msix.session.create_character` / `select_character` | |
| `xPlayer.getMoney()`, `Player.Functions.GetMoney('cash')` | `msix.economy.balance{character_id, currency, kind = "cash"}` | Amounts are whole cents |
| `xPlayer.addMoney`, `Player.Functions.AddMoney('bank', n)` | `msix.economy.grant{..., kind = "bank", amount, request_key}` | Creates money; `economy.admin`. A retry with the same key applies once |
| `xPlayer.removeMoney`, `RemoveMoney` | `msix.economy.take{...}` | Raises `insufficient-funds:` |
| Paying another player | `msix.economy.transfer{from_character, to_character, ...}` | One transaction, `economy.transfer` |
| Accounts (`money`, `bank`, `black_money`) | Account kinds `cash` and `bank`, and other currencies (`msix.economy.currencies`) | |
| `esx_society`, job and gang accounts | Owner accounts: `owner = {kind = "job", id = "police"}` in the economy calls | |
| `xPlayer.getInventory`, `Player.Functions.AddItem` | `msix.inventory.items`, `add`, `remove`, `move`, `equip` | Item definitions with `msix.inventory.define_item` |
| `ESX.RegisterUsableItem`, `QBCore.Functions.CreateUseableItem` | `roleplay.item.use` event from `/use`, then `roleplay.core`'s `consume` export | Or your own command or page method |
| `xPlayer.setJob`, `PlayerData.job` (grades, `onduty`) | `roleplay.jobs` (`job_of`, `on_duty`, events `roleplay.jobs.changed`, `roleplay.jobs.duty`), or your own jobs kept with `msix.characters.data` | |
| QBCore gangs | Your own groups in `msix.characters.data`, or server roles | |
| `PlayerData.metadata` (hunger, thirst, stress) | `msix.characters.data.*` (any table, 64 KiB) or `msix.characters.set_attribute` / `add_attribute` (numbers) | |
| Admin groups, `IsPlayerAceAllowed`, `QBCore.Functions.HasPermission` | Operators (`owner`, `admin`, ...), `server.toml [[roles]]`, `msix.players.allowed{session, permission}` | [Commands and permissions](commands-and-permissions.md) |
| `ESX.RegisterServerCallback`, `QBCore.Functions.CreateCallback` | A page method (`msix.ui.register_method`): the page calls it and gets the answer | [UI pages](ui-pages.md) |
| `TriggerClientEvent('esx:showNotification')`, `QBCore:Notify` | `msix.players.notify{session, text}`, or `msix.ui.emit` to your own page | |
| Server to NUI (`SendNUIMessage`), menus (`esx_menu_default`, `qb-menu`, `ox_lib`) | Pages under `[client] ui`, events with `msix.ui.emit` | [Send your pages to players](client-content.md) |
| `oxmysql`, `MySQL.Async` | `msix.store.*` (per resource, TTL, atomic counters), `msix.characters.data.*` (per character) | No SQL: money and items are already in the services |
| `esx_skin`, `qb-clothing`, appearance resources | `online.creator`, `msix.looks`, `msix.characters.outfits.*` | |
| `esx_vehicleshop`, `qb-garages` | `msix.vehicles` (owned records, keys, seats, spawn), `online.garage` | |
| `qb-houses`, `esx_property` | `msix.property`, or `online.homes` + `online.property` | |
| Routing buckets | `msix.instances` | |
| Police and wanted level | The server's shared wanted level (`[combat]`, `sixm.wanted.changed`), `msix.combat.raise_wanted` | Shared police: Experimental |
| Admin menu (noclip, god mode) | The F8 menu, limited per role with `[menu]` and `msix.menu.set_policy` | [Menu policy](menu-policy.md) |

## Build your own framework

Start from the [resource template](https://github.com/PlaySixM/resource-template)
(`resources/acme.core` and `resources/acme.paycheck`), or from the SDK's `tools/new-project`.

### Structure

```text
resources/
  acme.core/              the framework: the player object, money, jobs, groups, the API
    resource.toml         permissions it needs; version 0.1.0 (semver: dependents ask for "^0.1")
    config.toml           jobs, grades, starting money, the resources allowed to move money
    main.lua              events in, exports and events out
    test.lua              offline tests
    ui/hud/               optional: a page every player gets ([client] ui), fed with msix.ui.emit
  acme.paycheck/          resources built on it: [dependencies] "acme.core" = "^0.1"
  acme.police/
gameplay.toml             the grants and player commands a server needs
```

One framework resource holds the money and character permissions; everything else asks it through
exports. That keeps the dangerous permissions (`economy.admin`) in one place the server owner can
review.

### The player object

Load it when a character starts playing and drop it when it stops. Keep what the framework adds
(job, grade, metadata) with the character; never keep money in it.

```lua
local players = {}   -- session -> player

msix.on("session.character_activated", function(e)
  local data = msix.characters.data.get({character_id = e.character_id, key = "player"}) or {}
  players[e.session] = {session = e.session, character_id = e.character_id, name = e.name,
                        job = data.job or "unemployed", grade = data.grade or 0, metadata = data.metadata or {}}
  msix.emit("acme.core.player_loaded", players[e.session])     -- other resources get a copy
end)

msix.on("session.character_deactivated", function(e) players[e.session] = nil end)
```

`msix.characters.data` is per character and per resource (another resource cannot read your keys),
at most 64 KiB a value. For data that is not per character (a leaderboard, a job's stash code) use
`msix.store`. Write when something changes, not on a timer.

### Money

Never store a balance in Lua or in the store. Wrap the economy so other resources get a simple
call, and keep the request keys:

```lua
msix.exports.define("add_money", function(r)
  msix.economy.grant({character_id = r.character_id, currency = "USD", kind = r.kind, amount = r.amount,
                      reason = r.reason, request_key = "acme.core:" .. r.request_key})
  return true
end, {allow = msix.config.money_resources})   -- only these resources may pay anyone
```

- Amounts are whole cents (`math.tointeger`); check them in the export, not only in the caller.
- Every money call carries a `request_key` that names the operation and the character
  (`"paycheck:" .. character_id .. ":" .. period`). A retry, a crash or a restart applies it once.
- On a SixM Online server, pay rewards through `online.activities` instead
  ([SixM Online](sixm-online.md#rewards-go-through-onlineactivities)).

### Exports and events

- **Exports** are your framework's API: `get_player`, `get_players`, `set_job`, `has_permission`.
  They return copies (Lua tables are copied between resources). Restrict the ones that move value
  with `{allow = {...}}`.
- **Events** you emit start with your resource id (`acme.core.player_loaded`,
  `acme.core.job_changed`). A listener checks `info.source` so another resource cannot fake them:

  ```lua
  msix.on("acme.core.job_changed", function(p, info)
    if info.source ~= "acme.core" then return end
    -- ...
  end)
  ```

- **Versions:** bump `version` in `resource.toml` with semver; dependents ask for a range (`"^0.1"`)
  and `--check-resources` refuses a missing or wrong one.

### Pages: HUD, menus, phone

A page is HTML, CSS and a `.js` file in your resource (`[client] ui = ["ui/hud"]`). The server sends
it to every player and checks it by SHA-256. The page calls your methods (`msix.ui.register_method`,
listed in its `api.json`) and listens to your events (`msix.ui.emit`). See
[UI pages](ui-pages.md) and [Send your pages to players](client-content.md).

### Permissions, groups and the F8 menu

- **Your resource's permissions:** list exactly what you call in `resource.toml`; the owner grants
  them in `gameplay.toml [grants]`.
- **Players' groups:** use server roles. `server.toml [[roles]] name = "police", permissions =
  ["acme.police.armory"]`, then `msix.players.allowed{session, permission = "acme.police.armory"}`.
  Operators (`owner`, `admin`, ...) hold every permission.
- **The F8 menu:** a framework decides who gets noclip, god mode or teleports. Put the server's
  rules in `[menu]` and give a player roles for them from Lua:
  `msix.menu.set_policy(session, {roles = {"police"}})` ([Menu policy](menu-policy.md)).

### Test it

Every resource has a `test.lua` that runs offline against a fake server:
`sixm-server --test-resource resources/acme.core`, or `lua5.4 sdk/lua/sixm_test.lua resources/acme.core`
in CI. Stub the services your framework calls (`s:stub("economy.grant", fn, "economy.admin")`),
and test the resources built on it with a fake framework (`s:dependency("acme.core", {exports = {...}})`).
Test the normal case, each refusal, time (`s:advance(ms)`) and that money moves once.
[Testing](testing.md) has the whole kit.

## Or start from the built-in base

`mode = "roleplay"` is a framework already: `roleplay.core`, `roleplay.jobs` and `roleplay.chat` on
top of the services. Change it from `gameplay.toml`, swap one part for yours
(`"start-" = ["roleplay.jobs"]`, `"start+" = ["acme.jobs"]`), or build on its exports
(`roleplay.core.money`, `roleplay.jobs.job_of`, `roleplay.core.consume`). Add the property system
from SixM Online with one block ([Homes, garages and money](property.md)).

## Planned: inventory v2

> **Planned, not built.** The design is done; nothing here is in a release yet, and names may change.

SixM keeps its own inventory service (every change one database transaction, request keys for
retries) and grows it into a full roleplay inventory with the shape FiveM players know from
ox_inventory:

- numbered slots, weight, metadata per item (durability, serial numbers, ammo), stacking by item and
  metadata; the first slots as a hotbar;
- containers for everything: the player, backpacks, trunks, gloveboxes, stashes, drops on the
  ground, evidence, shops and crafting benches, with access checked on every action (distance,
  vehicle lock, instance, job);
- atomic moves, splits, swaps and gives between containers in one transaction, so no duplication
  from retries or two players at once;
- hooks a resource can use to refuse an action, events after it, and an item catalogue in config;
- a drag-and-drop page with a hotbar, then weapons and money as items, ground drops and crafting.

Until then, use `msix.inventory.*` (v1) and the `/use` hook, or keep items of your own in
`msix.characters.data`.

## See also

- [Coming from FiveM](from-fivem.md): every FiveM concept and porting tips
- [Roleplay](roleplay.md): the built-in base and its commands
- [Scripting reference](../reference/README.md): every `msix.*` function
- [Example resources](examples.md) and the [cookbook](../cookbook/README.md)
