-- Tests: sixm-server --test-resource cookbook/resources/cookbook.notes
local function server(s)
  local characters = {s1 = "c1", s2 = "c2"}
  s:stub("session.character", function(q)
    return characters[q.session] or error("no-character: choosing", 0)
  end, "sessions.read")
  return characters
end

test("notes belong to the character, not the session", function(s)
  local characters = server(s)
  test.eq(s:command("note", {"s1", "Meet", "Bo", "at", "the", "pier"}), "Saved note 1.")
  characters.s9 = "c1"                                   -- c1 plays again in a new session
  test.eq(s:command("notes", {"s9"}), "1. Meet Bo at the pier")
  test.eq(s:command("notes", {"s2"}), "No notes.")
end)

test("the store keeps one value per character", function(s)
  server(s)
  s:command("note", {"s1", "one"})
  s:command("note", {"s1", "two"})
  test.eq(#s:store_get("notes:c1"), 2)
  test.eq(s:command("note-clear", {"s1"}), "Notes deleted.")
  test.eq(s:store_get("notes:c1"), nil)
end)

test("limits and players without a character", function(s)
  server(s)
  for i = 1, 20 do s:command("note", {"s1", "n" .. i}) end
  test.eq(s:command("note", {"s1", "too many"}), "You have 20 notes: /note-clear first.")
  test.eq(s:command("note", {"s3", "hi"}), "Choose a character first.")
end)
