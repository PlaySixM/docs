-- main.lua
-- Warns players who have not moved for warn_after_s. One timer for everyone, and only while someone plays.
local cfg = msix.config
local check_ms = (cfg.check_s or 15) * 1000
local warn_after_ms = (cfg.warn_after_s or 600) * 1000

local players = {}   -- session -> {x, y, z, still_since, warned}
local timer = nil

local function moved(seen, pose)
  return math.abs(seen.x - pose.x) + math.abs(seen.y - pose.y) + math.abs(seen.z - pose.z) > 1
end

local function check()
  local now = msix.time.now_ms()
  for session, seen in pairs(players) do
    local pose = msix.world.player_pose({session = session})
    if pose and moved(seen, pose) then
      seen.x, seen.y, seen.z, seen.still_since, seen.warned = pose.x, pose.y, pose.z, now, false
    elseif pose and not seen.warned and now - seen.still_since >= warn_after_ms then
      seen.warned = true    -- once, not every check
      pcall(msix.players.notify, {session = session, text = "You seem to be away. Move to stay active."})
    end
  end
end

msix.on("session.character_activated", function(e)
  players[e.session] = {x = 0, y = 0, z = 0, still_since = msix.time.now_ms(), warned = false}
  if not timer then timer = msix.timer.every(check_ms, check) end
end)

local function leave(e)
  players[e.session] = nil
  if timer and next(players) == nil then
    msix.timer.cancel(timer)   -- nobody left to watch: no work at all
    timer = nil
  end
end
msix.on("session.character_deactivated", leave)
msix.on("session.closed", leave)
