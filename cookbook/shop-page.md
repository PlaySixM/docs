# A shop page

**Goal:** a kiosk page lists items and buys one with a click. The server decides the price, takes
the money and gives the item in one transaction.

**Shows:** page methods, refusals as page codes, `msix.shops.purchase`, an order id that makes a
retried click harmless, `[client] ui`.

## The resource

```toml
# resource.toml
[resource]
id = "cookbook.kiosk"
version = "1.0.0"
name = "Kiosk with a page (cookbook)"
scripts = ["main.lua"]
config = "config.toml"
permissions = ["commands.register", "gameplay.define", "shops.buy", "ui.methods", "ui.events"]

# gameplay.toml:
#   [grants]
#   "cookbook.kiosk" = ["commands.register", "gameplay.define", "shops.buy", "ui.methods", "ui.events"]

[client]
ui = ["ui/kiosk"]   # the server sends the page to players (shown in game by a later client)
```

```toml
# config.toml
shop_id = "cookbook.kiosk"
currency = "USD"

[[items]]
id = "water"
label = "Bottle of water"
price = 120         # cents

[[items]]
id = "sandwich"
label = "Sandwich"
price = 450
```

```lua
-- main.lua
-- A kiosk players use from a page: cookbook.kiosk.list and cookbook.kiosk.buy.
local cfg = msix.config
local labels, listings = {}, {}
for _, item in ipairs(cfg.items or {}) do
  msix.inventory.define_item({id = item.id, label = item.label})
  labels[item.id] = item.label
  listings[#listings + 1] = {def_id = item.id, price = item.price, stock = -1}
end
msix.shops.define({id = cfg.shop_id, currency = cfg.currency, listings = listings})

local function list()
  local items = {}
  for _, l in ipairs(msix.shops.get({shop_id = cfg.shop_id}).listings) do
    items[#items + 1] = {id = l.def_id, label = labels[l.def_id], price = l.price}
  end
  return {currency = cfg.currency, items = items}
end

local refusals = {["insufficient-funds"] = "insufficient_funds", ["capacity"] = "capacity", ["out-of-stock"] = "out_of_stock"}

local function buy(call)
  -- Who buys comes from the connection; what to buy comes from the page and is checked.
  if not call.character_id then return msix.ui.error("no_character", "Choose a character first") end
  local item, order = call.params.item, call.params.order
  if type(item) ~= "string" or not labels[item] then return msix.ui.error("invalid_params", "Unknown item") end
  if type(order) ~= "string" or not order:match("^[%w-]+$") or #order > 32 then
    return msix.ui.error("invalid_params", "order is 1-32 letters, digits or -")
  end
  -- The page picks an order id per click: a retried click buys once.
  local ok, r = pcall(msix.shops.purchase, {character_id = call.character_id, shop_id = cfg.shop_id, def_id = item,
    quantity = 1, payment = "cash", request_key = "kiosk:" .. call.character_id .. ":" .. order})
  if not ok then
    for code, page_code in pairs(refusals) do   -- the service's messages start with a code
      if tostring(r):find(code .. ":", 1, true) then return msix.ui.error(page_code, "The purchase was refused") end
    end
    error(r, 0)   -- anything else is a bug: the page sees handler_failed, the log has the details
  end
  msix.ui.emit({to = call.session, name = "cookbook.kiosk.bought", data = {item = item, balance = r.balance}})
  return {total = r.total, balance = r.balance}
end

-- A page method is served by a command; msix.ui.call() raises outside a page call.
local function serve(method, command, handler)
  msix.commands.register(command, "UI method " .. method, function() return handler(msix.ui.call()) end)
  msix.ui.register_method({method = method, command = command})
end
serve("cookbook.kiosk.list", "cookbook-kiosk-list", list)
serve("cookbook.kiosk.buy", "cookbook-kiosk-buy", buy)
```

## The page

`ui/kiosk/manifest.json` asks only for its own resource's methods and events:

```json
{
  "id": "kiosk",
  "version": "1.0.0",
  "title": "Kiosk",
  "entry": "index.html",
  "permissions": ["app.call:cookbook.kiosk.*", "app.events:cookbook.kiosk.*", "ui.focus"],
  "sixm": { "kind": "panel", "width": 360, "height": 300, "hotkey": "F6" }
}
```

`ui/kiosk/api.json` lists the two methods the page calls:

```json
{"methods": {
  "cookbook.kiosk.list": {"permission": "app.call:cookbook.kiosk.list"},
  "cookbook.kiosk.buy": {"permission": "app.call:cookbook.kiosk.buy"}
}}
```

```js
// app.js
const status = (text) => { document.getElementById('status').textContent = text; };
const money = (cents) => `$${(cents / 100).toFixed(2)}`;

async function buy(item) {
  try {
    const r = await msix.request('cookbook.kiosk.buy', { item, order: crypto.randomUUID() });
    status(`Paid ${money(r.total)}. Cash left: ${money(r.balance)}`);
  } catch (e) {
    status({ insufficient_funds: 'Not enough cash.', no_character: 'Choose a character first.' }[e.code] || `Error: ${e.code}`);
  }
}

async function load() {
  const { items } = await msix.request('cookbook.kiosk.list', {});
  const list = document.getElementById('items');
  for (const item of Array.isArray(items) ? items : []) {
    const button = document.createElement('button');
    button.textContent = `${item.label} ${money(item.price)}`;
    button.addEventListener('click', () => buy(item.id));
    const row = document.createElement('li');
    row.append(button);
    list.append(row);
  }
}

load().catch((e) => status(`Error: ${e.code || e.message}`));
```

`index.html` loads the bridge and the script: `<script src="/_msix/msix-ui.js"></script>` and
`<script src="app.js" defer></script>`. Inline scripts never run: the page's Content-Security-Policy
is `script-src 'self'`.

## How it works

- **The page never decides.** It sends an item id and an order id. The resource checks both, takes
  the buyer from the connection (`call.character_id`) and the price from the shop.
- **One transaction.** `msix.shops.purchase` takes the cash, reduces stock and adds the item
  together, or changes nothing.
- **Order ids.** The page makes a new id per click. If the request is retried, the same
  `request_key` reaches the shop service and the purchase happens once.
- **Refusals are codes.** `insufficient-funds: ...` from the service becomes
  `insufficient_funds` for the page. Anything unexpected raises, so the page sees `handler_failed`
  and the details stay in the server log.

## Use it

1. Copy [`cookbook.kiosk`](resources/cookbook.kiosk/) into your server's `resources/` folder.
2. Add its `[grants]` line from its `resource.toml` to `gameplay.toml`.
3. Restart the server (grants are read at start).

Until a game client shows server-sent pages, players install the page themselves: copy `ui/kiosk` into the game's `ui_host/ui/kiosk` folder ([UI pages](../developers/ui-pages.md#6-try-it-in-the-game)). Press F6 in the game to open it.

Run its tests: `sixm-server --test-resource cookbook/resources/cookbook.kiosk`.

## Test it

```lua
-- Tests: sixm-server --test-resource cookbook/resources/cookbook.kiosk
local function server(s, cash)
  local shop
  s:player({session = "s1", name = "Ada", character_id = "c1"})
  s:player({session = "s2", name = "Bo"})                         -- still choosing a character
  s:stub("inventory.define_item", function() return true end, "gameplay.define")
  s:stub("shops.define", function(d) shop = d; return true end, "gameplay.define")
  s:stub("shops.get", function() return {shop_id = shop.id, currency = shop.currency, listings = shop.listings} end, "shops.buy")
  local seen = {}
  s:stub("shops.purchase", function(p)
    if seen[p.request_key] then return seen[p.request_key] end   -- the service replays a known key
    local price = ({water = 120, sandwich = 450})[p.def_id]
    if cash[p.character_id] < price then error("insufficient-funds: cash " .. cash[p.character_id], 0) end
    cash[p.character_id] = cash[p.character_id] - price
    seen[p.request_key] = {transaction_id = "t1", total = price, balance = cash[p.character_id], items = {}, replayed = false}
    return seen[p.request_key]
  end, "shops.buy")
end

test("the page lists the items", function(s)
  server(s, {c1 = 1000})
  local r = s:ui("cookbook.kiosk.list", {}, "s1")
  test.ok(r.ok, r.message)
  test.eq(r.result.items[2], {id = "sandwich", label = "Sandwich", price = 450})
end)

test("buying charges once per order and tells the buyer's page", function(s)
  local cash = {c1 = 1000}
  server(s, cash)
  test.eq(s:ui("cookbook.kiosk.buy", {item = "sandwich", order = "a1"}, "s1").result, {total = 450, balance = 550})
  s:ui("cookbook.kiosk.buy", {item = "sandwich", order = "a1"}, "s1")      -- the same click, retried
  test.eq(cash.c1, 550)
  test.eq(#s:messages({name = "cookbook.kiosk.bought", to = "s1"}), 2)
end)

test("refusals reach the page as codes", function(s)
  server(s, {c1 = 100})
  test.eq(s:ui("cookbook.kiosk.buy", {item = "sandwich", order = "a2"}, "s1").code, "insufficient_funds")
  test.eq(s:ui("cookbook.kiosk.buy", {item = "caviar", order = "a3"}, "s1").code, "invalid_params")
  test.eq(s:ui("cookbook.kiosk.buy", {item = "water", order = "a3"}, "s2").code, "no_character")
end)
```

More: [UI pages that talk to your resource](../developers/ui-pages.md), [`msix.shops`](../reference/msix.shops.md),
the larger [example.shop](../developers/examples.md#exampleshop).
