# A job with pay

**Goal:** `/duty` puts a player on duty. On duty, they get a salary in their bank every ten
minutes. Leaving or `/duty` again stops it.

**Shows:** `msix.economy.grant` with a request key, one timer for every player, session events,
configuration.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.paycheck"
version = "1.0.0"
name = "Paycheck (cookbook)"
scripts = ["main.lua"]
config = "config.toml"
# economy.admin creates money: grant it only to resources you trust.
permissions = ["commands.register", "sessions.read", "economy.admin", "players.notify"]

# gameplay.toml:
#   [grants]
#   "cookbook.paycheck" = ["commands.register", "sessions.read", "economy.admin", "players.notify"]
#   [player_commands]
#   allowed = [..., "duty"]
```

```toml
# config.toml
currency = "USD"
salary = 25000      # cents per period: $250.00
period_s = 600      # paid every 10 minutes on duty
```

```lua
-- main.lua
-- /duty: go on or off duty. On duty, a salary every period_s, paid into the bank.
local cfg = msix.config
local currency = cfg.currency or "USD"
local salary = cfg.salary or 25000
local period_ms = (cfg.period_s or 600) * 1000

local on_duty = {}   -- session -> {character_id, since, started_at, periods}

local function pay(session, shift)
  shift.periods = shift.periods + 1
  -- One key per character, shift and period: a retried call never pays twice.
  local key = string.format("salary:%s:%d:%d", shift.character_id, shift.started_at, shift.periods)
  local ok, err = pcall(msix.economy.grant, {character_id = shift.character_id, currency = currency,
    amount = salary, kind = "bank", reason = "salary", request_key = key})
  if not ok then
    msix.log.warn("salary for " .. shift.character_id .. " failed: " .. tostring(err))
    return
  end
  msix.players.notify({session = session, text = string.format("Paycheck: $%d.%02d", salary // 100, salary % 100)})
end

msix.commands.register("duty", "duty: go on or off duty", function(args)
  local session = args[1]
  if on_duty[session] then
    local periods = on_duty[session].periods
    on_duty[session] = nil
    return string.format("Off duty after %d paychecks.", periods)
  end
  local ok, character_id = pcall(msix.session.character, {session = session})
  if not ok then return "Choose a character first." end
  -- since measures time (monotonic); started_at (wall clock) keeps request keys unique across restarts.
  on_duty[session] = {character_id = character_id, since = msix.time.now_ms(), started_at = os.time(), periods = 0}
  return "On duty. You are paid every " .. (period_ms // 60000) .. " minutes."
end)

-- One timer for everyone, every 10 s. Nothing to start or cancel per player.
msix.timer.every(10000, function()
  local now = msix.time.now_ms()
  for session, shift in pairs(on_duty) do
    if now - shift.since >= (shift.periods + 1) * period_ms then pay(session, shift) end
  end
end)

-- Leaving ends the shift.
msix.on("session.character_deactivated", function(e) on_duty[e.session] = nil end)
msix.on("session.closed", function(e) on_duty[e.session] = nil end)
```

## How it works

- **Request keys.** Every paycheck has its own `request_key`. If the same call is retried (a
  timeout, a restart in the middle), the economy service recognises the key and pays nothing more.
  The key holds the character, the wall-clock start of the shift and the period number, so it is
  unique even across server restarts. `msix.time.now_ms` restarts at 0 with the server, so it
  measures the shift but never goes into a key.
- **One timer.** A single `msix.timer.every` walks the players on duty. Nothing has to be started
  or cancelled per player.
- **Failures don't stop the shift.** A refused payment is logged and the next period tries again.
- **`economy.admin` creates money.** That is what a salary is, but it is also the most powerful
  permission a resource can ask for: the owner must trust the resource.

## Use it

1. Copy [`cookbook.paycheck`](resources/cookbook.paycheck/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`, and `duty` to `[player_commands] allowed`.
3. Restart the server (grants are read at start).

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.paycheck`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.paycheck
local function server(s)
  local paid = {}
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:stub("session.character", function(q)
    if q.session == "s1" then return "c1" end
    error("no-character: still choosing", 0)
  end, "sessions.read")
  s:stub("economy.grant", function(g) paid[#paid + 1] = g; return {transaction_id = "t" .. #paid, replayed = false} end, "economy.admin")
  return paid
end
local MIN = 60 * 1000

test("on duty pays every period, into the bank, with a new key each time", function(s)
  local paid = server(s)
  test.eq(s:command("duty", {"s1"}), "On duty. You are paid every 10 minutes.")
  s:advance(9 * MIN)
  test.eq(#paid, 0)
  s:advance(1 * MIN)
  test.eq(#paid, 1)
  test.eq(paid[1].amount, 25000)
  test.eq(paid[1].kind, "bank")
  s:advance(10 * MIN)
  test.eq(#paid, 2)
  test.ok(paid[1].request_key ~= paid[2].request_key, "one key per paycheck")
  test.eq(s:messages({kind = "notify", to = "s1"})[1].text, "Paycheck: $250.00")
end)

test("going off duty or leaving stops the pay", function(s)
  local paid = server(s)
  s:command("duty", {"s1"})
  s:advance(10 * MIN)
  test.eq(s:command("duty", {"s1"}), "Off duty after 1 paychecks.")
  s:advance(30 * MIN)
  test.eq(#paid, 1)
  s:command("duty", {"s1"})
  s:emit("session.character_deactivated", {session = "s1", character_id = "c1", reason = "disconnect"})
  s:advance(30 * MIN)
  test.eq(#paid, 1)
end)

test("no character, no shift", function(s)
  server(s)
  s:player({session = "s2", name = "Bo"})
  test.eq(s:command("duty", {"s2"}), "Choose a character first.")
end)

test("a refused payment is logged and the shift goes on", function(s)
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:stub("session.character", function() return "c1" end, "sessions.read")
  s:stub("economy.grant", function() error("balance-limit: too rich", 0) end, "economy.admin")
  s:command("duty", {"s1"})
  s:advance(10 * MIN)
  test.ok(s.logs[#s.logs].text:find("balance-limit", 1, true))
  test.eq(s:command("duty", {"s1"}), "Off duty after 1 paychecks.")
end)
```

## Variations

- Pay from a business account instead of creating money: `msix.economy.transfer` from the
  business owner to the employee (permission `economy.transfer`).
- Use the roleplay base's jobs and grades: listen to `roleplay.jobs.duty` instead of a `/duty`
  command ([Roleplay](../developers/roleplay.md#build-on-it)).

More: [`msix.economy`](../reference/msix.economy.md), [Timers](../developers/timers.md).
