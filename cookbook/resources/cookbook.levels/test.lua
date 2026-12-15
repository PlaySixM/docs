-- Tests: sixm-server --test-resource cookbook/resources/cookbook.levels
test("experience adds up and a new level raises an event", function(s)
  test.eq(s:export("add_xp", "c1", 600), {xp = 600, level = 1})
  test.eq(#s.emitted, 0)
  test.eq(s:export("add_xp", "c1", 600), {xp = 1200, level = 2})
  test.eq(s.emitted[1], {name = "cookbook.levels.level_up", payload = {character_id = "c1", level = 2}})
  test.eq(s:export("level_of", "c1"), {xp = 1200, level = 2})
  test.eq(s:export("level_of", "c2"), {xp = 0, level = 1})
end)

test("bad arguments are refused", function(s)
  test.fails(function() s:export("add_xp", "c1", 0) end, "amount is 1-10000")
  test.fails(function() s:export("add_xp", 42, 10) end, "character_id must be a string")
end)
