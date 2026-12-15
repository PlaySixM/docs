# A welcome message

**Goal:** greet a character when they start playing: a full welcome the first time, a short one
after that, and nothing after a short disconnection.

**Shows:** `session.character_activated` and its `resumed` flag, a first-visit check with
`if_absent`, `msix.players.notify`.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.welcome"
version = "1.0.0"
name = "Welcome message (cookbook)"
scripts = ["main.lua"]
permissions = ["players.notify", "store"]

# gameplay.toml:
#   [grants]
#   "cookbook.welcome" = ["players.notify", "store"]
```

```lua
-- main.lua
-- Greets characters as they start playing: a welcome the first time, a welcome back after that.
msix.on("session.character_activated", function(e)
  if e.resumed then return end   -- back after a short disconnection: no greeting
  -- if_absent makes the first visit a single atomic check: true only for the first write.
  local first = msix.store.set("first_seen:" .. e.character_id, os.time(), {if_absent = true})
  local text = first and ("Welcome to the city, " .. e.name .. "! Type /help to see the commands.")
                      or ("Welcome back, " .. e.name .. ".")
  pcall(msix.players.notify, {session = e.session, text = text})   -- the player may have left already
end)
```

## How it works

- **The event.** `session.character_activated` carries `session`, `account_id`, `character_id`,
  `name` and `resumed`. `resumed` is `true` when the player came back within the reconnection
  grace period: they never really left.
- **First visit in one call.** `set` with `if_absent = true` writes only if the key does not exist
  and says whether it wrote. No read-then-write race, one store call.
- **The player may already be gone** when the event is handled, so the notify is wrapped in `pcall`.

## Use it

1. Copy [`cookbook.welcome`](resources/cookbook.welcome/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`.
3. Restart the server (grants are read at start).

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.welcome`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.welcome
local function join(s, resumed)
  s:emit("session.character_activated", {session = "s1", account_id = "a1", character_id = "c1", name = "Ada", resumed = resumed})
end

test("a welcome the first time, a welcome back after", function(s)
  join(s, false)
  join(s, false)
  local sent = s:messages({kind = "notify", to = "s1"})
  test.eq(sent[1].text, "Welcome to the city, Ada! Type /help to see the commands.")
  test.eq(sent[2].text, "Welcome back, Ada.")
end)

test("a resumed session is not greeted", function(s)
  join(s, true)
  test.eq(#s:messages(), 0)
end)
```

More: [Events](../developers/events.md), [Server events](../reference/events.md).
