-- main.lua
-- /train: 250 XP, once every 15 minutes, through cookbook.levels' add_xp export.
msix.commands.register("train", "train: practise and gain experience", function(args)
  local ok, character_id = pcall(msix.session.character, {session = args[1]})
  if not ok then return "Choose a character first." end
  -- A claim that expires: the key exists for 15 minutes after a training.
  if not msix.store.set("trained:" .. character_id, true, {if_absent = true, ttl_s = 900}) then
    return "You are tired. Train again later."
  end
  local r = msix.resources.call("cookbook.levels", "add_xp", character_id, 250)
  return string.format("+250 XP. Level %d (%d XP).", r.level, r.xp)
end)

-- Events need no dependency: any resource may listen.
msix.on("cookbook.levels.level_up", function(e)
  msix.log.info(e.character_id .. " reached level " .. e.level)
end)
