-- Tests: sixm-server --test-resource cookbook/resources/cookbook.dispatch
local function server(s, holders)
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:player({session = "s2", name = "Bo", character_id = "c2"})
  s:stub("session.list", function()
    return {{session = "s1", state = "active"}, {session = "s2", state = "active"}, {session = "s3", state = "authenticated"}}
  end, "sessions.read")
  s:stub("players.allowed", function(q) return holders[q.session] == q.permission end, "sixm.players.permissions")
end
local ada = {name = "Ada", console = false}

test("a dispatcher reaches everyone playing", function(s)
  server(s, {s1 = "cookbook.dispatch.send"})
  test.eq(s:command("dispatch", {"s1", "Fire", "at", "the", "docks"}, ada), "Sent to 2 players.")
  local sent = s:messages({kind = "notify"})
  test.eq(#sent, 2)
  test.eq(sent[1].text, "[Dispatch] Fire at the docks")
end)

test("a player without the permission is refused", function(s)
  server(s, {})
  test.eq(s:command("dispatch", {"s1", "hello"}, ada), "You are not a dispatcher.")
  test.eq(#s:messages(), 0)
end)

test("the console needs no permission and no session", function(s)
  server(s, {})
  test.eq(s:command("dispatch", {"Server", "restart", "soon"}), "Sent to 2 players.")
  test.eq(s:command("dispatch", {}), "Usage: /dispatch <text>")
end)
