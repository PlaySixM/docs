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
