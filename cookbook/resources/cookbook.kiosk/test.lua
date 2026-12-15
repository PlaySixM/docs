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
