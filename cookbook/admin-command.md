# An admin command

**Goal:** `givecash <character id> <dollars>` lets admins and owners put money in a character's
bank, from the chat or the console. Every grant is logged.

**Shows:** operator roles with `msix.players.status`, console and player use of one command,
a request key from a counter, an audit line.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.givecash"
version = "1.0.0"
name = "Staff cash grants (cookbook)"
scripts = ["main.lua"]
config = "config.toml"
permissions = ["commands.register", "sixm.players.status", "economy.admin", "store"]

# gameplay.toml:
#   [grants]
#   "cookbook.givecash" = ["commands.register", "sixm.players.status", "economy.admin", "store"]
#   [player_commands]
#   allowed = [..., "givecash"]
```

```toml
# config.toml
staff_roles = ["owner", "admin"]   # operator roles that may use /givecash
currency = "USD"
max_dollars = 1000                  # per grant
```

```lua
-- main.lua
-- givecash <character id> <dollars>: staff create money in a character's bank. Every grant is logged.
local cfg = msix.config
local staff = {}
for _, role in ipairs(cfg.staff_roles or {"owner", "admin"}) do staff[role] = true end
local MAX = cfg.max_dollars or 1000

local function staff_role(session)
  local ok, status = pcall(msix.players.status, {session = session})
  if ok and status and staff[status.role or ""] then return status.role end
end

msix.commands.register("givecash", "givecash <character id> <dollars>: staff only", function(args, invoker)
  local first, who = 1, "console"
  if not invoker.console then
    local role = staff_role(args[1])          -- the caller's own session, inserted by the server
    if not role then return "Staff only." end
    first, who = 2, invoker.name .. " (" .. role .. ")"
  end
  local target, dollars = args[first], math.tointeger(tonumber(args[first + 1] or ""))
  if not target or not dollars or dollars < 1 or dollars > MAX then
    return "Usage: givecash <character id> <whole dollars, 1-" .. MAX .. ">"
  end
  -- A counter in the store makes every grant's request key unique, also across restarts.
  local n = msix.store.incr("grant_seq")
  local ok, err = pcall(msix.economy.grant, {character_id = target, currency = cfg.currency or "USD",
    amount = dollars * 100, kind = "bank", reason = "staff grant", request_key = "staff-grant:" .. n})
  if not ok then return "Refused: " .. tostring(err) end
  msix.log.warn(string.format("staff grant #%d: %s gave $%d to %s", n, who, dollars, target))
  return string.format("Gave $%d to %s.", dollars, target)
end)
```

## How it works

- **Who may.** `msix.players.status` returns the caller's operator role. Only the roles in
  `staff_roles` pass. A moderator or a player gets "Staff only."
- **Console and chat.** From the console, `invoker.console` is `true` and the arguments start at
  `args[1]`. From the chat, the server puts the caller's session first.
- **Unique request keys.** `msix.store.incr("grant_seq")` gives every grant its own number, kept
  across restarts, so a retry never pays twice and two grants never collide.
- **An audit line.** `msix.log.warn` writes who gave what to whom into the server log.
- **Limits.** Whole dollars, 1 to `max_dollars`. Mistyped amounts get the usage line instead of a
  surprise.

## Use it

1. Copy [`cookbook.givecash`](resources/cookbook.givecash/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`, and `givecash` to `[player_commands] allowed`.
3. Restart the server (grants are read at start).

The console form is `script givecash <character id> <dollars>`.

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.givecash`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.givecash
local function server(s, roles)
  local grants = {}
  s:stub("players.status", function(q) return {role = roles[q.session]} end, "sixm.players.status")
  s:stub("economy.grant", function(g) grants[#grants + 1] = g; return {transaction_id = "t", replayed = false} end, "economy.admin")
  return grants
end

test("an admin gives cash and the grant is logged", function(s)
  local grants = server(s, {s1 = "admin"})
  test.eq(s:command("givecash", {"s1", "c7", "250"}, {name = "Ada", console = false}), "Gave $250 to c7.")
  test.eq(grants[1].amount, 25000)
  test.eq(grants[1].character_id, "c7")
  test.ok(s.logs[#s.logs].text:find("Ada (admin) gave $250 to c7", 1, true))
end)

test("players and moderators are refused", function(s)
  local grants = server(s, {s2 = "moderator"})
  test.eq(s:command("givecash", {"s1", "c7", "250"}, {name = "Bo", console = false}), "Staff only.")
  test.eq(s:command("givecash", {"s2", "c7", "250"}, {name = "Cy", console = false}), "Staff only.")
  test.eq(#grants, 0)
end)

test("the console may grant; amounts are checked; keys never repeat", function(s)
  local grants = server(s, {})
  test.eq(s:command("givecash", {"c7", "5000"}), "Usage: givecash <character id> <whole dollars, 1-1000>")
  test.eq(s:command("givecash", {"c7", "12.5"}), "Usage: givecash <character id> <whole dollars, 1-1000>")
  s:command("givecash", {"c7", "10"})
  s:command("givecash", {"c7", "10"})
  test.ok(grants[1].request_key ~= grants[2].request_key)
end)
```

## Variations

- Check a custom permission instead of roles: `msix.players.allowed{session, permission =
  "cookbook.money.grant"}` and a `[[roles]]` entry ([A /command with a permission](command-with-permission.md)).
- Find the character by name: the roleplay base's `roleplay.core` export `find_player(query)`
  ([Roleplay](../developers/roleplay.md#build-on-it)).

More: [Operators](../hosting/operators.md), [`msix.players`](../reference/msix.players.md).
