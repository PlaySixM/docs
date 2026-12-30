# Superpowers and the superhero server

Players fly, jump over houses, throw cars and burn things with their eyes. Everyone near them sees it. This page gives you a server like that in three steps, and the settings and Lua functions behind it.

**Off by default.** Only a server that switches it on has powers. The official SixM Online server has none. You need server 0.2.47, and players need SixM 0.2.47.

**Tried in the game by one player:** flying, the costumes, slam, lift and throw, heat vision and the super jump. **[untested]** with a second player: what others see, and hitting another player.

## Your superhero server

**1.** Open `sixm-data/gameplay.toml`. Write this as the very first line, above everything else:

```toml
mode = "heroes"
```

**2.** Find `allowed = [` under `[player_commands]` and put the two commands at its start. You have no such list? Then skip this step. From 0.2.48 the server does it for you if the list is the one setup wrote; the log says so.

```toml
allowed = ["hero", "heroes",      # the rest of your list stays as it is
```

**3.** Restart the server.

**You should see** these lines in the log. The first one comes only once:

```text
{"event":"resource_added","resource":"powers.freeroam", ...}
{"event":"powers","enabled":true, ...}
```

Now join, press **F2** and pick a hero.

This mode is freeroam with heroes: cars, chat, people and traffic on the street. Races, homes, jobs and the other parts of SixM Online do not run in it. Your data stays. Take the line out again, and your server is what it was before.

Do you want only players who can see the powers? Under `[gameplay]`:

```toml
min_client_version = "0.2.47"
```

Without it, players with an older SixM can join too. They have no powers, and they see a flying player stand in the air.

## The heroes

| Hero | Can | Good to know |
|---|---|---|
| Paragon | Fly, jump, strength, heat vision | What a new player gets |
| Skyward | Fly, jump | The fastest: 65 m/s |
| Titan | Jump, strength | Jumps 35 m high |
| Emberline | Fly, jump, heat vision | 50 m/s |
| Dr Doom | Fly, strength, bolt, ward, cage, gate, storm, banish | From 0.2.49, not yet seen in the game. A green glow, 30 m/s |

Each hero has a costume for men and one for women. The page on **F2** changes the hero, the trail behind them, the costume, and switches the powers off and on. `/hero titan`, `/hero own` (your own clothes) and `/hero off` do the same.

**Charges:** up to three marks on the map. Press **E** at one to fly 1.5 times as fast for 60 seconds. They appear where players have walked, so an empty server has none at first.

## Keys

| | Keyboard | Controller |
|---|---|---|
| Take off, land | **J**, or **Space** twice | **A** twice |
| Fly | **W A S D**, the camera steers | Left stick |
| Up, down | **Space**, **Ctrl** | Right, left trigger |
| Faster | **Shift** | Press the left stick |
| Super jump | Hold **Space** at a jump | Hold **A** |
| Punch | Left mouse button, without a weapon | |
| Slam the ground | **X** | |
| Lift the car or person in front of you | **Z** | |
| Throw it, put it down | **Z**, **X** | |
| Heat vision | Hold **H** | |
| Hero pose | **K** | |
| Power wheel (bolt to banish): point with the mouse, let go | Hold **Q** | |
| Take that power and use it at once | **1** to **6** while Q is held | |
| The power before the last one | Tap **Q** | |
| Use the chosen power where the camera looks | **R** | |

Strength, heat vision and the powers of the wheel have no controller buttons yet. Whoever has one of the six powers of the wheel cannot take cover with **Q**. Is push to talk, the chat or the player list on Q or R? Then the wheel moves to **L** and the use key to **U**; the line at the bottom of the screen names the key that counts.

**F8 > Online > Heroes** (0.2.49) shows the same heroes as a list, with a controller too, also on a server without the mod menu.

## Bolt, ward, cage, gate, storm, banish

**From 0.2.49, for players with SixM 0.2.49. Not yet seen in the game.** One pool of 100 energy for all six; 7 come back each second.

| | What it does | Reach | Energy | Again after |
|---|---|---|---|---|
| Bolt | lightning from the hand to the first body on the line, then to two more within 8 m; throws people down, jolts cars and hurts their engine | 60 m | 14 | 0.9 s |
| Ward | a sphere for 10 s that takes every blow, bullet, bolt and fall until it has had `ward` points, then breaks; asked again: put away | self | 30 | 8 s after it ends |
| Cage | a ring of light, 7 m, 10 s: people of the street and cars inside stay inside | 40 m | 30 | 14 s |
| Gate | step out at the place aimed at | 150 m | 25 | 3 s |
| Storm | lightning out of the sky within 10 m of a place for 6 s, a stroke every 0.4 s; never its own hero | 60 m | 45 | 15 s |
| Banish | a person of the street goes through a portal and is gone for everybody; never a player, never a car | 40 m | 20 | 3 s |

- The player's game says where the player stands and what the middle of the screen is on. The server decides the rest: whether it
  may, whom it hits, how hard. A request that does not hold gets a short reason and nothing else.
- Bolt and storm hurt nobody super strength may not hit (see above). The first body stops a bolt, also one it may not hurt. A
  player is thrown down by them at most every 4 seconds, but hurt each time.
- Safe zones: no bolt, cage, storm or banishing out of one or into one. Ward and gate work everywhere.
- **A cage holds no players** unless `cage_players = true`, and never one who may not be hit. It holds only what a game runs that knows cages. Whoever is out,
  dead, lifted or has a player at the wheel is let go, not pulled back. At most 24.
- A blow a ward takes costs no health, throws nobody and is still a fight for PvP Protection. A death the player's own game reports stays a death.
- A gate is not a teleport for combat: no protection and no healing at the exit. The street there is filled as soon as it opens.
- Not in a vehicle, not in an arena, and (except the ward) not with something over the head.
- Everybody within 150 m sees them, also who comes later. All of it ends with its hero: death, another hero, another instance, leaving.

## Change it

Write only the lines you want to change. A table such as `[powers]` may appear only once in the file.

```toml
[powers]
enabled = true
allow = ["flight", "jump"]   # only these; leave it out for all of them (ten from 0.2.49)
safe_spawn_m = 60            # nobody is hit this close to a spawn point
glow = "2BE07A"              # 0.2.49: the colour of bolt to banish

[powers.hex]                 # 0.2.49: bolt, ward, cage, gate, storm, banish
players = true               # bolt and storm can hurt players
people = true
cars = true
cage_players = false         # true: a cage holds players too
damage = 20                  # a bolt, to a player
damage_people = 50
damage_cars = 120
ward = 150                   # what a ward takes before it breaks, 10 to 2000
gate_m = 150                 # how far a gate goes, 20 to 150

[powers.strength]
players = false              # cannot hit other players
people = true                # people on the street
cars = true                  # cars on the street
players_cars = false         # not the cars of players
damage = 25                  # to a player; 0: thrown, not hurt
force = 1.0                  # how far things fly, 0.25 to 1.5

[powers.heat_vision]
players = false
damage = 12                  # to a player, for each second

[[powers.safe]]              # one more place without strength and heat vision
x = 120.0
y = -340.0
z = 12.0
radius = 50

[resource_config."powers.freeroam"]
hero = "skyward"             # what a new player gets; "" = they pick one first
costumes = true              # false: everyone keeps their own clothes
```

A wrong value stops the server at start and says which one. PvP protection works here too: a protected player cannot be thrown or burned. The heroes themselves, with their speeds and costumes, are in `config.toml` of `powers.freeroam`.

## Powers on another server

**Everyone can fly, nothing else.** No resource is needed, and it works with and without a mode:

```toml
[powers]
enabled = true
everyone = ["flight", "jump"]
flight_mps = 40              # top speed, 5 to 80
jump_m = 15                  # 2 to 60
```

**The hero page on a server with `mode = "online"`.** Costumes are off here, because this mode has its own clothes:

```toml
[resources]
"start+" = ["powers.freeroam"]

[player_commands]
"allowed+" = ["hero", "heroes"]

[grants]
"powers.freeroam" = ["sixm.powers", "sixm.interact", "sixm.ui.send", "ui.methods", "ui.events", "commands.register", "world.read", "instances.read", "vehicles.read", "store", "timers"]

[powers]
enabled = true

[resource_config."powers.freeroam"]
costumes = false
```

## From your own script

Your resource needs the permission `sixm.powers`, and the server `[powers] enabled = true`.

```lua
-- Everyone who starts playing can fly.
msix.on("session.character_activated", function(e)
  msix.powers.grant({session = e.session, powers = {"flight", "jump"}, look = "storm", flight_mps = 60, jump_m = 20})
end)

msix.on("powers.hit", function(e)
  if e.kind == "player" then msix.log.info(e.session .. " hit " .. e.victim .. " with " .. e.power) end
end)
```

| Function | What it does |
|---|---|
| [`msix.powers.grant`](../reference/msix.powers.md#msixpowersgrant) | Gives powers: `"flight"`, `"jump"`, `"strength"`, `"heat_vision"`, and from 0.2.49 `"bolt"`, `"ward"`, `"cage"`, `"gate"`, `"storm"`, `"banish"` with the colour `glow`. `look` is the trail: `"none"`, `"sky"`, `"ember"` or `"storm"`. It answers `false` when powers are off, the player's SixM is too old or they are not in the world yet |
| [`msix.powers.revoke`](../reference/msix.powers.md#msixpowersrevoke) | Takes them away. A flying player is brought down, not dropped |
| [`msix.powers.get`](../reference/msix.powers.md#msixpowersget) | What a player has now |
| [`msix.powers.supported`](../reference/msix.powers.md#msixpowerssupported) | Whether this player can have powers; with `power = "bolt"` (0.2.49) that one |
| [`msix.powers.enabled`](../reference/msix.powers.md#msixpowersenabled) | Whether this server has them switched on |

Two events: `powers.changed` (`session`, `power`, `active`) when somebody takes off or lands, or a ward, cage, gate, storm or banishing begins or ends, and `powers.hit` (`session`, `power`, `entity`, `kind`, `victim`) for a hit.

A grant ends when the character stops playing or your resource stops. Give it again on `session.character_activated`, as above.

Want something to ride as well? Add the [hoverbike](hoverbike.md).
