-- main.lua
-- /sprint: a 3 second countdown, then get to the finish. Best times are kept per character.
local cfg = msix.config
local finish = cfg.finish
local radius = cfg.radius_m or 10
local limit_ms = (cfg.time_limit_s or 300) * 1000

local runners = {}   -- session -> {character_id, name, go_at}
local ticker = nil   -- one timer, only while somebody races

local function tell(session, name, data)
  pcall(msix.ui.emit, {to = session, name = "cookbook.sprint." .. name, data = data})
end

local function arrived(pose)
  local dx, dy, dz = pose.x - finish.x, pose.y - finish.y, pose.z - finish.z
  return dx * dx + dy * dy + dz * dz <= radius * radius
end

local function finished(session, r, ms)
  runners[session] = nil
  local key = "best:" .. r.character_id
  local best = msix.store.get(key)
  if not best or ms < best then best = ms; msix.store.set(key, ms) end
  local record = msix.store.get("record")
  if not record or ms < record.ms then msix.store.set("record", {name = r.name, ms = ms}) end
  tell(session, "finished", {ms = ms, best = best})
end

local function check()
  local now = msix.time.now_ms()
  for session, r in pairs(runners) do
    if now >= r.go_at then
      if now - r.go_at > limit_ms then
        runners[session] = nil
        tell(session, "timeout", {})
      else
        local pose = msix.world.player_pose({session = session})   -- the server's position, not the client's word
        if pose and arrived(pose) then finished(session, r, now - r.go_at) end
      end
    end
  end
  if next(runners) == nil then msix.timer.cancel(ticker); ticker = nil end
end

msix.commands.register("sprint", "sprint: race to the finish", function(args, invoker)
  local session = args[1]
  if runners[session] then return "You are already racing." end
  local ok, character_id = pcall(msix.session.character, {session = session})
  if not ok then return "Choose a character first." end
  runners[session] = {character_id = character_id, name = invoker.name, go_at = msix.time.now_ms() + 3000}
  tell(session, "countdown", {seconds = 3, x = finish.x, y = finish.y, z = finish.z})
  if not ticker then ticker = msix.timer.every(cfg.check_ms or 250, check) end
  return "3... 2... 1... Get to the finish!"
end)

msix.commands.register("sprint-best", "sprint-best: your best time and the record", function(args)
  local ok, character_id = pcall(msix.session.character, {session = args[1]})
  local best = ok and msix.store.get("best:" .. character_id)
  local record = msix.store.get("record")
  return string.format("Your best: %s. Record: %s.",
    best and string.format("%.2f s", best / 1000) or "none",
    record and string.format("%.2f s by %s", record.ms / 1000, record.name) or "none")
end)

msix.on("session.character_deactivated", function(e) runners[e.session] = nil end)
