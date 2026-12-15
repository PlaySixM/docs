-- main.lua
-- Experience and levels per character, for other resources to use through exports.
local PER_LEVEL = 1000

local function level(xp) return xp // PER_LEVEL + 1 end

msix.exports.define("add_xp", function(character_id, amount)
  -- Exports are called by other resources: check arguments as carefully as a command's.
  if type(character_id) ~= "string" then error("add_xp: character_id must be a string", 2) end
  if math.type(amount) ~= "integer" or amount < 1 or amount > 10000 then error("add_xp: amount is 1-10000", 2) end
  local xp = msix.store.incr("xp:" .. character_id, amount)        -- atomic
  if level(xp) > level(xp - amount) then
    msix.emit("cookbook.levels.level_up", {character_id = character_id, level = level(xp)})
  end
  return {xp = xp, level = level(xp)}
end)

msix.exports.define("level_of", function(character_id)
  local xp = msix.store.get("xp:" .. tostring(character_id)) or 0
  return {xp = xp, level = level(xp)}
end)

-- Only the resources named in allow may call it.
msix.exports.define("reset", function(character_id)
  return msix.store.delete("xp:" .. tostring(character_id))
end, {allow = {"cookbook.staff"}})
