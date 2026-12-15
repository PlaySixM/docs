-- Tests: sixm-server --test-resource cookbook/resources/cookbook.ads
local function server(s)
  local sessions = {
    {session = "s1", account_id = "a1", display_name = "Ada", state = "active"},
    {session = "s2", account_id = "a2", display_name = "Bo", state = "active"},
  }
  s:stub("session.list", function() return sessions end, "sessions.read")
  s:stub("session.get", function(q)
    for _, x in ipairs(sessions) do if x.session == q.session then return x end end
    error("no-session: " .. q.session, 0)
  end, "sessions.read")
end

test("three adverts an hour per account", function(s)
  server(s)
  for _ = 1, 3 do test.eq(s:command("ad", {"s1", "Fresh", "fish"}), "Advert posted.") end
  test.eq(s:command("ad", {"s1", "More", "fish"}), "You can post 3 adverts an hour.")
  test.eq(s:command("ad", {"s2", "Cheap", "cars"}), "Advert posted.", "other players have their own limit")
  test.eq(#s:messages({kind = "notify", to = "s2"}), 4)
  test.eq(s:messages({kind = "notify", to = "s2"})[1].text, "[Ad] Ada: Fresh fish")
end)

test("the window resets after an hour", function(s)
  server(s)
  for _ = 1, 3 do s:command("ad", {"s1", "x"}) end
  s:advance(3600 * 1000)
  test.eq(s:command("ad", {"s1", "x"}), "Advert posted.")
end)
