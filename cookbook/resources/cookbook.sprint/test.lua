-- Tests: sixm-server --test-resource cookbook/resources/cookbook.sprint
local function server(s)
  local pos = {}
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:stub("session.character", function(q) if q.session == "s1" then return "c1" end error("no-character: choosing", 0) end, "sessions.read")
  s:stub("world.player_pose", function(q) return pos[q.session] end, "world.read")
  return pos
end
local ada = {name = "Ada", console = false}

test("the time runs from the end of the countdown to the finish", function(s)
  local pos = server(s)
  s:command("sprint", {"s1"}, ada)
  pos.s1 = {x = 120, y = -340, z = 12}            -- at the finish during the countdown: does not count
  s:advance(2000)
  test.eq(#s:messages({name = "cookbook.sprint.finished"}), 0)
  pos.s1 = {x = 0, y = 0, z = 0}
  s:advance(1000 + 41000)                         -- go, then 41 s of racing
  pos.s1 = {x = 125, y = -340, z = 12}            -- 5 m from the finish
  s:advance(250)
  local done = s:messages({name = "cookbook.sprint.finished", to = "s1"})
  test.eq(#done, 1)
  test.eq(done[1].data.ms, 41250)
  test.eq(s:store_get("record"), {name = "Ada", ms = 41250})
  test.eq(s:command("sprint-best", {"s1"}, ada), "Your best: 41.25 s. Record: 41.25 s by Ada.")
end)

test("a slower run keeps the best time", function(s)
  local pos = server(s)
  s:store_set("best:c1", 30000)
  s:command("sprint", {"s1"}, ada)
  s:advance(3000 + 50000)
  pos.s1 = {x = 120, y = -340, z = 12}
  s:advance(250)
  test.eq(s:messages({name = "cookbook.sprint.finished"})[1].data.best, 30000)
  test.eq(s:store_get("best:c1"), 30000)
end)

test("the race times out and leaving abandons it", function(s)
  server(s)
  s:command("sprint", {"s1"}, ada)
  s:advance(3000 + 300250)
  test.eq(#s:messages({name = "cookbook.sprint.timeout"}), 1)
  s:command("sprint", {"s1"}, ada)
  s:emit("session.character_deactivated", {session = "s1", character_id = "c1", reason = "disconnect"})
  test.eq(s:command("sprint", {"s1"}, ada), "3... 2... 1... Get to the finish!")
end)
