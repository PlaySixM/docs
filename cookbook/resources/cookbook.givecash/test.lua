-- Tests: sixm-server --test-resource cookbook/resources/cookbook.givecash
local function server(s, roles)
  local grants = {}
  s:stub("players.status", function(q) return {role = roles[q.session]} end, "sixm.players.status")
  s:stub("economy.grant", function(g) grants[#grants + 1] = g; return {transaction_id = "t", replayed = false} end, "economy.admin")
  return grants
end

test("an admin gives cash and the grant is logged", function(s)
  local grants = server(s, {s1 = "admin"})
  test.eq(s:command("givecash", {"s1", "c7", "250"}, {name = "Ada", console = false}), "Gave $250 to c7.")
  test.eq(grants[1].amount, 25000)
  test.eq(grants[1].character_id, "c7")
  test.ok(s.logs[#s.logs].text:find("Ada (admin) gave $250 to c7", 1, true))
end)

test("players and moderators are refused", function(s)
  local grants = server(s, {s2 = "moderator"})
  test.eq(s:command("givecash", {"s1", "c7", "250"}, {name = "Bo", console = false}), "Staff only.")
  test.eq(s:command("givecash", {"s2", "c7", "250"}, {name = "Cy", console = false}), "Staff only.")
  test.eq(#grants, 0)
end)

test("the console may grant; amounts are checked; keys never repeat", function(s)
  local grants = server(s, {})
  test.eq(s:command("givecash", {"c7", "5000"}), "Usage: givecash <character id> <whole dollars, 1-1000>")
  test.eq(s:command("givecash", {"c7", "12.5"}), "Usage: givecash <character id> <whole dollars, 1-1000>")
  s:command("givecash", {"c7", "10"})
  s:command("givecash", {"c7", "10"})
  test.ok(grants[1].request_key ~= grants[2].request_key)
end)
