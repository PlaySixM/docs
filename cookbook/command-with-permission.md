# A /command with a permission

**Goal:** `/dispatch <text>` sends a line to everyone playing, but only players with the
`cookbook.dispatch.send` permission may use it. The console may always use it.

**Shows:** player commands, the session the server inserts, custom roles, `msix.players.allowed`.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.dispatch"
version = "1.0.0"
name = "Dispatch (cookbook)"
scripts = ["main.lua"]
permissions = ["commands.register", "sessions.read", "sixm.players.permissions", "players.notify"]

# gameplay.toml:
#   [grants]
#   "cookbook.dispatch" = ["commands.register", "sessions.read", "sixm.players.permissions", "players.notify"]
#   [player_commands]
#   allowed = [..., "dispatch"]
```

```lua
-- main.lua
-- /dispatch <text>: players whose roles hold cookbook.dispatch.send send a line to everyone playing.
local PERMISSION = "cookbook.dispatch.send"

msix.commands.register("dispatch", "dispatch <text>: send a dispatch to everyone", function(args, invoker)
  local first = 1
  if not invoker.console then
    -- A player command: the server put the caller's own session first. It cannot be faked.
    if not msix.players.allowed({session = args[1], permission = PERMISSION}) then
      return "You are not a dispatcher."
    end
    first = 2
  end
  local text = table.concat(args, " ", first)
  if text == "" then return "Usage: /dispatch <text>" end
  local sent = 0
  for _, s in ipairs(msix.session.list()) do
    if s.state == "active" then
      msix.players.notify({session = s.session, text = "[Dispatch] " .. text:sub(1, 200)})
      sent = sent + 1
    end
  end
  msix.log.info(invoker.name .. " sent a dispatch to " .. sent .. " players")
  return "Sent to " .. sent .. " players."
end)
```

## How it works

- For a player, `args[1]` is the caller's own session. The server puts it there, so a player can
  never run the command as someone else. For the console, `invoker.console` is `true` and there
  is no session.
- `msix.players.allowed` checks the permission against the player's roles: operator roles and
  custom roles. It returns `false` for an unknown session.
- The reply is the handler's return value. Only the caller sees it.

## Give someone the permission

Define a role in `server.toml` and assign it:

```toml
[[roles]]
name = "dispatcher"
permissions = ["cookbook.dispatch.send"]

[access.assignments]
"sixm:sxm_0123456789" = ["dispatcher"]
```

## Use it

1. Copy [`cookbook.dispatch`](resources/cookbook.dispatch/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`, and `dispatch` to `[player_commands] allowed`.
3. Restart the server (grants are read at start).

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.dispatch`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.dispatch
local function server(s, holders)
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:player({session = "s2", name = "Bo", character_id = "c2"})
  s:stub("session.list", function()
    return {{session = "s1", state = "active"}, {session = "s2", state = "active"}, {session = "s3", state = "authenticated"}}
  end, "sessions.read")
  s:stub("players.allowed", function(q) return holders[q.session] == q.permission end, "sixm.players.permissions")
end
local ada = {name = "Ada", console = false}

test("a dispatcher reaches everyone playing", function(s)
  server(s, {s1 = "cookbook.dispatch.send"})
  test.eq(s:command("dispatch", {"s1", "Fire", "at", "the", "docks"}, ada), "Sent to 2 players.")
  local sent = s:messages({kind = "notify"})
  test.eq(#sent, 2)
  test.eq(sent[1].text, "[Dispatch] Fire at the docks")
end)

test("a player without the permission is refused", function(s)
  server(s, {})
  test.eq(s:command("dispatch", {"s1", "hello"}, ada), "You are not a dispatcher.")
  test.eq(#s:messages(), 0)
end)

test("the console needs no permission and no session", function(s)
  server(s, {})
  test.eq(s:command("dispatch", {"Server", "restart", "soon"}), "Sent to 2 players.")
  test.eq(s:command("dispatch", {}), "Usage: /dispatch <text>")
end)
```

## Variations

- Use an operator permission instead of a custom one: `sixm.moderate` is held by moderators,
  admins and owners ([Operator roles](../reference/operator-roles.md)).
- Send to one job only: keep a set of sessions per job and loop over that set.

More: [Commands and permissions](../developers/commands-and-permissions.md).
