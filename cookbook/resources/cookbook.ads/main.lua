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
