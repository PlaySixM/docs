# A spam limit

**Goal:** `/ad <text>` sends an advert to everyone playing, at most three an hour per account.

**Shows:** `msix.store.incr` with `ttl_s` as a rate limiter, limiting per account rather than
per character.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.ads"
version = "1.0.0"
name = "Adverts with a limit (cookbook)"
scripts = ["main.lua"]
config = "config.toml"
permissions = ["commands.register", "sessions.read", "players.notify", "store"]

# gameplay.toml:
#   [grants]
#   "cookbook.ads" = ["commands.register", "sessions.read", "players.notify", "store"]
#   [player_commands]
#   allowed = [..., "ad"]
```

```toml
# config.toml
per_hour = 3            # adverts one account may post in an hour
```

```lua
-- main.lua
-- /ad <text>: an advert to everyone playing, at most per_hour adverts per account.
local PER_HOUR = msix.config.per_hour or 3

local function allowed(account_id)
  -- incr with ttl_s: the key appears at the first advert and disappears an hour later (a fixed window).
  return msix.store.incr("ads:" .. account_id, 1, {ttl_s = 3600}) <= PER_HOUR
end

msix.commands.register("ad", "ad <text>: an advert to everyone", function(args)
  local me = msix.session.get({session = args[1]})
  local text = table.concat(args, " ", 2)
  if text == "" then return "Usage: /ad <text>" end
  -- Per account, not per character: switching characters does not reset the limit.
  if not allowed(me.account_id) then return "You can post " .. PER_HOUR .. " adverts an hour." end
  for _, s in ipairs(msix.session.list()) do
    if s.state == "active" then
      pcall(msix.players.notify, {session = s.session, text = "[Ad] " .. me.display_name .. ": " .. text:sub(1, 150)})
    end
  end
  return "Advert posted."
end)
```

## How it works

- **A counter that expires.** `msix.store.incr(key, 1, {ttl_s = 3600})` creates the key with an
  hour to live at the first advert and counts up. After an hour the key is gone and the count
  starts again. The expiry is set only when the key is created, so this is a fixed window.
- **Atomic.** Two adverts at the same moment cannot both read "2" and both pass.
- **Per account.** `account_id` comes from the session. Switching characters does not reset it.
- **Survives restarts.** The counter is in the store, not in a Lua table.

Page methods use the same pattern: return `msix.ui.error("slow_down", "...")` when the count is
over the limit.

## Use it

1. Copy [`cookbook.ads`](resources/cookbook.ads/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`, and `ad` to `[player_commands] allowed`.
3. Restart the server (grants are read at start).

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.ads`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.ads
local function server(s)
  local sessions = {
    {session = "s1", account_id = "a1", display_name = "Ada", state = "active"},
    {session = "s2", account_id = "a2", display_name = "Bo", state = "active"},
  }
  s:stub("session.list", function() return sessions end, "sessions.read")
  s:stub("session.get", function(q)
    for _, x in ipairs(sessions) do if x.session == q.session then return x end end
    error("no-session: " .. q.session, 0)
  end, "sessions.read")
end

test("three adverts an hour per account", function(s)
  server(s)
  for _ = 1, 3 do test.eq(s:command("ad", {"s1", "Fresh", "fish"}), "Advert posted.") end
  test.eq(s:command("ad", {"s1", "More", "fish"}), "You can post 3 adverts an hour.")
  test.eq(s:command("ad", {"s2", "Cheap", "cars"}), "Advert posted.", "other players have their own limit")
  test.eq(#s:messages({kind = "notify", to = "s2"}), 4)
  test.eq(s:messages({kind = "notify", to = "s2"})[1].text, "[Ad] Ada: Fresh fish")
end)

test("the window resets after an hour", function(s)
  server(s)
  for _ = 1, 3 do s:command("ad", {"s1", "x"}) end
  s:advance(3600 * 1000)
  test.eq(s:command("ad", {"s1", "x"}), "Advert posted.")
end)
```

More: [The store](../developers/store.md#expiry).
