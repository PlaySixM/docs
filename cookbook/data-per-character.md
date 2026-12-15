# Saving data per character

**Goal:** `/note <text>` keeps a note for the player's character, `/notes` lists them and
`/note-clear` deletes them. Notes survive restarts and follow the character, not the connection.

**Shows:** mapping a session to its character, store keys per character, one value per character,
limits.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.notes"
version = "1.0.0"
name = "Notes per character (cookbook)"
scripts = ["main.lua"]
permissions = ["commands.register", "sessions.read", "store"]

# gameplay.toml:
#   [grants]
#   "cookbook.notes" = ["commands.register", "sessions.read", "store"]
#   [player_commands]
#   allowed = [..., "note", "notes", "note-clear"]
```

```lua
-- main.lua
-- /note <text> keeps a note for your character, /notes lists them, /note-clear deletes them.
local MAX_NOTES = 20

-- Always key data by character id, never by session: a session ends, the character stays.
local function character(session)
  local ok, id = pcall(msix.session.character, {session = session})
  if ok then return id end
end

msix.commands.register("note", "note <text>: keep a note for your character", function(args)
  local id = character(args[1])
  if not id then return "Choose a character first." end
  local text = table.concat(args, " ", 2)
  if text == "" then return "Usage: /note <text>" end
  -- All of a character's notes in one value: one read and one write per command.
  local notes = msix.store.get("notes:" .. id) or {}
  if #notes >= MAX_NOTES then return "You have " .. MAX_NOTES .. " notes: /note-clear first." end
  notes[#notes + 1] = {text = text:sub(1, 200), at = os.time()}
  msix.store.set("notes:" .. id, notes)
  return "Saved note " .. #notes .. "."
end)

msix.commands.register("notes", "notes: your character's notes", function(args)
  local id = character(args[1])
  if not id then return "Choose a character first." end
  local notes = msix.store.get("notes:" .. id) or {}
  if #notes == 0 then return "No notes." end
  local lines = {}
  for i, n in ipairs(notes) do lines[i] = string.format("%d. %s", i, n.text) end
  return table.concat(lines, "\n")
end)

msix.commands.register("note-clear", "note-clear: delete your character's notes", function(args)
  local id = character(args[1])
  if not id then return "Choose a character first." end
  msix.store.delete("notes:" .. id)
  return "Notes deleted."
end)
```

## How it works

- **Key by character, never by session.** A session ends when the player leaves; the character
  stays. `msix.session.character` maps the caller's session to the character that is playing.
- **One value per character.** All notes are one table under `notes:<character id>`: one read and
  one write per command, and nothing to collect from many keys.
- **A limit.** A stored value is at most 64 KiB. 20 notes of 200 characters stay far below it.
- **Players choosing a character** get a clear answer instead of an error.

## Use it

1. Copy [`cookbook.notes`](resources/cookbook.notes/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`, and `note`, `notes`, `note-clear` to `[player_commands] allowed`.
3. Restart the server (grants are read at start).

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.notes`.

## Test it

```lua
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
```

## Variations

- Data that grows without a bound (messages, history) belongs in many keys with a prefix,
  `msg:<character id>:<number>`, paged with `msix.store.keys`.
- `msix.characters.data.get/set` (permission `characters.data`) stores per character too
  ([The store](../developers/store.md#per-character-data-the-store-or-charactersdata)).
