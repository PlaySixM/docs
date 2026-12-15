-- main.lua
-- The page calls cookbook.hello.greet {name}; Lua answers, and sends the page an event.
local greeted = 0

local function greet(call)
  -- call.session, call.name and call.character_id come from the connection: trust them.
  -- call.params comes from the page: check it.
  local name = call.params.name
  if type(name) ~= "string" or #name < 1 or #name > 32 then
    return msix.ui.error("invalid_params", "Type a name of 1-32 characters")
  end
  greeted = greeted + 1
  msix.ui.emit({to = call.session, name = "cookbook.hello.count", data = {greeted = greeted}})
  return {text = string.format("Hello %s, from the server! (%s asked)", name, call.name)}
end

-- A page method is served by a command of this resource.
msix.commands.register("cookbook-hello-greet", "UI method cookbook.hello.greet", function()
  return greet(msix.ui.call())   -- raises outside a page call: the console cannot drive it
end)
msix.ui.register_method({method = "cookbook.hello.greet", command = "cookbook-hello-greet"})
