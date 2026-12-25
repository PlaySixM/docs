# Events

Events tell resources that something happened: a character started playing, money moved, another
resource finished a race. A resource listens with `msix.on` and announces its own events with
`msix.emit`. SixM 0.2.41.

```lua
local id = msix.on("session.character_activated", function(payload, info)
  -- payload: the event's table. info = {event = "session.character_activated", source = "host"}
  msix.log.info(payload.name .. " is playing")
end)

msix.emit("acme.taxi.ride_started", {ride = 12, driver = character_id})   -- to every listener
msix.off(id)                                                              -- stop listening
```

## How delivery works

- **Queued.** `msix.emit` returns at once. The event is delivered after the current call
  (command, timer, handler) returns, to every resource listening, the emitting one included.
- **In order.** Events are delivered in the order they were emitted. Handlers cannot recurse into
  each other.
- **Copied.** Each listener gets its own copy of the payload: plain data only.
- **Isolated.** An error in one handler is logged and counted against that resource. Other
  listeners still run.
- **Bounded.** 256 listeners per resource; queued events are capped at 8 MiB per resource and
  64 MiB in total. `msix.emit` raises when the queue is full.

Listening and emitting need no permission: every resource has `events.listen` and `events.emit`.

## Names

1 to 64 of lower-case letters, digits, `_`, `-`, `.` and `:`, starting with a letter. Start your
events with your resource id (`acme.taxi.ride_started`) so they never clash.

Names that start with `resource.`, `player.`, `server.`, `session.`, `host.` or `gameplay.` come
only from the server. `msix.emit` refuses them, so no resource can fake a login or a payment.

## Server events

| Event | Payload | When |
|---|---|---|
| `session.authenticated` | `session`, `account_id`, `display_name`, `characters` | A player connected |
| `session.character_activated` | `session`, `account_id`, `character_id`, `name`, `resumed` | A character starts playing. `resumed = true` after a short disconnection |
| `session.character_deactivated` | `session`, `character_id`, `reason` | It stops: switch, disconnect, kick, server stop |
| `session.suspended` | `session`, `character_id`, `until` | The connection dropped; the character waits for a reconnection |
| `session.closed` | `session`, `account_id`, `reason` | The session ended |
| `session.save` | `session`, `character_id` | Autosave, and before deactivation: write what you keep in memory |
| `interact.used` | `session`, `id`, `option`, `resource` | A player pressed the key of a [prompt](press-e.md) (0.2.46). Keep only `info.source == "host"` and your own `resource` |
| `powers.changed`, `powers.hit` | `session`, `power`, ... | A player took off, landed or hit something with a [superpower](powers.md) (0.2.47) |
| `hoverbike.fired`, `hoverbike.hit` | `session`, `entity`, ... | A [hoverbike](hoverbike.md) rocket was fired or hit something (0.2.47) |
| `resource.started`, `resource.stopped` | `id` | Any resource started or stopped |
| `resource.stop` | `id` | Only to the stopping resource, before it unloads |

The gameplay services raise `gameplay.*` events: damage, deaths and respawns, world time and
weather, vehicles, instances. [Server events](../reference/events.md) lists all of them with their
fields.

## Patterns

**State per player.** Create it when the character starts, drop it when it stops. Handle both
`session.character_deactivated` and `session.closed`, so nothing leaks:

```lua
local shifts = {}   -- session -> shift

msix.on("session.character_activated", function(e)
  shifts[e.session] = {character_id = e.character_id, started = msix.time.now_ms()}
end)
local function forget(e) shifts[e.session] = nil end
msix.on("session.character_deactivated", forget)
msix.on("session.closed", forget)
```

**Saving.** Keep hot data in Lua tables and write it to the [store](store.md) on `session.save`
and when the character stops, not on every change.

**Announcing.** Emit an event when your resource changes something others may care about, and
document its payload in your README. Listeners need no dependency on you:

```lua
-- in acme.jobs
msix.emit("acme.jobs.duty", {character_id = id, job = "taxi", on_duty = true})

-- in any other resource
msix.on("acme.jobs.duty", function(e) ... end)
```

**Events or exports?** An event tells everyone that something happened and returns nothing. An
[export](exports.md) asks one resource for an answer. Use an event when you don't need a reply.

## Players and pages

Events between resources stay on the server. To reach players:

| To | Use |
|---|---|
| Send a line of text to a player | `msix.players.notify{session, text}` |
| Send an event to a player's open pages | `msix.ui.emit{to = session, name, data}`: [UI pages](ui-pages.md#4-sending-events) |
| Reply to a command | The command handler's return value |

Players reach your resource through [commands](commands-and-permissions.md) and
[page methods](ui-pages.md). There is no event a game client can send to a resource directly.

## Testing

The test kit delivers server events with `s:emit` and records what the resource emitted in
`s.emitted`:

```lua
test("a shift ends when the character leaves", function(s)
  s:emit("session.character_deactivated", {session = "s1", character_id = "c1", reason = "disconnect"})
  test.eq(s.emitted[1].name, "acme.jobs.duty")
end)
```

See [Testing](testing.md) and the [`msix` reference page](../reference/msix.md).
