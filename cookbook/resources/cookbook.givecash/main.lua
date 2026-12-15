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
