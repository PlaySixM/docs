# A race

**Goal:** `/sprint` starts a three-second countdown, then the player races to a finish point.
The time and each character's best are kept; `/sprint-best` shows them and the record.

**Shows:** authoritative positions with `msix.world.player_pose`, a timer that runs only during
races, `msix.time.now_ms` for durations, the store for records, page events.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.sprint"
version = "1.0.0"
name = "Sprint race (cookbook)"
scripts = ["main.lua"]
config = "config.toml"
permissions = ["commands.register", "sessions.read", "world.read", "store", "ui.events"]

# gameplay.toml:
#   [grants]
#   "cookbook.sprint" = ["commands.register", "sessions.read", "world.read", "store", "ui.events"]
#   [player_commands]
#   allowed = [..., "sprint", "sprint-best"]
```

```toml
# config.toml
radius_m = 10           # how close to the finish counts as arrived
time_limit_s = 300
check_ms = 250          # how often positions are checked while someone races

[finish]                # replace with a place on your map
x = 120.0
y = -340.0
z = 12.0
```

```lua
-- main.lua
-- /sprint: a 3 second countdown, then get to the finish. Best times are kept per character.
local cfg = msix.config
local finish = cfg.finish
local radius = cfg.radius_m or 10
local limit_ms = (cfg.time_limit_s or 300) * 1000

local runners = {}   -- session -> {character_id, name, go_at}
local ticker = nil   -- one timer, only while somebody races

local function tell(session, name, data)
  pcall(msix.ui.emit, {to = session, name = "cookbook.sprint." .. name, data = data})
end

local function arrived(pose)
  local dx, dy, dz = pose.x - finish.x, pose.y - finish.y, pose.z - finish.z
  return dx * dx + dy * dy + dz * dz <= radius * radius
end

local function finished(session, r, ms)
  runners[session] = nil
  local key = "best:" .. r.character_id
  local best = msix.store.get(key)
  if not best or ms < best then best = ms; msix.store.set(key, ms) end
  local record = msix.store.get("record")
  if not record or ms < record.ms then msix.store.set("record", {name = r.name, ms = ms}) end
  tell(session, "finished", {ms = ms, best = best})
end

local function check()
  local now = msix.time.now_ms()
  for session, r in pairs(runners) do
    if now >= r.go_at then
      if now - r.go_at > limit_ms then
        runners[session] = nil
        tell(session, "timeout", {})
      else
        local pose = msix.world.player_pose({session = session})   -- the server's position, not the client's word
        if pose and arrived(pose) then finished(session, r, now - r.go_at) end
      end
    end
  end
  if next(runners) == nil then msix.timer.cancel(ticker); ticker = nil end
end

msix.commands.register("sprint", "sprint: race to the finish", function(args, invoker)
  local session = args[1]
  if runners[session] then return "You are already racing." end
  local ok, character_id = pcall(msix.session.character, {session = session})
  if not ok then return "Choose a character first." end
  runners[session] = {character_id = character_id, name = invoker.name, go_at = msix.time.now_ms() + 3000}
  tell(session, "countdown", {seconds = 3, x = finish.x, y = finish.y, z = finish.z})
  if not ticker then ticker = msix.timer.every(cfg.check_ms or 250, check) end
  return "3... 2... 1... Get to the finish!"
end)

msix.commands.register("sprint-best", "sprint-best: your best time and the record", function(args)
  local ok, character_id = pcall(msix.session.character, {session = args[1]})
  local best = ok and msix.store.get("best:" .. character_id)
  local record = msix.store.get("record")
  return string.format("Your best: %s. Record: %s.",
    best and string.format("%.2f s", best / 1000) or "none",
    record and string.format("%.2f s by %s", record.ms / 1000, record.name) or "none")
end)

msix.on("session.character_deactivated", function(e) runners[e.session] = nil end)
```

## How it works

- **The server's position.** `msix.world.player_pose` is where the server knows the player is.
  The player's game cannot claim to be at the finish.
- **Checks only while racing.** The timer starts with the first runner and cancels itself when
  nobody races.
- **A check interval is a distance.** At 250 ms, a car at 60 m/s moves 15 m between checks, so
  keep `radius_m` large enough for the fastest vehicle, or check more often.
- **Durations from `msix.time.now_ms`.** Records are stored as milliseconds, never as clock
  readings.

## Use it

1. Copy [`cookbook.sprint`](resources/cookbook.sprint/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`, and `sprint`, `sprint-best` to `[player_commands] allowed`.
3. Restart the server (grants are read at start).

Set `[finish]` in `config.toml` (or `[resource_config."cookbook.sprint"]` in `gameplay.toml`) to a place on your map.

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.sprint`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.sprint
local function server(s)
  local pos = {}
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:stub("session.character", function(q) if q.session == "s1" then return "c1" end error("no-character: choosing", 0) end, "sessions.read")
  s:stub("world.player_pose", function(q) return pos[q.session] end, "world.read")
  return pos
end
local ada = {name = "Ada", console = false}

test("the time runs from the end of the countdown to the finish", function(s)
  local pos = server(s)
  s:command("sprint", {"s1"}, ada)
  pos.s1 = {x = 120, y = -340, z = 12}            -- at the finish during the countdown: does not count
  s:advance(2000)
  test.eq(#s:messages({name = "cookbook.sprint.finished"}), 0)
  pos.s1 = {x = 0, y = 0, z = 0}
  s:advance(1000 + 41000)                         -- go, then 41 s of racing
  pos.s1 = {x = 125, y = -340, z = 12}            -- 5 m from the finish
  s:advance(250)
  local done = s:messages({name = "cookbook.sprint.finished", to = "s1"})
  test.eq(#done, 1)
  test.eq(done[1].data.ms, 41250)
  test.eq(s:store_get("record"), {name = "Ada", ms = 41250})
  test.eq(s:command("sprint-best", {"s1"}, ada), "Your best: 41.25 s. Record: 41.25 s by Ada.")
end)

test("a slower run keeps the best time", function(s)
  local pos = server(s)
  s:store_set("best:c1", 30000)
  s:command("sprint", {"s1"}, ada)
  s:advance(3000 + 50000)
  pos.s1 = {x = 120, y = -340, z = 12}
  s:advance(250)
  test.eq(s:messages({name = "cookbook.sprint.finished"})[1].data.best, 30000)
  test.eq(s:store_get("best:c1"), 30000)
end)

test("the race times out and leaving abandons it", function(s)
  server(s)
  s:command("sprint", {"s1"}, ada)
  s:advance(3000 + 300250)
  test.eq(#s:messages({name = "cookbook.sprint.timeout"}), 1)
  s:command("sprint", {"s1"}, ada)
  s:emit("session.character_deactivated", {session = "s1", character_id = "c1", reason = "disconnect"})
  test.eq(s:command("sprint", {"s1"}, ada), "3... 2... 1... Get to the finish!")
end)
```

## Variations

- Checkpoints: a list of points and an index per runner, as in
  [example.race](../developers/examples.md#examplerace).
- A leaderboard: keep the top 10 in one stored table.

More: [`msix.world`](../reference/msix.world.md).
