# Homes, garages and money

**SixM 0.2.43.** SixM Online's property system runs as five resources that ship with the server:
buying and selling homes, the doors, a garage of personal vehicles, furniture and staff money. They
are on in `mode = "online"`. Any other server can turn them on with the block below and change them
from config or Lua.

> **Experimental.** Every part passes its offline and headless tests, but none of it has been played
> in game yet. Priced homes stay "Not open yet" until their inside and garage points are surveyed in
> game.

| Resource | Does |
|---|---|
| `online.homes` | Apartments and houses: doors, the inside, guests, which home you start at, surveying points in game |
| `online.property` | The Homes page (`/homes`): listings, buy, sell back, set as home, GPS route |
| `online.garage` | A garage of personal vehicles: one active car delivered on join or on request, the rest kept |
| `online.furniture` | Furnish your home (H inside it, or `/furnish`) |
| `online.bank` | Staff money: `/money-give`, `/money-take`, `/money` |

## Turn it on in another mode

`mode = "online"` starts them already. For another mode, add to `gameplay.toml`:

```toml
[resources]
"start+" = ["online.homes", "online.property", "online.garage", "online.bank"]

[grants]
"online.homes" = ["world.read", "timers", "sessions.read", "characters.data", "sixm.online.spawn", "sixm.ui.send", "commands.register", "ui.methods", "instances.read", "instances.manage", "store"]
"online.garage" = ["vehicles.read", "vehicles.manage", "vehicles.admin", "world.read", "instances.read", "sessions.read", "sixm.ui.send", "commands.register", "ui.methods", "timers"]
"online.property" = ["economy.read", "economy.admin", "sessions.read", "store", "sixm.ui.send", "ui.methods", "ui.events", "commands.register", "timers"]
"online.bank" = ["economy.read", "economy.admin", "sessions.read", "sixm.players.status", "sixm.players.permissions", "store", "sixm.ui.send", "commands.register", "ui.methods"]

[player_commands]
"allowed+" = ["home", "home-move", "home-spawn", "home-route", "home-inside", "home-invite", "home-knock", "home-letin",
              "home-leave", "home-kick", "homes", "pv", "pv-register", "pv-request", "pv-release", "pv-list", "pv-select",
              "money-give", "money-take", "money"]
```

For furniture add `"online.furniture"` to the start list, the grant
`"online.furniture" = ["economy.read", "economy.admin", "sessions.read", "store", "sixm.ui.send", "ui.methods", "ui.events", "commands.register"]`
and the player command `furnish`. Leave out `online.bank` if your framework has its own staff money.
On an official realm, `online.progression`'s `currency_resources` must list every resource that
holds `economy.admin`.

## What players do

| Command | Does |
|---|---|
| `/homes` (or F8 > Online > Homes) | The Homes page: listings, your homes, buy, sell, set as home, GPS route, settings |
| `/home`, `/home-spawn`, `/home-inside` | Your home; start at its door or inside it |
| Drive your personal vehicle onto your home's garage point and stop | It is parked; you go inside |
| `/pv-register` | The car you drive joins your garage and becomes your personal vehicle |
| `/pv-list`, `/pv-select <n>`, `/pv-request`, `/pv-release [n]` | Your cars; swap the active one; deliver it; give one up |
| `/furnish` (or H inside your own home) | The furniture editor: pieces by category, place, move, turn, undo and redo; everyone you let in sees the same room |
| `/money` | Your cash and bank |
| `/money-give <player\|me> <amount> [cash\|bank] [reason]`, `/money-take ...` | Staff only (owners, or roles holding `sixm.money`). `2500`, `$2,500`, `2.5k`, `1m`; at most $10,000,000 a command |

## Money

Homes, cars, races, missions and jobs all use the same accounts: the server economy's USD `cash`
and `bank` (`msix.economy`). A purchase takes cash first and the rest from the bank
(`online.property` `payment = "cash_then_bank"`; `"cash"` for cash only). Every change is a ledger
entry with a unique request key, and a purchase or payout a crash interrupted is finished when the
character next plays, so nothing is paid or charged twice. Selling pays back `resale_percent` (60)
of what was paid; selling the home you live in moves you to a free starter apartment.

The game's own pocket shows at most $20,000. Server money has no such limit; show it on your HUD
from `wallet.changed`, or keep the pocket in step with [the game's wallet](game-wallet.md).

## Config

| Resource | Key | Default | |
|---|---|---|---|
| `online.property` | `payment` | `"cash_then_bank"` | or `"cash"` |
| | `resale_percent` | `60` | selling back pays this share of the price paid |
| | `max_owned` | `6` | priced homes one character may own |
| `online.garage` | `base_slots` | `2` | cars anyone may keep |
| | `slots_per_home` | `4` | more for each home owned |
| | `max_cars` | `8` | keep it below `[vehicles] max_per_owner` (10) |
| | `deliver_on_join` / `insure_on_join` | `true` / `true` | the personal vehicle comes on join; a destroyed one is replaced |
| `online.bank` | `staff_roles` | `["owner"]` | operator roles that may give and take |
| | `permission` | `"sixm.money"` | or any role holding it (`server.toml [[roles]]`) |
| | `max_amount` | `10000000` | dollars per command |
| `online.homes` | `[[homes]]` | | each home: door, inside, parking, garage, price, tier. Survey points in game with `/home survey <id> entrance\|inside\|parking\|garage` (config `surveyors`) |
| `online.furniture` | `max_pieces`, `[[pieces]]` | `80` | pieces per home; the catalogue. Every piece is free in this version |

Change a key in `gameplay.toml` without editing the resource:

```toml
[resource_config."online.property"]
resale_percent = 50
payment = "cash"
```

## Lua API

Exports (`msix.resources.call(resource, name, ...)`; declare the dependency in `resource.toml`).
The editor annotations are in the SDK's `lua/sixm_online.lua`.

| Resource | Export | Returns |
|---|---|---|
| `online.homes` | `home_of(character_id)` | The home and whether the character starts there, or `nil`. Any dependent resource |
| | `catalogue()` | Every home: id, name, price, tier, points |
| | `holdings(character_id)` | `{current, owned = {{id, paid, at, kept}}, spawn_at_home, spawn_inside, inside, guests}` |
| | `grant(character_id, home_id, paid)` | Gives a home (idempotent). Moves no money: take the price first |
| | `revoke(character_id, home_id)` | Takes it back; refused while inside. Returns `{paid, kept, moved_to?}` |
| | `pin(character_id, home_id)` | Makes it the character's home (start point) |
| | `settings(character_id, {spawn_at_home?, spawn_inside?})` | Start at the door or inside |
| | `room_of(character_id)` | The home the character is inside now |

`catalogue` to `room_of` answer only the resources `online.homes` allows in its config
(`property_resources`, `furniture_resources`): your own property resource goes in that list.

Events (`msix.on`; check `info.source`):

| Event | When |
|---|---|
| `online.home.moved` | A character's home changed |
| `online.home.entered`, `online.home.left` | Someone went into or out of a home |
| `online.garage.parked` | A personal vehicle was parked in a home's garage |

UI methods for pages and the F8 menu: `online.garage.get`, `register`, `request`, `release`,
`list`, `select`; `online.property.overview`, `listings`, `mine`, `detail`, `buy`, `sell`, `pin`,
`route`, `settings` (the Homes page); `online.furniture.*` (the furniture editor). The
[SixM Online page](sixm-online.md#homes-for-sale-and-furniture-0243) lists them.

## Your own property system instead

The gameplay services also have a generic property service (`msix.property.*`: purchase, rent,
access, storage) for frameworks that want their own homes: see the
[reference](../reference/msix.property.md) and [Frameworks](frameworks.md). Leave the `online.*`
property resources out of `[resources]` then.

## Not done yet

- In game: none of this has been played. Priced homes wait for their surveyed points.
- Other players see a car's saved paint from 0.2.43 ([Shared world](shared-world.md#vehicle-paint)); not
  yet checked in game.
- An F8 menu row for staff money; the commands work from the chat.
