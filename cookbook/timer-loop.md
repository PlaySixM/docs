# A timer loop done right

**Goal:** warn players who have not moved for ten minutes. It must cost nothing while nobody plays,
and little while many do.

**Shows:** one timer for every player, starting and stopping it with the players, cleaning up on
leave, warning once.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.afk"
version = "1.0.0"
name = "Away warning (cookbook)"
scripts = ["main.lua"]
config = "config.toml"
permissions = ["world.read", "players.notify"]

# gameplay.toml:
#   [grants]
#   "cookbook.afk" = ["world.read", "players.notify"]
```

```toml
# config.toml
check_s = 15            # how often to look; long intervals are cheap
warn_after_s = 600      # warn after 10 minutes without moving
```

```lua
-- main.lua
-- Warns players who have not moved for warn_after_s. One timer for everyone, and only while someone plays.
local cfg = msix.config
local check_ms = (cfg.check_s or 15) * 1000
local warn_after_ms = (cfg.warn_after_s or 600) * 1000

local players = {}   -- session -> {x, y, z, still_since, warned}
local timer = nil

local function moved(seen, pose)
  return math.abs(seen.x - pose.x) + math.abs(seen.y - pose.y) + math.abs(seen.z - pose.z) > 1
end

local function check()
  local now = msix.time.now_ms()
  for session, seen in pairs(players) do
    local pose = msix.world.player_pose({session = session})
    if pose and moved(seen, pose) then
      seen.x, seen.y, seen.z, seen.still_since, seen.warned = pose.x, pose.y, pose.z, now, false
    elseif pose and not seen.warned and now - seen.still_since >= warn_after_ms then
      seen.warned = true    -- once, not every check
      pcall(msix.players.notify, {session = session, text = "You seem to be away. Move to stay active."})
    end
  end
end

msix.on("session.character_activated", function(e)
  players[e.session] = {x = 0, y = 0, z = 0, still_since = msix.time.now_ms(), warned = false}
  if not timer then timer = msix.timer.every(check_ms, check) end
end)

local function leave(e)
  players[e.session] = nil
  if timer and next(players) == nil then
    msix.timer.cancel(timer)   -- nobody left to watch: no work at all
    timer = nil
  end
end
msix.on("session.character_deactivated", leave)
msix.on("session.closed", leave)
```

## How it works

| Rule | Here |
|---|---|
| One timer for everyone | `players` is a table; one `msix.timer.every` walks it |
| Stop when idle | The last player to leave cancels the timer; the next one to join starts it |
| The longest interval that works | Every 15 seconds: a ten-minute warning does not need more |
| Bounded work per run | One position read per player, no store writes |
| Clean up | `session.character_deactivated` and `session.closed` remove the player |
| Act once | `warned` stops a warning every 15 seconds |

The FiveM habit would be a `while true do Wait(15000) ... end` thread per player. Here there is
no thread and nothing waits: the server calls `check` when it is due.

## Use it

1. Copy [`cookbook.afk`](resources/cookbook.afk/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`.
3. Restart the server (grants are read at start).

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.afk`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.afk
local function server(s)
  local pos, reads = {}, {n = 0}
  s:stub("world.player_pose", function(q) reads.n = reads.n + 1; return pos[q.session] end, "world.read")
  return pos, reads
end
local MIN = 60 * 1000

test("a player who stands still is warned once", function(s)
  local pos = server(s)
  s:emit("session.character_activated", {session = "s1", character_id = "c1", name = "Ada", resumed = false})
  pos.s1 = {x = 10, y = 20, z = 5}
  s:advance(9 * MIN)
  test.eq(#s:messages({kind = "notify"}), 0)
  s:advance(2 * MIN)
  test.eq(#s:messages({kind = "notify", to = "s1"}), 1)
  s:advance(30 * MIN)
  test.eq(#s:messages({kind = "notify"}), 1, "no repeated warnings")
end)

test("moving resets the clock", function(s)
  local pos = server(s)
  s:emit("session.character_activated", {session = "s1", character_id = "c1", name = "Ada", resumed = false})
  for i = 1, 8 do
    pos.s1 = {x = i * 10, y = 0, z = 0}
    s:advance(5 * MIN)
  end
  test.eq(#s:messages({kind = "notify"}), 0)
end)

test("the timer stops when the last player leaves", function(s)
  local pos, reads = server(s)
  s:emit("session.character_activated", {session = "s1", character_id = "c1", name = "Ada", resumed = false})
  s:advance(1 * MIN)
  local before = reads.n
  test.ok(before > 0)
  s:emit("session.closed", {session = "s1", account_id = "a1", reason = "quit"})
  s:advance(60 * MIN)
  test.eq(reads.n, before, "no checks while nobody plays")
end)
```

More: [Timers](../developers/timers.md), [Performance and limits](../developers/performance.md).
