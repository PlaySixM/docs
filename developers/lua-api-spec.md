# Lua API specification

This page is the contract between a SixM server and the resources it runs: what a resource may
rely on, what the server guarantees, and how the contract changes between versions. It matches
SixM 0.2.48 and the [SDK](https://github.com/PlaySixM/sdk)'s `api/*.json` catalogue.

The guides explain how to use each part; the [scripting reference](../reference/README.md) gives
every function's arguments, results and errors. Where this page and the reference disagree, the
reference (generated from the SDK) is right and this page is a bug: report it.

- [Scope](#scope) · [Versions](#versions) · [The resource](#the-resource) · [The sandbox](#the-sandbox)
- [Permissions and grants](#permissions-and-grants) · [Lifecycle](#lifecycle) · [Errors](#errors)
- [Events](#events) · [Exports](#exports) · [Commands](#commands) · [UI pages](#ui-pages)
- [The msix API by module](#the-msix-api-by-module) · [Server status](#server-status)
- [Compatibility policy](#compatibility-policy)

## Scope

The contract covers what a server resource can see:

- the resource folder and its manifest, `resource.toml`;
- the Lua environment: the `msix` table and the parts of the standard library a resource has;
- permissions, grants and the owner's settings in `gameplay.toml` that a resource depends on;
- server events, exports and commands;
- the UI page bridge: a page's `manifest.json` and `api.json`, `msix.request` and `msix.on`.

It does not cover the game client, the launcher, the game network protocol, the account service
or the server's internals. None of these is a public interface, and a resource cannot reach them.
SixM is in public alpha: read [Compatibility policy](#compatibility-policy) before you rely on a
function marked **alpha**.

## Versions

| Version | Where | Format |
|---|---|---|
| SixM | The server's `VERSION` file, `sixm status`, the [upgrading guide](upgrading.md) | `0.MINOR.PATCH`, hotfixes add a fourth part (`0.2.41.7`) |
| Your resource | `version` in `resource.toml`, `msix.resource.version` | `MAJOR.MINOR.PATCH` |
| Catalogue | `"version"` in each SDK `api/*.json` file | An integer, raised when the file's format changes |

The runtime is Lua 5.4.

## The resource

A resource is a folder under the server's `resources/` directory. The folder name is the
resource id.

**Id.** 3 to 64 characters of `a-z`, `0-9`, `_` and `-`, in dot-separated parts that each start
with a letter (`acme.taxi`). Start it with your own name so it does not clash with
anyone else's.

**`resource.toml`.**

| Key | Required | Contract |
|---|---|---|
| `[resource] id` | Yes | Equals the folder name, or the resource does not start |
| `version` | Yes | `MAJOR.MINOR.PATCH`; compared by `[dependencies]` ranges |
| `scripts` | Yes | Lua files run once, in this order, at start |
| `name`, `description`, `authors` | No | Shown by `resource info` |
| `config` | No | A TOML file read into `msix.config`, with the owner's `[resource_config."<id>"]` top-level keys applied over it |
| `permissions` | No | Permissions the resource asks for. Requesting grants nothing by itself |
| `[dependencies]` | No | `"<id>" = "<range>"`. Started first, stopped last; the only resources whose exports this one may call |
| `[limits]` | No | Lowers this resource's budgets (`memory_mb`). A manifest never raises them |
| `[client] ui` | No | Up to 4 page folders the server sends to players |

**Dependency ranges.** `^1.2` and `1.2` accept `>=1.2.0, <2.0.0` (for `0.x`, the same minor);
`~1.2` accepts `>=1.2.0, <1.3.0`; `=`, `>`, `>=`, `<`, `<=` compare; `*` accepts any version;
terms separated by commas must all hold. The server refuses to start a resource whose dependency is
missing, has an unsuitable version or forms a cycle, and says which.

`sixm-server --check-resources <folder>` checks manifests, dependencies, Lua syntax, grants and
pages and exits with code 1 on an error. Full guide: [Resources and resource.toml](resources.md).

## The sandbox

- Each resource runs in its own Lua 5.4 instance. Resources share nothing but what the API passes
  between them.
- **Available:** `string`, `table`, `math`, `utf8`, `coroutine`, `pcall`, `error`, `load` (source
  text only), and from `os` only `time`, `clock`, `date` and `difftime`. `require("a.b")` loads
  `a/b.lua` from the resource folder once; `msix.files.read` reads a file inside it.
- **Not available:** `io`, `debug`, `package`, `dofile`, `loadfile`, `string.dump`, the rest of
  `os`, and the game's native functions.
- **Values.** Everything that crosses to the server, another resource or a page is copied plain
  data: `nil`, booleans, numbers, strings and tables of these, at most 32 levels deep and 1 MiB. A
  table is a list or a record with string keys, never both. Functions and cycles are refused. An
  empty table travels as an empty record.
- **Budgets.** Each call into the resource has 5,000,000 instructions and 250 ms of processor time (the owner may set
  50 to 1000 ms; real time up to 0.2.46); loading has 50,000,000 instructions and 1 s. Each resource has 16 MiB of memory
  unless `[limits]` lowers it. Every other limit is in [Performance and limits](performance.md).

## Permissions and grants

A resource holds a permission when it **requested** it in `resource.toml` **and** the server owner
**granted** it in `gameplay.toml [grants]`. Every resource also holds the baseline: `log`,
`events.listen`, `events.emit`, `timers`, `exports`, `resources.call` and `files.read`.

- A call without the permission raises `<function> requires permission '<permission>'`. Nothing
  else happens.
- `msix.has_permission(name)` tells a resource what it holds, so it can degrade instead of failing.
- Grants are read when the server starts.
- Player permissions are separate: operator roles and custom roles decide what a player may do.
  A resource checks them with `msix.players.allowed{session, permission}` and cannot grant them.

Every permission and the functions it unlocks: [Permissions](../reference/permissions.md). How
owners grant them: [Commands and permissions](commands-and-permissions.md).

## Lifecycle

1. **Start.** The server checks the manifest and dependencies, then runs `scripts` in order. An
   error while loading stops the start and names the file and line.
2. **Running.** The resource runs only when called: an event, a timer, a command, an export or a
   page method. Each call has its own budget.
3. **Stop.** The resource receives `resource.stop` (only it does). Then the server removes its
   listeners, timers, commands, exports and page methods and closes its Lua instance. Only the
   [store](store.md) and the gameplay services keep data across a stop.

A restart is a stop and a start, and restarts the resources that depend on it. 20 errors within
10 seconds stop a resource.

## Errors

- A function that fails **raises** a Lua error. Catch the ones you expect with `pcall`.
- The gameplay services start the message with a code and a colon (`insufficient-funds: ...`). The
  code is part of the contract; the text after it is not. The codes are listed in the
  [scripting reference](../reference/README.md) and on each function.
- An error in your handler, timer, command or export is logged with the file, line and stack, and
  counted. It never stops other resources' handlers.

## Events

| Guarantee | |
|---|---|
| Queued | `msix.emit` returns at once. Delivery happens after the current call returns |
| Ordered | Events are delivered in the order they were emitted |
| Everyone | Every listening resource gets it, the emitter included |
| Copied | Each listener gets its own copy of the payload |
| Isolated | An error in one handler does not stop the others |
| Bounded | 256 listeners per resource; queued events at most 8 MiB per resource and 64 MiB in total; `msix.emit` raises when the queue is full |

Names are 1 to 64 of `a-z 0-9 _ - . :`, starting with a letter. Start yours with your resource id.
Names starting with `resource.`, `player.`, `server.`, `session.`, `host.` or `gameplay.` come only
from the server: `msix.emit` refuses them, so a resource cannot fake a login or a payment.

The server's events and their fields: [Server events](../reference/events.md). A payload may gain
fields in a later version; ignore the ones you do not know.

## Exports

- A resource may call the exports of the resources in its `[dependencies]` only.
- Calls are synchronous and share the caller's budget. Arguments and results are copied; only the
  first return value reaches the caller.
- An error in the export is raised in the caller.
- 64 exports per resource; calls nest at most 8 deep. `{allow = {...}}` restricts the callers.
- What an export does still needs the exporting resource's own permissions.

Version your exports with your resource: adding one or an optional argument is a MINOR version,
removing one or changing its result is a MAJOR version. Guide: [Exports](exports.md).

## Commands

`msix.commands.register(name, description, handler)` (permission `commands.register`). Names are 1
to 32 of `a-z 0-9 _ -`, unique on the server. The console runs them with `script <name>`. Players
run one only when the owner lists it in `gameplay.toml [player_commands] allowed`, and then the
server inserts the player's own session as `args[1]`. Never take a session or character id from
what a player typed. Guide: [Commands and permissions](commands-and-permissions.md).

## UI pages

A page is a folder with `manifest.json`, `api.json` and an entry HTML file. The page is a client
of its resource; the resource is its server.

**Page side.** The page loads the bridge the host serves (`/_msix/msix-ui.js`, or `connect()` from
the SDK's `ui/index.mjs`) and uses:

| Call | Contract |
|---|---|
| `msix.request(method, params)` | A promise of the handler's result. Rejects with `{code, message}`: the resource's own code, or `unknown_method`, `unavailable`, `handler_failed`, `too_large` |
| `msix.on(event, listener)` | Subscribes to an event the page has permission for. Returns a function that unsubscribes |
| `info()` (SDK bridge) | What the host reports about itself |

**Manifest.** `id`, `version`, `title`, `entry` and `permissions`; the optional `sixm` object sets
`kind` (`panel`, `fullscreen` or `hud`), `width`, `height` and `hotkey` (F3 or F4; F2, F5 and F6 also work). A page sent to
players may request only `app.call:<resource id>.*`, `app.events:<resource id>.*` and `ui.focus`.

**`api.json`** lists every method the page calls with the permission `app.call:<method>`. The host
refuses any other call inside the page. Pages run under `script-src 'self'`: inline scripts never
run.

**Resource side.**

| Function | Permission | Contract |
|---|---|---|
| `msix.ui.register_method{method, command}` | `ui.methods` | A page's request for `method` runs this resource's command |
| `msix.ui.call()` | `ui.methods` | Inside that command: `{method, params, session, account_id, character_id?, name, display_name, ui?}`. Raises outside a page call |
| `msix.ui.error(code, message)` | none | Returned from the handler, rejects the page's promise with that code |
| `msix.ui.emit{name, data, to, character_id?, ui?}` | `ui.events` | Sends an event to players' pages that may receive it; returns how many players |

Identity comes from the connection: `msix.ui.call()` says who called, and a page cannot claim to be
someone else. Page params are untrusted. A request, reply or event is at most 4096 bytes, sent
whole or refused; events are limited to 20 a second per player (bursts of 40). Method and event
names are 2 to 8 dot-separated parts under your resource id. Guides: [UI pages](ui-pages.md) and
[Send your pages to players](client-content.md); the server's own page methods:
[Server page methods and events](../reference/ui-methods.md).

## The msix API by module

Every function a resource can call, from the SDK catalogue. **tested**: the SDK's status
"server tested", checked against a real server and covered by the
[compatibility policy](#compatibility-policy). **alpha**: "alpha server contract", implemented by
the server but still allowed to change between minor versions. Arguments in `(...)` are
positional; `{...}` is one table of named fields; `?` marks an optional field and `[...]` an
optional argument.

### msix

Listen to and send events between resources, check a permission, and read this resource's manifest and configuration. [Reference](../reference/msix.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.on(event, handler) -> integer` | `events.listen` (baseline) | tested |
| `msix.off(id) -> boolean` | `events.listen` (baseline) | tested |
| `msix.emit(event, [payload])` | `events.emit` (baseline) | tested |
| `msix.has_permission(permission) -> boolean` | none | tested |

### msix.timer

Run a function once after a delay or repeatedly. The server's replacement for Wait() loops: timers cost nothing while they wait. [Reference](../reference/msix.timer.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.timer.after(ms, fn) -> integer` | `timers` (baseline) | tested |
| `msix.timer.every(ms, fn) -> integer` | `timers` (baseline) | tested |
| `msix.timer.cancel(id) -> boolean` | `timers` (baseline) | tested |

### msix.commands

Register a command the console runs with script &lt;name&gt;, and players run as /&lt;name&gt; once the owner allows it in gameplay.toml [player_commands]. [Reference](../reference/msix.commands.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.commands.register(name, description, handler)` | `commands.register` | tested |

### msix.exports

Define functions that resources depending on this one can call synchronously. [Reference](../reference/msix.exports.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.exports.define(name, fn, [options])` | `exports` (baseline) | tested |

### msix.resources

Call an export of a resource this one declares in [dependencies]. [Reference](../reference/msix.resources.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.resources.call(id, export, ...) -> any` | `resources.call` (baseline) | tested |

### msix.files

Read a file inside this resource's folder. require("lib.util") loads lib/util.lua the same way. [Reference](../reference/msix.files.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.files.read(path) -> string` | `files.read` (baseline) | tested |

### msix.log

Write to the server log, tagged with the resource id. print() is msix.log.info. [Reference](../reference/msix.log.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.log.debug(...)` | `log` (baseline) | tested |
| `msix.log.info(...)` | `log` (baseline) | tested |
| `msix.log.warn(...)` | `log` (baseline) | tested |
| `msix.log.error(...)` | `log` (baseline) | tested |

### msix.time

A monotonic millisecond clock for durations. os.time() and os.date() give the wall clock. [Reference](../reference/msix.time.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.time.now_ms() -> integer` | none | tested |

### msix.session

A session is a player's connection. It has at most one active character. Map a session to its character before you act for the player. [Reference](../reference/msix.session.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.session.list()` | `sessions.read` | alpha |
| `msix.session.get{session}` | `sessions.read` | alpha |
| `msix.session.character{session}` | `sessions.read` | alpha |
| `msix.session.characters{session}` | `sessions.read` | alpha |
| `msix.session.select_character{session, character_id}` | `sessions.manage` | alpha |
| `msix.session.create_character{session, name, appearance, metadata?}` | `sessions.manage` | alpha |
| `msix.session.deactivate{session}` | `sessions.manage` | alpha |
| `msix.session.kick{session, reason?}` | `sessions.manage` | alpha |

### msix.players

Check a player's permissions, read their reported ping and operator role, send them a line of text, read or change their health, and let one player spectate another. [Reference](../reference/msix.players.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.players.vitals{character_id}` | `vitals.read` | alpha |
| `msix.players.spawn_points()` | `vitals.read` | alpha |
| `msix.players.damage{character_id, amount, cause, source?, request_key?}` | `vitals.manage` | alpha |
| `msix.players.heal{character_id, amount}` | `vitals.manage` | alpha |
| `msix.players.set_armor{character_id, armor}` | `vitals.manage` | alpha |
| `msix.players.kill{character_id, cause, source?}` | `vitals.manage` | alpha |
| `msix.players.respawn{character_id, location?, spawn_point?, force?}` | `vitals.manage` | alpha |
| `msix.players.status{session}` | `sixm.players.status` | alpha |
| `msix.players.spectate{session, target?}` | `sixm.players.spectate` | alpha |
| `msix.players.allowed{session, permission}` | `sixm.players.permissions` | alpha |
| `msix.players.notify{session, text}` | `players.notify` | alpha |
| `msix.players.game_wallet(session)` | `sixm.players.wallet` | alpha (0.2.43) |

### msix.world

Read players' authoritative positions and who can see whom, and read or set the time, weather and density every player receives. [Reference](../reference/msix.world.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.world.state()` | `world.read` | alpha |
| `msix.world.capabilities()` | `world.read` | alpha |
| `msix.world.set_time{hour, minute, second?}` | `world.manage` | alpha |
| `msix.world.set_time_scale{scale}` | `world.manage` | alpha |
| `msix.world.freeze_time{frozen}` | `world.manage` | alpha |
| `msix.world.set_weather{weather, transition_s?}` | `world.manage` | alpha |
| `msix.world.set_weather_cycle{stages}` | `world.manage` | alpha |
| `msix.world.set_density{channel, value}` | `world.manage` | alpha |
| `msix.world.player_pose{session}` | `world.read` | tested |
| `msix.world.visible_players{session}` | `world.read` | alpha |

### msix.vehicles

Server records of vehicles: owners, plates, keys and locks, condition, spawning and seats. What the game shows depends on the client runtime. [Reference](../reference/msix.vehicles.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.vehicles.models()` | `vehicles.read` | alpha |
| `msix.vehicles.model_key{asset}` | `vehicles.read` | alpha |
| `msix.vehicles.register{character_id?, owner?, model, plate?, metadata?, request_key?}` | `vehicles.admin` | alpha |
| `msix.vehicles.get{vehicle_id}` | `vehicles.read` | alpha |
| `msix.vehicles.by_plate{plate}` | `vehicles.read` | alpha |
| `msix.vehicles.owned{character_id?, owner?}` | `vehicles.read` | alpha |
| `msix.vehicles.transfer{vehicle_id, to_character?, to?, expected?}` | `vehicles.admin` | alpha |
| `msix.vehicles.set_plate{vehicle_id, plate}` | `vehicles.manage` | alpha |
| `msix.vehicles.set_metadata{vehicle_id, metadata}` | `vehicles.manage` | alpha |
| `msix.vehicles.grant_key{vehicle_id, character_id}` | `vehicles.manage` | alpha |
| `msix.vehicles.revoke_key{vehicle_id, character_id}` | `vehicles.manage` | alpha |
| `msix.vehicles.keys{vehicle_id}` | `vehicles.read` | alpha |
| `msix.vehicles.has_access{vehicle_id, character_id}` | `vehicles.read` | alpha |
| `msix.vehicles.set_locked{vehicle_id, locked}` | `vehicles.manage` | alpha |
| `msix.vehicles.remove{vehicle_id}` | `vehicles.admin` | alpha |
| `msix.vehicles.set_condition{vehicle_id, condition}` | `vehicles.manage` | alpha |
| `msix.vehicles.repair{vehicle_id}` | `vehicles.manage` | alpha |
| `msix.vehicles.spawn{vehicle_id, location, bound_to?, idle_despawn_s?}` | `vehicles.manage` | alpha |
| `msix.vehicles.spawn_temporary{character_id?, owner?, model, location, bound_to?, idle_despawn_s?, plate?, metadata?}` | `vehicles.manage` | alpha |
| `msix.vehicles.despawn{vehicle_id, reason?}` | `vehicles.manage` | alpha |
| `msix.vehicles.move{vehicle_id, generation, location}` | `vehicles.manage` | alpha |
| `msix.vehicles.drive{vehicle_id, generation, character_id, location, motion?}` | `vehicles.manage` | alpha |
| `msix.vehicles.report_damage{vehicle_id, generation, character_id, health?, wrecked?}` | `vehicles.manage` | alpha |
| `msix.vehicles.set_health{vehicle_id, health?}` | `vehicles.manage` | alpha |
| `msix.vehicles.grant_model{character_id, grant}` | `vehicles.admin` | alpha |
| `msix.vehicles.revoke_model{character_id, grant}` | `vehicles.admin` | alpha |
| `msix.vehicles.model_entitlements{character_id}` | `vehicles.read` | alpha |
| `msix.vehicles.may_drive{character_id, model}` | `vehicles.read` | alpha |
| `msix.vehicles.spawned()` | `vehicles.read` | alpha |
| `msix.vehicles.enter{vehicle_id, generation, character_id, seat}` | `vehicles.manage` | alpha |
| `msix.vehicles.leave{character_id, reason?}` | `vehicles.manage` | alpha |
| `msix.vehicles.seat_of{character_id}` | `vehicles.read` | alpha |
| `msix.vehicles.spawn_driven{character_id, model, location, idle_despawn_s?, replace?, generation, bound?}` | `vehicles.manage` | alpha |

### msix.instances

Separate copies of the world (the routing-bucket idea): apartments, solo sessions, an interview room. Players in different instances do not see each other. [Reference](../reference/msix.instances.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.instances.of{character_id}` | `instances.read` | alpha |
| `msix.instances.members{instance}` | `instances.read` | alpha |
| `msix.instances.list()` | `instances.read` | alpha |
| `msix.instances.place{character_id, instance, interior_id?, location?}` | `instances.manage` | alpha |
| `msix.instances.return_to_world{character_id, location?}` | `instances.manage` | alpha |
| `msix.instances.enter_property{character_id, property_id}` | `instances.manage` | alpha |
| `msix.instances.exit_property{character_id}` | `instances.manage` | alpha |

### msix.store

A key-value store per resource in the server database: kept across restarts, private to the resource. The SixM counterpart of KVP. [Reference](../reference/msix.store.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.store.get(key)` | `store` | alpha |
| `msix.store.set(key, value, options?)` | `store` | alpha |
| `msix.store.delete(key)` | `store` | alpha |
| `msix.store.incr(key, by?, options?)` | `store` | alpha |
| `msix.store.set_many(entries, options?)` | `store` | alpha |
| `msix.store.delete_many(keys)` | `store` | alpha |
| `msix.store.keys([{prefix?, cursor?, limit?}])` | `store` | alpha |

### msix.http

Call your own backend (a website, a Node.js API, a Discord bridge) over HTTPS without blocking the server. Only the URLs the server owner allows are reachable; responses come back to the resource that asked. The SixM counterpart of PerformHttpRequest. [Reference](../reference/msix.http.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.http.request{url, method?, headers?, body?, json?, timeout_ms?, max_redirects?}` | `http.request` | alpha |
| `msix.http.result(id)` | `http.request` | alpha |
| `msix.http.poll()` | `http.request` | alpha |
| `msix.http.cancel(id)` | `http.request` | alpha |
| `msix.http.allowed(url)` | `http.request` | alpha |

### msix.ui

Serve methods your pages call with msix.request, and send events to players' pages. [Reference](../reference/msix.ui.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.ui.send{session, name, data, nulls?}` | `sixm.ui.send` | alpha |
| `msix.ui.register_method{method, command}` | `ui.methods` | alpha |
| `msix.ui.call()` | `ui.methods` | alpha |
| `msix.ui.unregister_method(method)` | `ui.methods` | alpha |
| `msix.ui.error(code, message?)` | none | alpha |
| `msix.ui.emit{name, to?, character_id?, data?, ui?}` | `ui.events` | alpha |

### msix.looks

The character creator's people and the look each session saved, so the server accepts a player's reported model only when it is that player's own saved look. Used by the SixM Online character creator (online.creator); most resources never need it. [Reference](../reference/msix.looks.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.looks.people{models}` | `sixm.looks` | alpha |
| `msix.looks.expect{session, model}` | `sixm.looks` | alpha |

### msix.online

The realm a server declares (official or community), the installed resources and their permissions for a policy check, and where a character enters the world (a home). [Reference](../reference/msix.online.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.online.realm()` | none | alpha |
| `msix.online.resources()` | `sixm.online.policy` | alpha |
| `msix.online.set_spawn{character_id, x, y, z, heading}` | `sixm.online.spawn` | alpha |
| `msix.online.clear_spawn{character_id}` | `sixm.online.spawn` | alpha |

### msix.menu

The F8 menu (SixM Menu) for one player: open or closed, extra roles, single features on or off, on top of the server's `[menu]` table. [Guide](menu-policy.md), [reference](../reference/msix.menu.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.menu.get_policy(session)` | `sixm.menu.read` | alpha (0.2.43) |
| `msix.menu.set_policy(session, policy?)` | `sixm.menu.manage` | alpha (0.2.43) |

### msix.combat

A shared wanted level a resource gives (a robbery alarm). [Reference](../reference/msix.combat.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.combat.raise_wanted{session, level, label?}` | `sixm.wanted` | alpha (0.2.43) |

### msix.npcs

The NPCs of `[[population.sites]]` places, the same for every player. Needs `[population] enabled = true`. [Guide](shared-world.md), [reference](../reference/msix.npcs.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.npcs.sites()` | `sixm.npcs` | experimental (0.2.43) |
| `msix.npcs.list{site?}` | `sixm.npcs` | experimental (0.2.43) |
| `msix.npcs.set_state{entity, state}` | `sixm.npcs` | experimental (0.2.43) |
| `msix.npcs.spawn{site, model, outfit?, x, y, z, heading?, behaviour?}` | `sixm.npcs` | experimental (0.2.43) |
| `msix.npcs.remove{entity}` | `sixm.npcs` | experimental (0.2.43) |
| `msix.npcs.near{session, radius}` | `sixm.npcs` | experimental (0.2.46) |
| `msix.npcs.street_car{session}` | `sixm.npcs` | experimental (0.2.46) |
| `msix.npcs.take_car{session, entity}` | `sixm.npcs` | experimental (0.2.46) |

### msix.interact

Press-E prompts and what people do when spoken to. [Guide](press-e.md), [reference](../reference/msix.interact.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.interact.show{session, id, options, title?, entity? \| player? \| x, y, z \| models?, radius?, height?, vehicle?}` | `sixm.interact` | experimental (0.2.46) |
| `msix.interact.hide{session, id?}` | `sixm.interact` | experimental (0.2.46) |
| `msix.interact.supported{session}` | `sixm.interact` | experimental (0.2.46) |
| `msix.interact.react{session, entity, kind}` | `sixm.interact` | experimental (0.2.46) |
| `msix.powers.grant{session, powers, look?, flight_mps?, jump_m?}` | `sixm.powers` | experimental (0.2.47) |
| `msix.powers.revoke{session, powers?}` | `sixm.powers` | experimental (0.2.47) |
| `msix.powers.get{session}` | `sixm.powers` | experimental (0.2.47) |
| `msix.powers.supported{session}` | `sixm.powers` | experimental (0.2.47) |
| `msix.powers.enabled()` | `sixm.powers` | experimental (0.2.47) |
| `msix.hoverbike.enabled()` | `sixm.hoverbike` | experimental (0.2.47) |
| `msix.hoverbike.spawn{character_id, location, idle_despawn_s?, replace?, generation?, bound?}` | `sixm.hoverbike` | experimental (0.2.47) |
| `msix.hoverbike.status{session}` | `sixm.hoverbike` | experimental (0.2.47) |
| `msix.hoverbike.refill{session, rockets?, flares?}` | `sixm.hoverbike` | experimental (0.2.47) |
| `msix.arena.open{id, origin, kill_z?, time?, weather?, rules?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.close{arena}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.rules{arena, damage?, fall_damage?, shove?, cars_burn?, kill_z?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.build{arena, pieces, replace?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.set{arena, ids?, all?, state?, colour?, in_ms?, at_ms?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.move{arena, ids?, all?, motion, in_ms?, at_ms?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.marks{arena, marks, to?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.unmark{arena, ids?, all?, to?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.enter{arena, session, at, team?, colour?, frozen?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.place{arena, session, at, frozen_ms?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.freeze{arena, session?, on}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.leave{session}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.loadout{arena, session?, weapons, armour?, health?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.car{arena, session, model, at, colour?, locked?, strong?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.uncar{arena, session?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.push{arena, session, by, ragdoll_ms?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.pace{arena, session, factor}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.spectate{arena, session, on}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.trail{arena, session, on, colour?, length_m?, height_m?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.hud{arena, session?, top?, clock?, board?, goal?, banner?, toast?, count?, keys?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.state{arena}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.ai_add{arena, name, look?}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.ai_remove{session}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.ai_do{arena, orders}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.supported{session}` | `sixm.arena` | experimental (0.2.48) |
| `msix.arena.here{session}` | `sixm.arena` | experimental (0.2.48) |
**experimental functions** may change or go in any release until they have been checked in game.

### msix.characters

Characters of this server: attributes, outfits and data each resource keeps per character. [Reference](../reference/msix.characters.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.characters.get{character_id}` | `characters.read` | alpha |
| `msix.characters.list{account_id, include_retired?}` | `characters.read` | alpha |
| `msix.characters.create{account_id, name, appearance, metadata?}` | `characters.manage` | alpha |
| `msix.characters.attributes{character_id}` | `characters.read` | alpha |
| `msix.characters.set_attribute{character_id, name, value}` | `characters.manage` | alpha |
| `msix.characters.add_attribute{character_id, name, delta}` | `characters.manage` | alpha |
| `msix.characters.outfits.save{character_id, name, outfit}` | `characters.manage` | alpha |
| `msix.characters.outfits.list{character_id}` | `characters.read` | alpha |
| `msix.characters.outfits.apply{character_id, name}` | `characters.manage` | alpha |
| `msix.characters.outfits.delete{character_id, name}` | `characters.manage` | alpha |
| `msix.characters.data.get{character_id, key}` | `characters.data` | alpha |
| `msix.characters.data.set{character_id, key, value}` | `characters.data` | alpha |
| `msix.characters.data.delete{character_id, key}` | `characters.data` | alpha |
| `msix.characters.data.keys{character_id}` | `characters.data` | alpha |

### msix.economy

Cash and bank accounts, transfers and a ledger. Amounts are whole numbers of cents. Every value-moving call takes a request_key so a retry never pays twice. [Reference](../reference/msix.economy.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.economy.balance{character_id?, owner?, currency, kind?}` | `economy.read` | alpha |
| `msix.economy.accounts{character_id?, owner?}` | `economy.read` | alpha |
| `msix.economy.ledger{account_id, limit?}` | `economy.read` | alpha |
| `msix.economy.transfer{from_character, from_kind?, to_character?, to_owner?, to_kind?, currency, amount, reason?, request_key?}` | `economy.transfer` | alpha |
| `msix.economy.deposit{character_id, currency, amount, request_key?}` | `economy.transfer` | alpha |
| `msix.economy.withdraw{character_id, currency, amount, request_key?}` | `economy.transfer` | alpha |
| `msix.economy.grant{character_id?, owner?, currency, amount, kind?, reason?, request_key?}` | `economy.admin` | alpha |
| `msix.economy.take{character_id?, owner?, currency, amount, kind?, reason?, request_key?}` | `economy.admin` | alpha |
| `msix.economy.currencies()` | `economy.read` | alpha |

### msix.inventory

Containers (a character's pockets, a property's storage) with slots, weights and item metadata. [Reference](../reference/msix.inventory.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.inventory.definitions()` | `inventory.read` | alpha |
| `msix.inventory.container{character_id?, owner?, kind?}` | `inventory.read` | alpha |
| `msix.inventory.items{container_id}` | `inventory.read` | alpha |
| `msix.inventory.add{container_id?, character_id?, owner?, kind?, def_id, quantity, metadata?, request_key?}` | `inventory.admin` | alpha |
| `msix.inventory.remove{item_id, quantity}` | `inventory.manage` | alpha |
| `msix.inventory.move{character_id, item_id, to_container, quantity}` | `inventory.manage` | alpha |
| `msix.inventory.equip{character_id, item_id}` | `inventory.manage` | alpha |
| `msix.inventory.unequip{character_id, slot}` | `inventory.manage` | alpha |
| `msix.inventory.define_item{id, label?, stackable?, max_stack?, weight?, equip_slot?, metadata?}` | `gameplay.define` | alpha |

### msix.shops

Shops with listings and stock. A purchase is one transaction: payment, stock and items together, or nothing. [Reference](../reference/msix.shops.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.shops.get{shop_id}` | `shops.buy` | alpha |
| `msix.shops.purchase{character_id, shop_id, def_id, quantity?, payment?, request_key?}` | `shops.buy` | alpha |
| `msix.shops.define{id, name?, currency, revenue_owner?, listings}` | `gameplay.define` | alpha |

### msix.property

Buy, sell and rent properties, and decide who may enter them. [Reference](../reference/msix.property.md).

| Signature | Permission | Status |
|---|---|---|
| `msix.property.get{property_id}` | `property.read` | alpha |
| `msix.property.list{kind?, state?}` | `property.read` | alpha |
| `msix.property.of_character{character_id}` | `property.read` | alpha |
| `msix.property.access_level{character_id, property_id}` | `property.read` | alpha |
| `msix.property.can_enter{character_id, property_id}` | `property.read` | alpha |
| `msix.property.purchase{character_id, property_id, payment?, request_key?}` | `property.manage` | alpha |
| `msix.property.sell{character_id, property_id, request_key?}` | `property.manage` | alpha |
| `msix.property.rent{character_id, property_id, periods?, payment?, request_key?}` | `property.manage` | alpha |
| `msix.property.end_rental{character_id, property_id}` | `property.manage` | alpha |
| `msix.property.grant_access{character_id, property_id, target_id, level, expires_at?}` | `property.manage` | alpha |
| `msix.property.revoke_access{character_id, property_id, target_id}` | `property.manage` | alpha |
| `msix.property.storage{property_id}` | `property.manage` | alpha |
| `msix.property.define{id, kind, name?, currency, price?, rent_price?, rent_period_s?, resale_percent?, interior_id, instance_mode?, entry, exit, storage_slots?, metadata?}` | `gameplay.define` | alpha |


## Server status

Tools that show whether a server is up use the server's status query: `status.sh` and
`status.ps1` in the server folder print `up: <name>, 3/16 players, version 0.2.43, TCP port 30122`
(exit code 0) or `down: ...` (exit code 1), and `bin/sixm-client --host <address> --port <port>
--query 1 --tls-pin <pin>` sends the same query from another machine. Use these tools and their
output. The query's wire format, like the rest of the network protocol, is not a public interface
and may change in any release. See [Server configuration](../hosting/configuration.md#status).

## Compatibility policy

SixM is in public alpha and its version starts with `0.`. Until 1.0 the policy is:

**Not breaking** (any release): adding functions, namespaces, events, permissions or error codes;
adding optional arguments or fields; adding fields to results and event payloads; raising a limit;
changing the text of an error message after its code. Write resources that ignore fields they do
not know and match errors by code.

**Breaking:** removing or renaming a function, field, event, permission or error code; adding a
required argument; changing the type or meaning of an argument or result; refusing a value that was
accepted; lowering a limit; changing a guarantee on this page.

**tested functions, this page's guarantees, the manifest and the page bridge** change incompatibly
only in a minor release (`0.2.x` to `0.3.0`), or in a release whose
[upgrading guide](upgrading.md) says so under "For resource developers". Where possible the old
form keeps working, marked deprecated in the SDK and the reference, for at least one minor release
before it is removed.

**alpha functions** may change in any minor or patch release. Every change is listed in the
upgrading guide and in the SDK's "New in" notes.

**Security fixes** may break anything above in any release, with a note in the upgrading guide.

**Checking at runtime.** A resource that wants to run on older servers checks before it calls:
`msix.has_permission(name)` for a permission, `type(msix.<namespace>) == "table"` and
`type(msix.<namespace>.<function>) == "function"` for an API. Declare `[dependencies]` ranges for
the resources you call.

**From 1.0** the API follows semantic versioning: breaking changes only in a major version.

The SDK's `api/*.json` is the machine-readable form of this contract. The editor annotations
(`lua/sixm.lua`), the offline test kit and the [scripting reference](../reference/README.md) are
generated from it or checked against it.
