-- Tests: sixm-server --test-resource cookbook/resources/cookbook.afk
local function server(s)
  local pos, reads = {}, {n = 0}
  s:stub("world.player_pose", function(q) reads.n = reads.n + 1; return pos[q.session] end, "world.read")
  return pos, reads
end
local MIN = 60 * 1000

test("a player who stands still is warned once", function(s)
  local pos = server(s)
  s:emit("session.character_activated", {session = "s1", character_id = "c1", name = "Ada", resumed = false})
  pos.s1 = {x = 10, y = 20, z = 5}
  s:advance(9 * MIN)
  test.eq(#s:messages({kind = "notify"}), 0)
  s:advance(2 * MIN)
  test.eq(#s:messages({kind = "notify", to = "s1"}), 1)
  s:advance(30 * MIN)
  test.eq(#s:messages({kind = "notify"}), 1, "no repeated warnings")
end)

test("moving resets the clock", function(s)
  local pos = server(s)
  s:emit("session.character_activated", {session = "s1", character_id = "c1", name = "Ada", resumed = false})
  for i = 1, 8 do
    pos.s1 = {x = i * 10, y = 0, z = 0}
    s:advance(5 * MIN)
  end
  test.eq(#s:messages({kind = "notify"}), 0)
end)

test("the timer stops when the last player leaves", function(s)
  local pos, reads = server(s)
  s:emit("session.character_activated", {session = "s1", character_id = "c1", name = "Ada", resumed = false})
  s:advance(1 * MIN)
  local before = reads.n
  test.ok(before > 0)
  s:emit("session.closed", {session = "s1", account_id = "a1", reason = "quit"})
  s:advance(60 * MIN)
  test.eq(reads.n, before, "no checks while nobody plays")
end)
