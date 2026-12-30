# People who drive for your script

A script puts a person at the wheel of a car and tells them what to do: drive to a place, drive about, flee from a player,
stop. Every player sees the same car, and a player can take it. In development (0.2.49).

**Not yet seen in the game.** The server and the client are tested with stand-in games; how well the game's drivers keep to
the road, the speed and a style, and how they stop, has not been checked in GTA VI.

## Switch it on

```toml
[population]
drivers = 16          # how many at once on the server, 0 to 128; 0 (the default) is off

[grants]
"my.chase" = ["sixm.npcs"]
```

It works with the shared street (`enabled = true`) and without it: with `enabled = false` the players' games keep their own
people and traffic, and only your drivers come from the server. A resource may have 32 drivers.

## A car with a driver

```lua
local car = msix.npcs.spawn({
  vehicle = "65A46D35B8A9CFAD",  -- a name of the server's vehicle list, or 16 hex digits
  model = "2D0764B63AE0CB7E",    -- the person; outfit = 3 picks one of its outfits
  x = 120, y = -45, z = 32, heading = 90,
  order = "wander",              -- "stop" without it
})
```

Put it on a road. It is an NPC car like those of the shared street: one player's game runs it, everybody near sees it.

```lua
msix.npcs.drive({entity = car, order = "to", to = {x = 900, y = 210, z = 30}, speed = 20})
msix.npcs.drive({entity = car, order = "flee", from = session, style = "reckless"})
msix.npcs.drive({entity = car, order = "flee", from = {x = 100, y = 100, z = 30}})
msix.npcs.drive({entity = car, order = "wander", style = "careful"})
msix.npcs.drive({entity = car, order = "stop"})
```

| Field | |
|---|---|
| `order` | `to` (needs `to = {x, y, z}`), `wander`, `flee` (needs `from`: a player's session or `{x, y, z}`), `stop` |
| `speed` | 1 to 60 m/s. Without it the style's |
| `style` | `careful` (9 m/s), `normal` (14, the default), `fast` (24), `reckless` (34) |
| `arrive_m` | `to`: arrived when this near, 5 to 200 m, 15 without it. Give more for a place far from a road |

The same fields work in `msix.npcs.spawn`. A fleeing driver is sent to a place 400 m away from whoever it flees from, and to
another one when they get in front of it or it stands for 4 seconds; it goes on until you tell it something else.

`msix.npcs.drivers()` lists your resource's drivers and `msix.npcs.drivers({entity = car})` one of them: `{entity, vehicle,
model, order, instance, x, y, z, heading, speed, owner, taken, wrecked}`. `owner` is the session whose game runs the car, `""`
while nobody is near.

`msix.npcs.remove({entity = car})` takes it away for everybody; with a player in it, when they get out. A resource that stops
leaves no drivers behind.

## What happens to it

```lua
msix.on("npcs.driver", function(e)
  -- e.entity, e.resource, e.x, e.y, e.z and e.what:
  --   "arrived"   it is where `to` sent it, and stops
  --   "taken"     a player (e.session) got in; the driver is out and flees on foot. No more orders
  --   "wrecked"   the car no longer drives. No more orders
end)
```

Every resource hears it: compare `e.entity` with your own cars.

## With nobody near

Cars are driven by players' games. The nearest player's game (within 140 m) runs yours; when that player leaves or is more
than 200 m away, another player's game takes over with the same order. With nobody near the car stands where it was, and goes
on when somebody comes near. A car sent across the map with nobody beside it waits on the way.

Players on 0.2.48 or older do not see these cars.

## Not in it

- A car your script made with `msix.vehicles.spawn` cannot be given a driver: `msix.npcs.spawn` makes the car and its driver.
- Passengers, and boats, aircraft or bikes (nothing refuses them, nobody has tried them).
- "The driver is dead": the game's driver cannot be killed at the wheel, as in the shared street's cars.

[example.chase](https://github.com/PlaySixM/resources/tree/main/resources/example.chase) is a stolen car to catch, with tests.
