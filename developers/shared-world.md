# Shared world

**SixM 0.2.43.** Until 0.2.42 every player's game ran its own pedestrians, traffic, parked cars and
police: two players at the same corner saw different people and different cars. 0.2.43 brings the
first parts of one shared world, the way FiveM's OneSync works: the
server decides what exists, one player's game runs each thing, and everyone else sees a copy of it.

> **Experimental.** Everything on this page passes the server's tests and headless runs with
> several game clients, but none of it has been played in game by two players yet. The population
> parts are **off by default**; turn them on on a test server first. Weapon sync and car paint are on
> for every 0.2.43 player.

## What is shared

| What | Switch | Default | Status |
|---|---|---|---|
| Pedestrians: same model, clothes and walk for everyone | `[population] enabled`, `classes = ["pedestrians"]` | Off | Experimental |
| Traffic: NPC cars with drivers, same model and paint, carjacking everyone sees | `classes` adds `"traffic"` | Off | Experimental |
| Parked cars at the kerb | `classes` adds `"parked"` | Off | Experimental |
| Police for a wanted player, on foot or in cars, seen by everyone | `[population.police] enabled` | Off | Experimental |
| NPC sites: fixed NPCs at banks, shops, bases, with a Lua API | `[[population.sites]]` | None | Experimental |
| Weapons: others see what a player holds, aims, fires and reloads | `[weapons] enabled` | On | Experimental |
| Car paint: one look per SixM car for everyone | always, with 0.2.43 clients | On | Experimental |
| Robberies of the game's own stores and banks, shared by everyone inside | `online.robberies` `enabled` | Off | Experimental ([SixM Online](sixm-online.md#robberies-onlinerobberies)) |

Clock, weather, density and the open places (`[world] open_places`) were already the server's.

## How it works

- **The server decides.** It keeps a registry of every shared entity: its model, outfit or paint,
  driver and what it is doing. Every server process starts a fresh world.
- **One owner per entity.** The nearest eligible player's game runs each one (its AI, its path) and
  reports its position several times a second; every other player within range gets a copy that
  follows the owner. When the owner moves away (more than 250 m, or 120 m and clearly worse than
  another player), goes silent for 750 ms or leaves, the next nearest player's game takes it over in
  place. A player who gets into a shared car or hits it takes it over at once. With nobody near,
  pedestrians go and parked cars wait.
- **Budgets.** A player's game runs at most 30 pedestrians and 30 cars, and shows at most 32 SixM
  cars, the nearest first.
- **Never an empty street.** Each 0.2.43 game reports the pavement, road lanes and kerbs around its
  player, and the server's own NPCs teach it where they walk and drive, so people and cars appear
  wherever a player is, not only where players went before. A game fades its own people and cars
  out only as the server's appear around its player, and brings them back when the server shows
  nothing. NPCs are sent at 5 Hz, cars at 10 Hz, parked cars only when they change.
- **Instances.** Homes (`home:*` instances) have no population; every other instance has its own.
- **Older clients.** Each part is a protocol capability a 0.2.43 client asks for. A client without
  it is never sent server NPCs or cars and keeps its own, as before, so 0.2.42 players can join a
  server with population on; they just do not see the shared people
  ([for tool authors](client-and-tools.md)).

## Players

Two parts of 0.2.43 are on for every 0.2.43 player, with no setting in `gameplay.toml`:

- **Smooth movement.** A player's game sends its own position and velocity with each movement,
  about 30 times a second; the server sends each viewer compact batches at rates set by distance
  and speed, and the viewer's game follows the curve every frame (walking, sprinting, cars,
  aircraft banking and rolling). `--smooth-sync 0` on the command line turns it off
  ([configuration](../hosting/configuration.md#command-line)).
- **Player states.** Ragdolls, deaths, swimming, climbing, falls, parachutes, scenarios and carries
  are sent with a player's movement and shown on every screen, late joiners included. A player stays
  in the world through a death, a respawn or a body change instead of vanishing for a while.

Both are capabilities a 0.2.43 client asks for; a 0.2.42 client keeps the old movement and sees no
states. While the server runs police (`[population.police]`), it grants the police capability, and
each 0.2.43 game then switches its own random police and dispatch off; without it the game's own
police stay.

## Pedestrians

```toml
[population]
enabled = true
classes = ["pedestrians"]          # absent: pedestrians only
models = ["2D0764B63AE0CB7E", "2A183FEB65E84A8C:4"]   # "<16 hex digits>[:outfits]"; required
peds_per_area = 32                 # 0-64, per area around players
spawn_min_m = 25                   # 5-200; spawned out of view, this far from players at least
spawn_max_m = 90                   # 10-250
owner_radius_m = 200               # 20-250; raised to reach the farthest spawn
despawn_after_s = 10               # 1-600: nobody near this long, they go
# seed = 1234                      # a fixed random seed (tests); 0 or absent: from the clock
# spots = ["120.5 -340.2 12.0"]    # fixed spawn points (demos, tests), server frame
```

`models` is the list the server picks from, each with the number of outfits it may choose among
(without a count, the character creator catalogue's outfits for the model). The Online preset lists
eight creator adults. Without `models` the server falls back to `[online] ambient_ped_models`; with
neither, `enabled = true` stops the server with "[population] enabled requires [population]
models".

Games that take part show no pedestrians of their own while population is on. The pedestrians are
invincible in this version.

## Traffic and parked cars

```toml
[population]
enabled = true
classes = ["pedestrians", "traffic", "parked"]
cars_per_area = 20                 # 0-32
parked_per_area = 20               # 0-48
car_spawn_min_m = 60               # 20-300
car_spawn_max_m = 180              # 40-400
cruise_min_mps = 9                 # 2-40: each car's cruise speed is picked in this range
cruise_max_mps = 15                # 2-60
driving_style = 786603             # the game's driving style flags
car_despawn_after_s = 10           # 1-600
car_models = []                    # 16 hex digit model keys; empty: the vehicle catalogue's ground cars
car_looks = []                     # vehicle looks ("SLOT:ITEM,..."); empty: each game keeps its own paint
road_spots = []                    # "x y z heading", added to the spots learned from players' driving
parked_spots = []                  # "x y z heading", added to the spots learned where players stop
```

The server picks each car's model, paint, driver (from `[population] models` and an outfit) and
cruise speed. Road spots are learned where players drive and kerb spots where they stop after
driving, so traffic appears where players have been. Parked cars stay put (dormant) until a player
gets in.

- **Getting in.** The player who enters or jacks a shared car becomes its owner at once; every
  other player sees the entering, the jacking and the ride. A jacked NPC driver gets out and flees
  for everyone.
- **Paint.** A car's first owner reports the paint its game gave it, and that paint wins for
  everyone ([Vehicle paint](#vehicle-paint)).
- **Rollback.** `classes = ["pedestrians"]` (or `enabled = false`).

## Police

```toml
[population.police]
enabled = false
ped_models = ["s_m_x_vc_policedispatch_00", "s_f_x_vc_policedispatch_00"]   # creator model names or 16 hex digits
vehicle_models = []           # vehicle catalogue names of police cars; empty: officers come on foot
units_per_star = 1            # 1-4 units per wanted star...
max_units = 4                 # 1-8 ...at most this many per wanted player
peds_per_unit = 2             # 1-4
spawn_min_m = 70              # 20-300
spawn_max_m = 160             # 30-400
spawn_every_s = 2             # 0.5-60
arrest = true                 # the server arrests: one of the player's officers next to them, on foot and still
arrest_radius_m = 3           # 1-10
arrest_hold_s = 3             # 1-30
```

Needs `[population] enabled = true`. While a player's wanted level (the server's shared level,
`[combat]`) is above 0, the server sends police units near that player. The wanted player's game
runs them (they chase that player) and everyone else sees them. With `vehicle_models`, a player
whose game runs server cars gets units in a car: an officer drives, the others ride along. While the
server runs police, each 0.2.43 game switches its own random police and dispatch off; with
`[population.police]` off (or an older client or server) the game's own police stay, so a wanted
player is never left without police. The arrest is the server's: one of the player's own officers
within `arrest_radius_m`, on foot and still, for `arrest_hold_s` ends the stars (`arrested`) and the
units retire; resources hear `sixm.police.arrested`. A wanted player sitting in a car is not
arrested. Officers are NPCs:
`msix.npcs.set_state` works on them too.

## NPC sites

A site is a named place with fixed NPCs (bank tellers and guards, a shop clerk, soldiers at a base)
that exist while any player is within its radius, the same for everyone, and go a while after the
last player left.

```toml
[[population.sites]]
name = "bank_downtown"             # unique, 1-64 bytes
instance = "world"                 # default
x = 120.5                          # the centre, server frame (stand there in game and type /where)
y = -340.2
z = 12.0
radius_m = 80                      # 10-1000: a player this close activates it
despawn_after_s = 30               # 1-3600
max_extras = 32                    # 0-64: NPCs resources may add while it is active
# ambient_models = ["s_m_x_aa_navycombat_00"]   # pedestrians spawned inside the radius use these (a military zone)

[[population.sites.npcs]]          # at most 48 per site
model = "s_f_x_aa_banktellermid_00"   # creator model name or 16 hex digits
outfit = "random"                  # or a number
x = 118.0
y = -338.5
z = 12.0
heading = 90.0                     # degrees, clockwise from +Y
behaviour = "stand"                # "stand", "guard", "wander", "wander:<m>" or "scenario:<hash>"
```

With `mode = "online"` write `[[population."sites+"]]` and `[[population."sites+".npcs]]`. From 0.2.46 that mode has people of its own at its shops, and the plus adds yours to them. Without it, yours replace them all.

The Online preset ships two commented-out placeholder sites (a bank and a military base): no real
coordinates are known yet.

### `msix.npcs` (Lua)

Permission `sixm.npcs`. Without `[population] enabled = true` every call raises
`population is off`. Reference: [msix.npcs](../reference/msix.npcs.md).

| Function | Does |
|---|---|
| `msix.npcs.sites()` | `{{name, instance, x, y, z, radius, active, npcs = {id, ...}}, ...}`: every site, whether a player is near, its NPC ids |
| `msix.npcs.list{site = "bank_downtown"}` | `{{entity, site, model, outfit, behaviour, state, x, y, z, heading, owner}, ...}`; no `site`: every site NPC |
| `msix.npcs.set_state{entity = id, state = "hands_up"}` | `normal`, `hands_up`, `cower`, `flee` or `dead`; every game applies it |
| `msix.npcs.spawn{site, model, outfit?, x, y, z, heading?, behaviour?}` | Adds an NPC at an active site (within its radius + 50 m); returns its entity id. It goes when the site deactivates |
| `msix.npcs.remove{entity = id}` | Removes a site NPC now (a fixed one returns when the site activates again) |
| `msix.npcs.near{session, radius}` | 0.2.46: the pedestrians on the street within 1-30 m of a player, nearest first, at most 8 |
| `msix.npcs.street_car{session}` | 0.2.46: the traffic or parked car the player drives, else `nil` |
| `msix.npcs.take_car{session, entity}` | 0.2.46: takes that car off the street for good, for its driver. `true` once: pay only then |

To let players talk to these people, see [Press E](press-e.md).

```lua
-- A holdup: the tellers put their hands up and the guards cower, for every player.
msix.on("acme.heist.started", function(e, info)
  if info.source ~= "acme.heist" then return end
  for _, npc in ipairs(msix.npcs.list{site = "bank_downtown"}) do
    msix.npcs.set_state{entity = npc.entity, state = npc.behaviour == "guard" and "cower" or "hands_up"}
  end
end)
```

Entity ids are the ids every player's game knows, so a page or event can name one. Tests stub the
functions: `s:stub("npcs.list", function(q) return {...} end, "sixm.npcs")`.

## Weapons

Other players see the weapon a player holds, where they aim, their shots and reloads. A 0.2.43
client sends its weapon state with its movement; the server checks it and forwards it.

```toml
[weapons]
enabled = true                # default
allowed = "any"               # or a list of weapon hashes: the others are shown holstered
deny = []                     # weapon hashes always shown holstered (logged as weapon_denied)
max_shots_per_second = 20     # shots above it are not shown (logged as weapon_fire_rate)
# [weapons.pellets]           # projectiles per shot, for the hit check (shotguns); default 1
# "0x12345678" = 8

[combat]
weapon_checks = "log"         # each hit is checked against the shooter's weapon state: "log" writes weapon_check
                              # lines, "off" skips it ("enforce" is not available yet and logs a warning)
aim_cone_deg = 45             # 5-180: a firearm hit within this of a fresh aim direction
```

A player under spawn or teleport protection is shown holstered. Some weapons may still show
holstered on other players' games until a later game-module update.

## Vehicle paint

Every player's game makes its own copy of a SixM car, and until 0.2.42 each game picked the car's
paint on its own. From 0.2.43 the server keeps one **look** per car and every 0.2.43 game puts it on:

- A look is `PRESET;SLOT:ITEM,SLOT:ITEM,...` (an optional kit preset, then up to 64 mod-item slots, 8
  hex digits each). `online.garage` saves personal vehicles' looks in this form.
- It comes from the car record's `metadata.look` (a resource may set it when it spawns a car;
  a personal vehicle's saved paint), otherwise from the first report of the driver's game. After that
  only the driver changes it (a paint shop, a mod menu), at most once every 2 s.
- Kit presets (a police or taxi version) are not applied yet: they show only in the game that
  applied them.

## Roll it back

Everything here can be switched off in `gameplay.toml` without a reinstall: `[population]
enabled = false`, `[population.police] enabled = false`, `[weapons] enabled = false`. Restart the
server after a change. A 0.2.43 server with population off behaves like 0.2.42 for pedestrians,
traffic and police.

## What is planned

- Pedestrians that react, fight and get hurt; scenarios for everyone.
- Native police dispatch for crews (several suspects), world events.
- Kit presets for shared cars; aircraft that bank and roll for others.
