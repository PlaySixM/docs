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
