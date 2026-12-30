# Lua API reference

Server resources are Lua 5.4. Each resource runs in its own sandboxed Lua instance; everything it
can reach is in the `msix` table. This page lists all of it for SixM 0.2.48. Functions marked
**0.2.38**, **0.2.40**, **0.2.41** or **0.2.43** are new in that release. The [scripting reference](../reference/README.md) has a page per
namespace with every function's signature, permission and errors.

- [Values](#values) · [The resource](#the-resource) · [Logging](#logging) · [Events](#events) ·
  [Timers](#timers) · [Commands](#commands) · [Exports](#exports) · [Files and modules](#files-and-modules)
- [Permissions](#permissions) · [Players and sessions](#players-and-sessions) · [Storage](#storage) ·
  [UI pages](#ui-pages) · [Outbound HTTP](#outbound-http) · [Time](#time) · [Gameplay services](#gameplay-services)
- [Errors and limits](#errors-and-limits) · [The manifest](#the-manifest-resourcetoml) · [Testing](#testing)

## Values

Only plain data crosses between a resource and the server or another resource: `nil`, booleans,
numbers, strings, and tables of these. A table is a list (`{1, 2, 3}`) or a record with string keys
(`{name = "x"}`); a mixed table is refused. Values are always copied. Functions, cycles, more than
32 levels of nesting and values over 1 MiB are refused.

An empty table travels as an empty record (`{}` in JSON). Pages that expect a list should accept
both `[]` and `{}` for an empty one.

## The resource

| Field | |
|---|---|
| `msix.resource.id` | The id from the manifest, `"acme.taxi"` |
| `msix.resource.name`, `version`, `folder` | Display name, version (`"1.2.0"`), folder name |
| `msix.config` | The resource's `config.toml` as a table, with the server owner's `[resource_config."<id>"]` overrides applied. `{}` without a config file |

## Logging

```lua
msix.log.debug(...)  msix.log.info(...)  msix.log.warn(...)  msix.log.error(...)
print(...)           -- msix.log.info
```

Lines are tagged with the resource id and limited to 100 per second (bursts of 200).

## Events

```lua
local id = msix.on("session.character_activated", function(payload, info)
  -- info = {event = "session.character_activated", source = "host" or a resource id}
end)
msix.off(id)
msix.emit("acme.taxi.ride_started", {ride = 12})   -- to every resource listening, this one included
```

- Names: 1-64 of lower-case letters, digits, `_`, `-`, `.` and `:`, starting with a letter. Start
  yours with your resource id.
- Events are queued and delivered after the current call returns, in order. They cannot recurse.
- Names starting with `resource.`, `player.`, `server.`, `session.`, `host.` or `gameplay.` come
  only from the server; `msix.emit` refuses them, so they cannot be faked.

**Server events:**

| Event | Payload | When |
|---|---|---|
| `session.authenticated` | `session`, `account_id`, `display_name`, `characters` | A player connected (or resumed without a character) |
| `session.character_activated` | `session`, `account_id`, `character_id`, `name`, `resumed` | A character starts playing |
| `session.character_deactivated` | `session`, `character_id`, `reason` | It stops: switch, disconnect, kick, server stop |
| `session.suspended` | `session`, `character_id`, `until` | The connection dropped; the character waits for a reconnection |
| `session.closed` | `session`, `account_id`, `reason` | The session ended |
| `session.save` | `session`, `character_id` | Autosave, and before deactivation |
| `resource.started`, `resource.stopped` | `id` | Any resource started or stopped |
| `resource.stop` | `id` | Only to the stopping resource, before it unloads |
| `sixm.menu.blocked` **0.2.43** | `session`, `character_id?`, `feature`, `method`, `source` (`server` or `menu`) | A player tried an F8 menu feature the policy blocks ([Menu policy](menu-policy.md)); at most once per player and feature every 2 s |
| `sixm.wallet.rise` **0.2.43** | `session`, `character_id`, `rise`, `outcome` | A rise of a player's game wallet the NPC-loot rules did not credit ([The game's wallet](game-wallet.md)); a hint from the player's game, never money to pay out |

**Money, items and characters** (each payload also has `v = 1`):

| Event | Payload | When |
|---|---|---|
| `gameplay.economy.transaction` | `transaction_id`, `kind` (`transfer`, `deposit`, `withdrawal`, `grant`, `take`), `currency`, `amount`, `from?`, `to?` (each `{kind, id}`, kind `"character"` for a player) | Money moved. A shop or property sale has its own event instead |
| `gameplay.inventory.changed` | `container_id`, `owner` (`{kind, id}`), `change` (`add`, `remove`, `move_out`, `move_in`, `equip`), `def_id`, `quantity` | An item came, went, moved or was put on |
| `gameplay.shop.purchased` | `shop_id`, `character_id`, `def_id`, `quantity`, `total`, `currency`, `transaction_id` | Something was bought in a shop |
| `gameplay.property.purchased`, `.sold`, `.access_changed` | `property_id`, `character_id` and the sale's or access's own fields | A home changed hands, or who may enter it |
| `gameplay.character.created` | `character_id`, `account_id`, `name` | A new character |
| `gameplay.character.selected`, `.retired` | `character_id`, `account_id` | One was chosen, or given up |
| `gameplay.character.appearance_changed` | `character_id` | Its look changed |

There is no event before money moves, and none can stop it: check first, then call the service.

## Timers

```lua
local id = msix.timer.after(1500, function() ... end)    -- once
local id = msix.timer.every(1000, function() ... end)    -- repeating, at least 1 ms
msix.timer.cancel(id)
```

Precision is one server tick. A repeating timer never fires several times to catch up. At most
24 hours and 256 timers per resource.

## Commands

Permission `commands.register`.

```lua
msix.commands.register("acme-taxi-call", "acme-taxi-call <where>", function(args, invoker)
  -- args: the words after the name. invoker = {name = ..., console = true or false}
  return "reply text"        -- any value; an error() is reported to the caller
end)
```

- Names: 1-32 of lower-case letters, digits, `_` and `-`, unique on the server.
- The console runs them with `script <name> [args]`.
- **Player commands.** Players run a command when `gameplay.toml [player_commands] allowed` lists
  it: from the chat (`/acme-taxi-call airport`) or from a page. The server inserts the player's
  own session as `args[1]`, so the command knows who called and nobody can act for someone else.
  `no_session` lists commands that do not get it.

## Exports

```lua
-- in acme.core
msix.exports.define("format_name", function(name) return name:upper() end)
msix.exports.define("reset", function() ... end, {allow = {"acme.admin"}})  -- only these callers

-- in a resource whose manifest has [dependencies] "acme.core" = "^1.0"
local s = msix.resources.call("acme.core", "format_name", "alice")
```

Calls are synchronous and reach declared dependencies only, which keeps the graph acyclic: the
server starts dependencies first and stops dependents first. Errors in the export propagate to the
caller. At most 64 exports per resource and 8 nested calls.

## Files and modules

```lua
local names = msix.files.read("data/names.txt")   -- a file of this resource (1 MiB at most)
local util = require("lib.util")                  -- lib/util.lua of this resource, loaded once
```

Paths stay inside the resource folder.

## Permissions

A resource requests permissions in its manifest; the owner grants them in `gameplay.toml [grants]`.
It holds those requested **and** granted, plus a baseline every resource has: `log`,
`events.listen`, `events.emit`, `timers`, `exports`, `resources.call`, `files.read`. A call without
the permission raises `<function> requires permission '<permission>'`.

```lua
if msix.has_permission("store") then ... end
```

| Permission | Allows |
|---|---|
| `commands.register` | `msix.commands.register` |
| `store` | `msix.store.*` |
| `ui.methods` | `msix.ui.register_method`, `unregister_method`, `call` |
| `ui.events` | `msix.ui.emit` |
| `sixm.ui.send` | `msix.ui.send` (`online.*` events of the SixM Online interface) |
| `sixm.looks` | `msix.looks.people`, `msix.looks.expect` (the creator's saved looks, **0.2.40**) |
| `players.notify` | `msix.players.notify` |
| `http.request` | `msix.http.*`, to the URLs the owner allows in `[http]` (**0.2.40**) |
| `sixm.players.status` | `msix.players.status` |
| `sixm.players.spectate` | `msix.players.spectate` (**0.2.41**) |
| `sixm.players.permissions` | `msix.players.allowed` (**0.2.38**) |
| `sixm.players.wallet` | `msix.players.game_wallet`: the game's own wallet as the player's game reports it (**0.2.43**) |
| `sixm.menu.read` / `sixm.menu.manage` | `msix.menu.get_policy` / `msix.menu.set_policy` (**0.2.43**, [Menu policy](menu-policy.md)) |
| `sixm.wanted` | `msix.combat.raise_wanted` (**0.2.43**) |
| `sixm.npcs` | `msix.npcs.*`: shared NPC sites (**0.2.43**), people and cars on the street (**0.2.46**); experimental, [Shared world](shared-world.md) |
| `sixm.interact` | `msix.interact.*`: press-E prompts (**0.2.46**, experimental, [Press E](press-e.md)) |
| `sixm.players.client` | `msix.players.set_client_options` (**0.2.46**) |
| `sixm.powers` | `msix.powers.*`: flight, super jumps, strength and heat vision (**0.2.47**, experimental, [Superpowers](powers.md)) |
| `sixm.hoverbike` | `msix.hoverbike.*`: the flying bike with rockets (**0.2.47**, experimental, [Hoverbike](hoverbike.md)) |
| `sixm.arena` | `msix.arena.*`: arenas for minigames (**0.2.48**, in development, [SixM Arcade](arcade.md)) |
| `sixm.players.identity` | `msix.players.identity` (0.2.49) |
| `sixm.weapons` | `msix.weapons.*`: a player's weapons (0.2.49, [Weapons and control](weapons-and-control.md)) |
| `sixm.players.control` | `msix.players.control`, `controlled`, `engine`: hands up, handcuffs, held in place, the engine (0.2.49, [Weapons and control](weapons-and-control.md)) |
| `sixm.voice` | `msix.voice.*`: radio channels and calls (0.2.49, [Radio channels and calls](voice-channels.md)) |
| `sixm.online.spawn` | `msix.online.set_spawn`, `msix.online.clear_spawn` |
| `sixm.online.policy` | `msix.online.resources` |
| `world.read` | `msix.world.player_pose`, `msix.world.visible_players` |
| `sessions.read` / `sessions.manage` | `msix.session.get`, `list`, `character`, `characters` / select, create, deactivate, kick |
| `characters.*`, `economy.*`, `inventory.*`, `shops.buy`, `property.*`, `gameplay.define` | [Gameplay services](#gameplay-services) |
| `vehicles.read`, `vehicles.manage`, `vehicles.admin` | Vehicle records, spawning and catalogue (the SDK's `api/gameplay.json`) |

## Players and sessions

A **session** is a player's connection; it has at most one active **character**. Identity always
comes from the server: never trust a session or character id sent by a page or typed as an argument.

| Function | Permission | Returns |
|---|---|---|
| `msix.session.list()` | `sessions.read` | `{{session, account_id, display_name, state, character_id, ...}}`; `state` is `authenticated`, `active` or `suspended` |
| `msix.session.get{session}` | `sessions.read` | That session, or an error |
| `msix.session.character{session}` | `sessions.read` | The active character id; errors `no-session`, `no-character` |
| `msix.players.status{session}` | `sixm.players.status` | `{ping_ms?, role?, voice?}`: the player's reported ping, operator role and proximity voice (`on`, `off`, `talking`; absent without voice chat; `voice` **0.2.40**) |
| `msix.players.allowed{session, permission}` **0.2.38** | `sixm.players.permissions` | `true` when the player's server roles hold the permission (operators included, custom roles from `server.toml [[roles]]`). `false` for an unknown session |
| `msix.players.notify{session, text}` | `players.notify` | Sends a line of text (1-1000 bytes) to the player |
| `msix.players.game_wallet(session)` **0.2.43** | `sixm.players.wallet` | `{cash, bank, observed_ms, mode, cap, mirror}`: the game's own pocket cash and bank app balance as the player's game last reported them (advisory), or `nil` ([The game's wallet](game-wallet.md)) |
| `msix.menu.get_policy(session)` **0.2.43** | `sixm.menu.read` | The F8 menu's policy for the player: `{session, enabled, mode, features = {name = bool}, roles, overridden}`, or `nil` |
| `msix.menu.set_policy(session, {enabled, roles, features} \| nil)` **0.2.43** | `sixm.menu.manage` | This resource's word on one player's menu (`nil` clears it); the game is told at once. Returns the new policy |
| `msix.combat.raise_wanted{session, level, label?}` **0.2.43** | `sixm.wanted` | Raises a playing player's wanted level (1-5) as a shared level labelled `label`; never lowers. `true` when they have at least that level now |
| `msix.players.spectate{session, target?}` **0.2.41** | `sixm.players.spectate` | What the player's game streams follows `target`, another player of the same instance, at any distance; the player's own character stays in scope. Without `target`: back to its own surroundings. `{entity}` (the target's entity, `"0"` when cleared) or `false` (not in the world, itself, another instance). The camera is up to the game: `online.chat` sends it the target's position |
| `msix.players.set_client_options(session, {world = {...}} \| nil)` **0.2.46** | `sixm.players.client` | Changes the [`[client.world]`](server-modes.md#client-options-client) options for one player until they leave, for example `{world = {wanted_level = false}}` for a police officer on duty. Replaces what was set before; `nil` gives the server's own options back |
| `msix.characters.check_name{name}` (0.2.49) | `sessions.manage` | `{ok, code?, message?}`: whether a new character may have this name ([rules](roleplay.md#character-names)); the character page is held to the same |
| `msix.players.identity{session}` (0.2.49) | `sixm.players.identity` | The SixM account id, `"sxm_..."`, as `operators.toml` and the console write it; on a server with other logins that identity (`"synthetic:alice"`). For lists a server owner fills in. `nil` for an unknown session |
| `msix.weapons.give{...}`, `.remove{...}`, `.set{...}`, `.release{session}`, `.list{session}` (0.2.49) | `sixm.weapons` | Gives and takes weapons, or decides exactly what a player has. [weapons-and-control.md](weapons-and-control.md) |
| `msix.players.control{session, pose?, freeze?, weapons?, vehicles?}`, `.controlled{session}`, `.engine{session, on}` (0.2.49) | `sixm.players.control` | Hands up, handcuffs, held in place; the engine of the vehicle they drive. [weapons-and-control.md](weapons-and-control.md) |
| `msix.voice.join{session, channel, same_instance?}`, `.leave{session, channel}`, `.talk_to{session, channel}`, `.call{a, b}`, `.hangup{session}`, `.status{session}` (0.2.49) | `sixm.voice` | Radio channels and calls between players, wherever they are; events `voice.talk_start`, `voice.talk_stop`, `voice.call_ended`. [voice-channels.md](voice-channels.md) |
| `msix.world.player_pose{session}` | `world.read` | `{x, y, z, heading, speed_mps, moving, entity, world, generation, tick}` from the server's authoritative state, or `nil` |
| `msix.world.visible_players{session}` | `world.read` | The other players in that player's area of interest |

## Shared NPCs (experimental)

`msix.npcs.sites()`, `list{site?}`, `set_state{entity, state}`, `spawn{site, model, x, y, z, ...}` and
`remove{entity}` (permission `sixm.npcs`, **0.2.43**): the NPCs of `[[population.sites]]` places,
the same for every player. They need `[population] enabled = true`; otherwise each raises
`population is off`. See [Shared world](shared-world.md#npc-sites).

From **0.2.46**, for the people and cars on the street:

| Function | Does |
|---|---|
| `msix.npcs.near{session, radius}` | The shared pedestrians within `radius` (1-30 m) of a player, nearest first, at most 8: `{entity, model, x, y, z, distance}` |
| `msix.npcs.street_car{session}` | The street car (traffic or parked) the player drives: `{entity, key, model, parked, x, y, z, heading, speed}`, else `nil`. A garage or spawned car is never one |
| `msix.npcs.take_car{session, entity}` | Takes that car from the street for good. `true` once, for its driver only |
| `msix.npcs.spawn{vehicle, model, x, y, z, heading?, outfit?, instance?, order?, ...}`, `.drive{entity, order, to? \| from?, speed?, style?, arrive_m?}`, `.drivers{entity?}` (0.2.49) | A person at the wheel of a car, who drives to a place, drives about, flees or stops, the same for every player; event `npcs.driver` (`arrived`, `taken`, `wrecked`). Off without `[population] drivers`. [npc-drivers.md](npc-drivers.md) |

## Press E (experimental)

`msix.interact.show{session, id, options, ...}`, `hide{session, id?}`, `supported{session}` and
`react{session, entity, kind}` (permission `sixm.interact`, **0.2.46**), and the event `interact.used`
`{session, id, option, resource}`. See [Press E](press-e.md).

From **0.2.47**, off unless the server switches them on: `msix.powers.grant{session, powers, look?, flight_mps?, jump_m?}`,
`revoke`, `get`, `supported` and `enabled` ([Superpowers](powers.md)), and `msix.hoverbike.spawn{character_id, location, ...}`,
`status`, `refill` and `enabled` ([Hoverbike](hoverbike.md)).

From **0.2.48**, in development and off unless `[arena] enabled = true`: `msix.arena.*` ([SixM Arcade](arcade.md)).

## SixM Online

| Function | Permission | Does |
|---|---|---|
| `msix.online.realm()` | none | `"official"`, `"community"` or `""`: the server's `[online] realm` |
| `msix.online.resources()` | `sixm.online.policy` | `{{id, permissions}, ...}`: installed resources and the permissions they hold |
| `msix.online.set_spawn{character_id, x, y, z, heading}` | `sixm.online.spawn` | Where the character enters the world (a home); heading in degrees |
| `msix.online.clear_spawn{character_id}` | `sixm.online.spawn` | Back to the server spawn |

Rewards on a SixM Online server go through `online.activities`, never through your own economy
calls: [SixM Online for resource developers](sixm-online.md).

## Storage

Permission `store`. A key-value store per resource, in the server database: it survives restarts,
and no resource can read another's. Values are any [value](#values) up to 64 KiB of JSON.

| Function | Does |
|---|---|
| `msix.store.get(key)` | The value, or `nil` |
| `msix.store.set(key, value [, {ttl_s = n, if_absent = true}])` | Writes; `false` when `if_absent` and the key exists |
| `msix.store.delete(key)` | `true` when it existed |
| `msix.store.incr(key [, by [, {ttl_s = n}]])` | Adds atomically to a whole number (default 1) and returns the new value. The expiry is set when the key is created |
| `msix.store.set_many({[key] = value, ...} [, {ttl_s}])` | Up to 100 keys in one transaction |
| `msix.store.delete_many({key, ...})` | Up to 100 keys |
| `msix.store.keys{prefix = ..., cursor = ..., limit = 1-1000}` | `{keys, next_cursor}`, in key order; `next_cursor` is `nil` on the last page |

Keys are 1-128 bytes. A resource holds at most 100,000 live keys (the owner can change it).

## UI pages

How a page and a resource work together is in [UI pages that talk to your resource](ui-pages.md).

| Function | Permission | Does |
|---|---|---|
| `msix.ui.register_method{method = name, command = cmd}` | `ui.methods` | A page's `msix.request(name, params)` runs this resource's command `cmd` (registered first) |
| `msix.ui.call()` | `ui.methods` | Inside that command: `{method, params, session, account_id, character_id?, name, display_name, ui?}`. Raises outside a page call |
| `msix.ui.error(code, message)` | none | Return it from the handler to refuse: the page's promise rejects with `{code, message}` |
| `msix.ui.unregister_method(name)` | `ui.methods` | Stops serving a method |
| `msix.ui.emit{name, data, to = session \| {sessions} \| "all", character_id = id, ui = id}` | `ui.events` | An event to players' pages; give `to` or `character_id`. Returns the number of players |
| `msix.ui.send{session, name = "online.*", data}` | `sixm.ui.send` | An event for the SixM Online interface (chat, HUD): `online.notify`, `online.objective`, `online.blips` ([SixM Online](sixm-online.md)) |
| `msix.looks.people{models = {ids}}` **0.2.40** | `sixm.looks` | The character creator's people: a game may report one of them only as its saved look. Returns how many the server keeps |
| `msix.looks.expect{session, model}` **0.2.40** | `sixm.looks` | The look a session saved: a creator person's id, or `""` (the story character, no look) |

Method and event names are 2-8 dot-separated parts of `a-z 0-9 _ -`, at most 64 bytes, under your
resource id (`acme.taxi.book`); the owner can grant more names in `[resource_api.namespaces]`. The
server's own names (`bank.*`, `wallet.*`, `characters.*` and others) are reserved. A reply or an
event is at most 4096 bytes, sent whole or refused. Events are limited to 20 per second per
resource and player (bursts of 40).

Servers built with a newer scripting library also accept `export = name` instead of `command`; the
command form works on every server.

## Outbound HTTP

**0.2.40.** Permission `http.request`. Calls to the backends the server owner lists in
`gameplay.toml` `[http] allow`; everything else is refused. Full guide: [Outbound HTTP](http.md).

| Function | Does |
|---|---|
| `msix.http.request{url, method?, headers?, body? \| json?, timeout_ms?, max_redirects?}` | Starts a request and returns its id. Errors at once: `not_allowed:`, `busy:`, `rate_limited:`, `too_large:`, `closed:` (official realm), or the invalid option |
| `msix.http.result(id)` | `{id, ok, status, headers, body, json?, code?, error?, url, redirects, duration_ms}` once it has arrived, else `nil`; collected once |
| `msix.http.poll()` | Every response of this resource that has arrived, collected |
| `msix.http.cancel(id)` | `true` when it was pending; its response never comes |
| `msix.http.allowed(url)` | Whether the owner's list covers the URL |

The event `http.response` `{id, resource}` (source `host`) says a response arrived; only that
resource can collect it. `json` is the parsed body of a JSON response. `code` is set when no usable
response came: `blocked`, `dns`, `connect`, `tls`, `timeout`, `too_large`, `redirect_blocked`,
`protocol`, `cancelled`. HTTPS certificates are always verified; redirects stay on the list.

```lua
local pending = {}
local function http(options, callback) pending[msix.http.request(options)] = callback end
msix.on("http.response", function(e, info)
  if info.source ~= "host" or e.resource ~= msix.resource.id or not pending[e.id] then return end
  local r = msix.http.result(e.id)
  if r then local cb = pending[e.id]; pending[e.id] = nil; cb(r) end
end)
http({url = "https://api.example.com/v1/status"}, function(r) msix.log.info(r.status, r.body) end)
```

## Time

| Function | Returns |
|---|---|
| `msix.time.now_ms()` | Milliseconds since the server started (monotonic): use it to measure durations |
| `os.time()`, `os.date()`, `os.clock()` | Wall-clock time in seconds, as in Lua |

## Gameplay services

The server's gameplay services keep characters, money, items, shops and properties consistent
(a character pays only from its own accounts, sells only what it owns). Your resource decides who
may act: map the caller's session to its character with `msix.session.character`.

| Area | Functions | Permissions |
|---|---|---|
| Characters | `msix.characters.get`, `list`, `create`, `attributes`, `set_attribute`, `outfits.*`, `data.get/set` (per resource) | `characters.read`, `characters.manage`, `characters.data` |
| Economy | `msix.economy.balance`, `accounts`, `ledger`, `transfer`, `deposit`, `withdraw`, `grant`, `take` | `economy.read`, `economy.transfer`, `economy.admin` (creates or destroys money) |
| Inventory | `msix.inventory.container`, `items`, `add`, `remove`, `move`, `equip` | `inventory.read`, `inventory.manage`, `inventory.admin` |
| Shops | `msix.shops.get`, `purchase` (pay, stock and items in one transaction), `define` | `shops.buy`, `gameplay.define` |
| Property | `msix.property.get`, `purchase`, `sell`, `rent`, `grant_access`, `can_enter` | `property.read`, `property.manage` |

Every function takes one table of named fields: `msix.economy.balance{character_id = id, currency = "USD"}`.
Amounts are whole numbers in the currency's smallest unit (cents). Errors start with a code:
`insufficient-funds: ...`, `out-of-stock: ...`. The SDK's `api/gameplay.json` describes each one.

### Vehicle seats

A catalogue model's `seats` is its capacity, the driver's seat included: 4 means seat 0 (the
driver) and passenger seats 1 to 3. It must be an integer from 1 to 16; a model without it stops
the server at start. The vehicle service enforces it below every script:
`msix.vehicles.enter{vehicle_id, generation, character_id, seat}` refuses a seat beyond the model
(`invalid: seat must be 0-<seats-1> for this model`) and a taken seat (`occupied: the seat is
taken`); of two players asking for the same free seat at once, one gets it. A seat is freed when
its player gets out, disconnects, changes instance or dies. Every player in range gets
`vehicle.state` with `seats` (sessions) and `seat_entities`, one entry per seat, `false` when free.
`vehicles.freeroam`'s `getin` picks only free seats that exist. From 0.2.41 passengers ride along in
every game that shows the car.

### Vehicle speed, jumps and aircraft (0.2.41.7)

The server no longer refuses a driver's samples for speed: every catalogue model may go as fast as
its driver's game takes it. A jump no driving explains (a teleport, a respawn, a stall) moves the car
there as a relocation, in races and missions too (0.2.41 refused a jump of more than 300 m there),
and the server logs `vehicle_relocated`. A resource that must keep a car on a route checks positions
itself, as `online.races`' `[abandon]` does.

A model in the `plane` or `helicopter` category, or with `"metadata": {"air": true}` in the
catalogue (the server package sets it on `lazer`), is seen within `[vehicles] air_stream_radius_m`
(3000 m) and sent every tick it moves.

`msix.vehicles.spawn_driven{..., bound = false}` spawns a car that is not removed when its character
stops playing, so another player can drive on; it still goes once it stood empty for
`idle_despawn_s`. Without `bound`, or on an older server, the car goes `[vehicles] owner_grace_s`
after its character stops playing.

## Errors and limits

- An error in an event handler, timer, command or export is logged with the file, line and a stack
  trace, and counted. A resource with 20 errors in 10 seconds is stopped.
- Each call has a budget of 5,000,000 Lua instructions and 250 ms of processor time on a SixM server (the
  owner sets the time with `[gameplay] script_time_per_call_ms`, 50 to 1000; up to 0.2.46 it was real time and
  included database writes); loading the scripts, 50,000,000 instructions and 1 s. Exceeding it raises
  `instruction limit exceeded` or `time limit exceeded`. `pcall` does not stop that error: the call ends where it was.
  So pay one player in one call, and write down what you still owe before you pay it. Every other limit is in
  [Performance and limits](performance.md).
- Each resource has 16 MiB of memory.
- Removed from the standard library: `io`, `debug`, `package`, `dofile`, `loadfile`, `string.dump`,
  most of `os` (kept: `time`, `clock`, `date`, `difftime`). `load` takes source text only.

## The manifest (`resource.toml`)

```toml
[resource]
id = "acme.taxi"                    # required; the folder name
version = "1.2.0"                   # required; MAJOR.MINOR.PATCH
scripts = ["main.lua", "rides.lua"] # required; run in this order
name = "Taxi"
description = "Players call a taxi."
authors = ["Acme"]
config = "config.toml"              # read as msix.config
permissions = ["commands.register", "store"]

[dependencies]                      # started first, stopped after this one
"acme.core" = "^1.0"                # >=1.0.0, <2.0.0
"gameplay.characters" = ">=2.1, <3"

[limits]                            # can only lower the server's limits
memory_mb = 8
```

| Requirement | Accepts |
|---|---|
| `^1.2` or `1.2` | `>=1.2.0, <2.0.0` (for `0.x`: the same minor) |
| `~1.2` | `>=1.2.0, <1.3.0` |
| `=1.2.3`, `>1.2`, `>=1.2`, `<2`, `<=2.1` | The comparison |
| `*` | Any version |
| `>=1.2, <1.5` | All terms |

The server refuses to start a resource whose dependencies are missing, have an unsuitable version
or form a cycle, and names the problem. More in [Package and share a resource](packaging.md).

## Testing

`sixm-server --test-resource <folder>` runs the resource's `test.lua`; `lua5.4 sixm_test.lua
<folder>` does the same without a server (the file is `lua/sixm_test.lua` in the [SDK](https://github.com/PlaySixM/sdk)). Each `test(name, fn)` case gets a
fresh fake server `s` and a fresh copy of the resource. The resource's scripts run when the case
first needs them (or at `s:start()`).

**Set up the world** (before the resource starts):

| Call | Does |
|---|---|
| `s:stub(name, fn [, permission])` | Stands in for a server function, such as `s:stub("world.player_pose", function(q) return {x = 1, y = 2, z = 0} end, "world.read")` |
| `s:dependency(id, {exports = {name = fn}})` | A dependency and its exports (each declared dependency must be given) |
| `s:config{key = value}` | Overrides configuration keys |
| `s:deny(permission)` | Models a server that did not grant it |
| `s:menu{mode, roles, features}` **0.2.43** | The server's `[menu]` table for `msix.menu.*`; `s:player{roles = {...}}` gives a player roles, `s:menu_policy(session)` and `s:menu_set(session, t)` call `msix.menu.*` as the resource would. `s:player{game_wallet = {...}}` is what `msix.players.game_wallet` returns. Stub `msix.npcs.*` and `msix.combat.raise_wanted` with `s:stub` |
| `s:player{session, name, character_id?, account_id?}` | A player who is online (any time) |
| `s:http(prefix, handler)` | A backend: `msix.http` requests whose URL starts with `prefix` go to `handler(request)`, which returns `{status, body, json, headers}` or `{code, error}`. Other URLs are refused (`not_allowed:`) |

**Drive it:**

| Call | Does |
|---|---|
| `s:command(name, args [, invoker])` | Runs a command, returns its reply; an error fails the test |
| `s:try_command(name, args)` | Returns `ok, reply_or_error` |
| `s:emit(event, payload [, source])` | A server event (any name, `session.*` included). With `source` (**0.2.46**) it comes from that other resource, as its `msix.emit` would send it |
| `s:cut(name [, nth])` **0.2.47** | The time limit at a place you choose: the nth call from now on of a function (`"economy.grant"`) or of a dependency's export (`"online.activities.finish"`) does its work, then the script's call ends there. `pcall` does not stop it |
| `s:advance(ms)` | Moves the clock; due timers fire in order; `msix.http` responses arrive |
| `s:http_flush()`, `s:http_requests()` | Delivers `msix.http` responses now; the requests made so far |
| `s:ui(method, params, session)` | Calls a page method as that player: `{ok = true, result}` or `{ok = false, code, message}` |
| `s:export(name, ...)` | Calls one of the resource's exports |

**Look at the result:**

| Call | Returns |
|---|---|
| `s:messages{name = ..., to = ..., kind = ...}` | What was sent to players: `ui.emit`, `ui.send` and `notify` entries `{kind, to, name, data}` |
| `s:store_get(key)`, `s:store_set(key, value)` | The resource's store |
| `s.logs`, `s.errors`, `s.emitted` | Log lines, script errors, events the resource emitted |
| `test.config`, `test.manifest` | The resource's configuration and manifest |

**Assertions:** `test.eq(actual, expected [, message])` compares tables deeply;
`test.ok(value [, message])`; `test.fails(fn, text)` expects an error containing `text`.

A script error in an event handler, timer or page method fails the case unless it calls
`s:expect_errors()`. A `test.lua` that registers no cases runs as a plain script (stub `msix`
yourself and `dofile("main.lua")`), which is how the older examples are written.
