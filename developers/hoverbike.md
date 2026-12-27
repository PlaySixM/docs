# Hoverbike

A bike that flies, with homing rockets and flares. Everyone near sees the same flight, rockets and explosions.

**Off by default.** Only a server that switches it on has it. The official SixM Online server does not. You need server 0.2.47, and players need SixM 0.2.47.

**Tried in the game by one player, with 0.2.47:** flying, rockets, flares and landing. **[untested]:** a second player, and a controller.

**New in 0.2.48 [untested in the game]:** a model of our own without wheels, and even movement at any frame rate. SixM brings the model along; players download nothing from your server. Players need SixM 0.2.48 to see it.

## Add it to your server

**1.** Download the [SixM starter resources](https://github.com/PlaySixM/resources): **Code > Download ZIP**. Copy the folder `resources/example.hoverbike` into the `sixm-data/resources` folder of your server.

**2.** Put this in `gameplay.toml`:

```toml
[hoverbike]
enabled = true
```

**3.** Find `[grants]` in the same file and add this line under it. No `[grants]` in your file? Then write that line above it first.

```toml
"example.hoverbike" = ["sixm.hoverbike", "world.read", "instances.read", "commands.register"]
```

**4.** Find `allowed = [` under `[player_commands]` and add `"hoverbike"`. Does your file begin with `mode = "..."`? Then also start the resource:

```toml
[resources]
"start+" = ["example.hoverbike"]
```

**5.** Restart the server. **You should see** `{"event":"hoverbike","enabled":true, ...}` in the log.

In the game, `/hoverbike` puts you on one. It replaces the one you had before.

## Keys

| | Keyboard | Controller [untested] |
|---|---|---|
| Forward, back | **W**, **S** | RT, LT |
| Turn | **A**, **D** | Left stick |
| Up, down | Left **Shift**, left **Ctrl** | Left stick back, forward |
| Brake in the air | **Space** | A |
| Boost | **Q** | Press the left stick |
| Sink to the ground | **X** | D-pad right |
| Fire a rocket | Left mouse button or right **Ctrl** | RB |
| Homing on, off | **R** | Press the right stick |
| Flares | **G** | B |

The bike has no wheels and always hovers while somebody sits on it. Climb or boost to stop sinking. To shake off a homing rocket: use flares, or brake hard just before it arrives. Flying faster does not help.

## Change it

All of these are optional. The values here are the ones you get without them.

```toml
[hoverbike]
enabled = true
top_speed_mps = 60       # 15 to 75
max_bikes = 16           # on the server at once, 1 to 64
rockets = true           # false: a bike without weapons
homing = true            # false: straight rockets only
rocket_count = 20
cooldown_s = 1           # between two rockets
reload_s = 30            # from empty to full
lock_range_m = 300
flares = true
flare_count = 20
damage_players = 70      # in the middle of the blast; 0: hurts nobody
damage_vehicles = 450    # an engine has 1000; 0: no damage
street_cars = true       # cars on the street can be hit
street_people = true     # people on the street can be hit
safe_spawn_m = 40        # no rockets this close to a spawn point

[[hoverbike.safe]]       # one more place without rockets
x = -100.0
y = 200.0
z = 30.0
radius = 80
```

A rocket counts as a weapon: PvP off, PvP protection and the protection after a respawn all work.

`idle_despawn_s` (an empty bike goes away after 120 seconds) and `players_may_refill` (`/hoverbike-refill` gives full rockets) are in `config.toml` of `example.hoverbike`.

## From your own script

The example gives a bike to everyone who asks. To sell it, or keep it for one job, check that first and then spawn it yourself. Permission: `sixm.hoverbike`, and `instances.read` for the line that finds the player's world.

```lua
local world = msix.instances.of({character_id = character}).instance
local bike = msix.hoverbike.spawn({character_id = character,
  location = {x = 120.0, y = -45.0, z = 32.0, heading = 90.0, world = world}})   -- all five are needed
```

| Function | What it does |
|---|---|
| [`msix.hoverbike.enabled`](../reference/msix.hoverbike.md#msixhoverbikeenabled) | Whether this server has hoverbikes switched on |
| [`msix.hoverbike.spawn`](../reference/msix.hoverbike.md#msixhoverbikespawn) | A bike with that character on it. The answer is `{vehicle_id, generation}`, as for any vehicle |
| [`msix.hoverbike.status`](../reference/msix.hoverbike.md#msixhoverbikestatus) | `{entity, rockets, flares}` of the bike the player rides, or `nil` |
| [`msix.hoverbike.refill`](../reference/msix.hoverbike.md#msixhoverbikerefill) | Sets how many rockets and flares are left. Without numbers: full |

Two events: `hoverbike.fired` (`session`, `entity`, `target`, `rockets`) and `hoverbike.hit` (`session`, `victim`, `entity`, `kind`, `damage`).

The server needs a vehicle list with the `pulsebike` in it. Every server set up with the SixM server package has one.
