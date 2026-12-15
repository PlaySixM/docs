-- Tests: sixm-server --test-resource cookbook/resources/cookbook.levelup
local function server(s)
  local calls = {}
  s:stub("session.character", function(q) if q.session == "s1" then return "c1" end error("no-character: choosing", 0) end, "sessions.read")
  s:dependency("cookbook.levels", {exports = {
    add_xp = function(character_id, amount)
      calls[#calls + 1] = {character_id, amount}
      return {xp = 250 * #calls, level = 1}
    end,
  }})
  return calls
end

test("training calls the export once per 15 minutes", function(s)
  local calls = server(s)
  test.eq(s:command("train", {"s1"}), "+250 XP. Level 1 (250 XP).")
  test.eq(calls[1], {"c1", 250})
  test.eq(s:command("train", {"s1"}), "You are tired. Train again later.")
  s:advance(15 * 60 * 1000)
  test.eq(s:command("train", {"s1"}), "+250 XP. Level 1 (500 XP).")
end)

test("level-ups from cookbook.levels are logged", function(s)
  server(s)
  s:emit("cookbook.levels.level_up", {character_id = "c1", level = 3})
  test.eq(s.logs[#s.logs].text, "c1 reached level 3")
end)
