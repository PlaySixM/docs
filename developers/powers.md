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

Strength and heat vision have no controller buttons yet.

## Change it

Write only the lines you want to change. A table such as `[powers]` may appear only once in the file.

```toml
[powers]
enabled = true
allow = ["flight", "jump"]   # only these; leave it out for all four
safe_spawn_m = 60            # no strength or heat vision this close to a spawn point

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
| [`msix.powers.grant`](../reference/msix.powers.md#msixpowersgrant) | Gives powers: `"flight"`, `"jump"`, `"strength"`, `"heat_vision"`. `look` is the trail: `"none"`, `"sky"`, `"ember"` or `"storm"`. It answers `false` when powers are off, the player's SixM is too old or they are not in the world yet |
| [`msix.powers.revoke`](../reference/msix.powers.md#msixpowersrevoke) | Takes them away. A flying player is brought down, not dropped |
| [`msix.powers.get`](../reference/msix.powers.md#msixpowersget) | What a player has now |
| [`msix.powers.supported`](../reference/msix.powers.md#msixpowerssupported) | Whether this player can have powers |
| [`msix.powers.enabled`](../reference/msix.powers.md#msixpowersenabled) | Whether this server has them switched on |

Two events: `powers.changed` (`session`, `power`, `active`) when somebody takes off or lands, and `powers.hit` (`session`, `power`, `entity`, `kind`, `victim`) for a hit.

A grant ends when the character stops playing or your resource stops. Give it again on `session.character_activated`, as above.

Want something to ride as well? Add the [hoverbike](hoverbike.md).
