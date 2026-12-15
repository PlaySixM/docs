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
