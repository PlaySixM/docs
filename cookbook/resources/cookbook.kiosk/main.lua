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
