-- main.lua
-- /dispatch <text>: players whose roles hold cookbook.dispatch.send send a line to everyone playing.
local PERMISSION = "cookbook.dispatch.send"

msix.commands.register("dispatch", "dispatch <text>: send a dispatch to everyone", function(args, invoker)
  local first = 1
  if not invoker.console then
    -- A player command: the server put the caller's own session first. It cannot be faked.
    if not msix.players.allowed({session = args[1], permission = PERMISSION}) then
      return "You are not a dispatcher."
    end
    first = 2
  end
  local text = table.concat(args, " ", first)
  if text == "" then return "Usage: /dispatch <text>" end
  local sent = 0
  for _, s in ipairs(msix.session.list()) do
    if s.state == "active" then
      msix.players.notify({session = s.session, text = "[Dispatch] " .. text:sub(1, 200)})
      sent = sent + 1
    end
  end
  msix.log.info(invoker.name .. " sent a dispatch to " .. sent .. " players")
  return "Sent to " .. sent .. " players."
end)
