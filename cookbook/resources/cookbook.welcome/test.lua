-- Tests: sixm-server --test-resource cookbook/resources/cookbook.welcome
local function join(s, resumed)
  s:emit("session.character_activated", {session = "s1", account_id = "a1", character_id = "c1", name = "Ada", resumed = resumed})
end

test("a welcome the first time, a welcome back after", function(s)
  join(s, false)
  join(s, false)
  local sent = s:messages({kind = "notify", to = "s1"})
  test.eq(sent[1].text, "Welcome to the city, Ada! Type /help to see the commands.")
  test.eq(sent[2].text, "Welcome back, Ada.")
end)

test("a resumed session is not greeted", function(s)
  join(s, true)
  test.eq(#s:messages(), 0)
end)
