# Talking between resources

**Goal:** a `cookbook.levels` resource keeps experience and levels per character. Another
resource, `cookbook.levelup`, gives experience through its export and hears about level-ups
through its event.

**Shows:** `msix.exports.define`, `[dependencies]`, `msix.resources.call`, an export with
restricted callers, events between resources.

## The provider: cookbook.levels

```toml
# resource.toml
[resource]
id = "cookbook.levels"
version = "1.0.0"
name = "Levels (cookbook)"
scripts = ["main.lua"]
permissions = ["store"]

# gameplay.toml:
#   [grants]
#   "cookbook.levels" = ["store"]
```

```lua
-- main.lua
-- Experience and levels per character, for other resources to use through exports.
local PER_LEVEL = 1000

local function level(xp) return xp // PER_LEVEL + 1 end

msix.exports.define("add_xp", function(character_id, amount)
  -- Exports are called by other resources: check arguments as carefully as a command's.
  if type(character_id) ~= "string" then error("add_xp: character_id must be a string", 2) end
  if math.type(amount) ~= "integer" or amount < 1 or amount > 10000 then error("add_xp: amount is 1-10000", 2) end
  local xp = msix.store.incr("xp:" .. character_id, amount)        -- atomic
  if level(xp) > level(xp - amount) then
    msix.emit("cookbook.levels.level_up", {character_id = character_id, level = level(xp)})
  end
  return {xp = xp, level = level(xp)}
end)

msix.exports.define("level_of", function(character_id)
  local xp = msix.store.get("xp:" .. tostring(character_id)) or 0
  return {xp = xp, level = level(xp)}
end)

-- Only the resources named in allow may call it.
msix.exports.define("reset", function(character_id)
  return msix.store.delete("xp:" .. tostring(character_id))
end, {allow = {"cookbook.staff"}})
```

## The consumer: cookbook.levelup

```toml
# resource.toml
[resource]
id = "cookbook.levelup"
version = "1.0.0"
name = "Training (cookbook)"
scripts = ["main.lua"]
permissions = ["commands.register", "sessions.read", "store"]

[dependencies]                 # started first; the only resources whose exports this one may call
"cookbook.levels" = "^1.0"

# gameplay.toml:
#   [grants]
#   "cookbook.levelup" = ["commands.register", "sessions.read", "store"]
#   [player_commands]
#   allowed = [..., "train"]
```

```lua
-- main.lua
-- /train: 250 XP, once every 15 minutes, through cookbook.levels' add_xp export.
msix.commands.register("train", "train: practise and gain experience", function(args)
  local ok, character_id = pcall(msix.session.character, {session = args[1]})
  if not ok then return "Choose a character first." end
  -- A claim that expires: the key exists for 15 minutes after a training.
  if not msix.store.set("trained:" .. character_id, true, {if_absent = true, ttl_s = 900}) then
    return "You are tired. Train again later."
  end
  local r = msix.resources.call("cookbook.levels", "add_xp", character_id, 250)
  return string.format("+250 XP. Level %d (%d XP).", r.level, r.xp)
end)

-- Events need no dependency: any resource may listen.
msix.on("cookbook.levels.level_up", function(e)
  msix.log.info(e.character_id .. " reached level " .. e.level)
end)
```

## How it works

- **Exports answer.** `add_xp` returns the new level to the caller, synchronously.
- **Dependencies decide who may call.** `cookbook.levelup` declares `cookbook.levels` in
  `[dependencies]`; without that, `msix.resources.call` refuses. The server also starts
  `cookbook.levels` first.
- **Events announce.** `cookbook.levels.level_up` reaches every listener, without a dependency.
  Any resource can react to a level-up: a reward, a message, a badge on a page.
- **Check arguments.** Exports are called by other people's code. `add_xp` refuses bad types and
  amounts with a clear error that propagates to the caller.
- **`allow`** limits `reset` to `cookbook.staff`, even if other resources depend on `cookbook.levels`.

## Use it

1. Copy both folders, [`cookbook.levels`](resources/cookbook.levels/) and
   [`cookbook.levelup`](resources/cookbook.levelup/), into `resources/`.
2. Grant both from their `resource.toml`, and add `train` to `[player_commands] allowed`.
3. Restart the server.

Run the tests of each: `sixm-server --test-resource cookbook/resources/cookbook.levels` and
`.../cookbook.levelup`.

## Test them

The provider is tested through its exports and its events:

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.levels
test("experience adds up and a new level raises an event", function(s)
  test.eq(s:export("add_xp", "c1", 600), {xp = 600, level = 1})
  test.eq(#s.emitted, 0)
  test.eq(s:export("add_xp", "c1", 600), {xp = 1200, level = 2})
  test.eq(s.emitted[1], {name = "cookbook.levels.level_up", payload = {character_id = "c1", level = 2}})
  test.eq(s:export("level_of", "c1"), {xp = 1200, level = 2})
  test.eq(s:export("level_of", "c2"), {xp = 0, level = 1})
end)

test("bad arguments are refused", function(s)
  test.fails(function() s:export("add_xp", "c1", 0) end, "amount is 1-10000")
  test.fails(function() s:export("add_xp", 42, 10) end, "character_id must be a string")
end)
```

The consumer gets a stand-in for its dependency:

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.levelup
local function server(s)
  local calls = {}
  s:stub("session.character", function(q) if q.session == "s1" then return "c1" end error("no-character: choosing", 0) end, "sessions.read")
  s:dependency("cookbook.levels", {exports = {
    add_xp = function(character_id, amount)
      calls[#calls + 1] = {character_id, amount}
      return {xp = 250 * #calls, level = 1}
    end,
  }})
  return calls
end

test("training calls the export once per 15 minutes", function(s)
  local calls = server(s)
  test.eq(s:command("train", {"s1"}), "+250 XP. Level 1 (250 XP).")
  test.eq(calls[1], {"c1", 250})
  test.eq(s:command("train", {"s1"}), "You are tired. Train again later.")
  s:advance(15 * 60 * 1000)
  test.eq(s:command("train", {"s1"}), "+250 XP. Level 1 (500 XP).")
end)

test("level-ups from cookbook.levels are logged", function(s)
  server(s)
  s:emit("cookbook.levels.level_up", {character_id = "c1", level = 3})
  test.eq(s.logs[#s.logs].text, "c1 reached level 3")
end)
```

More: [Exports](../developers/exports.md), [Events](../developers/events.md).
