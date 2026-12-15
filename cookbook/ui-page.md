# A UI page calling Lua

**Goal:** the smallest page that talks to a resource: it sends a name, Lua answers, and Lua sends
the page an event.

**Shows:** `msix.ui.register_method`, `msix.ui.call`, `msix.ui.error`, `msix.ui.emit`, and the
page side: `msix.request` and `msix.on`.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.hello"
version = "1.0.0"
name = "Hello page (cookbook)"
scripts = ["main.lua"]
permissions = ["commands.register", "ui.methods", "ui.events"]

# gameplay.toml:
#   [grants]
#   "cookbook.hello" = ["commands.register", "ui.methods", "ui.events"]

[client]
ui = ["ui/hello"]
```

```lua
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
```

## The page

```json
{
  "id": "hello",
  "version": "1.0.0",
  "title": "Hello",
  "entry": "index.html",
  "permissions": ["app.call:cookbook.hello.*", "app.events:cookbook.hello.*", "ui.focus"],
  "sixm": { "kind": "panel", "width": 320, "height": 200, "hotkey": "F5" }
}
```

`api.json` lists every method the page calls, each with the permission `app.call:<method>`.
Without it the page's `msix.request` calls fail before they reach the server:

```json
{"methods": {
  "cookbook.hello.greet": {"permission": "app.call:cookbook.hello.greet"}
}}
```

The code is in `app.js`: inline `<script>` never runs (`script-src 'self'`).

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <title>Hello</title>
  <script src="/_msix/msix-ui.js"></script>
  <script src="app.js" defer></script>
</head>
<body>
  <form id="form">
    <input id="name" maxlength="32" placeholder="Your name" required>
    <button>Greet</button>
  </form>
  <p id="answer" role="status"></p>
  <p id="count"></p>
</body>
</html>
```

```js
// app.js
const $ = (id) => document.getElementById(id);

// Lua to page: an event the resource sends with msix.ui.emit.
const stop = msix.on('cookbook.hello.count', (data) => {
  $('count').textContent = `Greetings so far: ${data.greeted}`;
});
window.addEventListener('unload', stop);

// Page to Lua: a method the resource serves with msix.ui.register_method.
$('form').addEventListener('submit', async (event) => {
  event.preventDefault();
  try {
    const r = await msix.request('cookbook.hello.greet', { name: $('name').value });
    $('answer').textContent = r.text;
  } catch (e) {
    $('answer').textContent = e.code === 'invalid_params' ? e.message : `Error: ${e.code}`;
  }
});
```

## How it works

```text
 page                                          resource
 msix.request('cookbook.hello.greet', {...}) -> command cookbook-hello-greet -> greet(msix.ui.call())
                                             <- the return value, or msix.ui.error(code, message)
 msix.on('cookbook.hello.count', fn)         <- msix.ui.emit{to = call.session, name = 'cookbook.hello.count'}
```

- **Methods are commands.** A page method is served by a command of the resource. Inside it,
  `msix.ui.call()` returns the call: the method, the page's `params`, and the caller's session,
  account, character and name from the connection. Outside a page call it raises, so nobody can
  run the method from the console or the chat.
- **Params are untrusted.** Check every field the page sends.
- **The page's permissions** in `manifest.json` allow its own resource's methods and events and
  nothing else; `api.json` names each method it calls. `sixm-server --check-resources` warns about a
  page without `api.json` or with inline code.
- **4096 bytes** per answer or event, sent whole or refused.

## Use it

1. Copy [`cookbook.hello`](resources/cookbook.hello/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`.
3. Restart the server (grants are read at start).

Until a game client shows server-sent pages, players install the page: copy `ui/hello` into the game's `ui_host/ui/hello` folder. F5 opens it.

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.hello`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.hello
test("the page gets an answer and an event", function(s)
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  local r = s:ui("cookbook.hello.greet", {name = "World"}, "s1")
  test.ok(r.ok, r.message)
  test.eq(r.result.text, "Hello World, from the server! (Ada asked)")
  test.eq(s:messages({name = "cookbook.hello.count", to = "s1"})[1].data, {greeted = 1})
end)

test("bad params become an error code for the page", function(s)
  s:player({session = "s1", name = "Ada"})
  test.eq(s:ui("cookbook.hello.greet", {name = 42}, "s1").code, "invalid_params")
end)

test("only a page can call the method", function(s)
  test.eq(select(1, s:try_command("cookbook-hello-greet", {})), false)
end)
```

More: [UI pages that talk to your resource](../developers/ui-pages.md), [`msix.ui`](../reference/msix.ui.md),
[A shop page](shop-page.md).
