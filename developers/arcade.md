# SixM Arcade

A minigame server: players choose a game, play it on a stage of their own in the sky, and come back to the lobby.

**In development.** We have played all 30 minigames in the real game, one person against AI players. A match with several real people is [untested]. It is off unless you choose it, and SixM Online does not have it.

## Switch it on

**1.** Make this the very first line of `sixm-data/gameplay.toml`:

```toml
mode = "arcade"
```

**2.** Restart the server. **You should see** this line in the log (once): `{"event":"resource_added","resource":"arcade.core", ...}`

**3.** Join and type `/arcade`. The menu also opens by itself a few seconds after a player joins.

In this mode there is nothing else in the open world: no traffic, no people on the street, no police and no cars of your own. Players have no mod menu, and nobody can hurt anybody in the lobby. Your data stays. Take the line out again, and your server is what it was before.

Players need SixM 0.2.48. A player with an older SixM can join, but is told to update before a match.

## What players do

| Command | What it does |
|---|---|
| `/arcade` | Opens the menu |
| `/arcade quick` | Quick play: a vote, then a match |
| `/arcade tour` | The Tour: five games in a row |
| `/arcade trapdoor` | Goes straight to one game |
| `/arcade join CODE` | Joins a private match |
| `/arcade leave` | Leaves the match |

There are 30 games for up to 12 players each: Trapdoor, Colour Call, Paint Run, Drop Quiz, Glass Row, Ring Out, Beam Sweep, Gap Wall, Skyline Run, High Tide, Tilt, Hot Case, Crown Run, Last Space, Scrapyard and more. AI players take the free places, with **(AI)** behind their name, so one person can play alone. There is no money and no rank to win.

When too many matches run at once, players wait in a line. Who comes first, plays first.

## Settings

These go into `gameplay.toml`. All of them are optional, and the values here are the ones you get without them.

```toml
[arena]
max_arenas = 24             # matches at one time, 1 to 64
max_ai = 48                 # AI players on the whole server, 0 to 128

[resource_config."arcade.core"]
solo_s = 12                 # a lobby with one person starts after this many seconds
lobby_s = 20                # with two or more
tour_games = 5

[resource_config."arcade.core".ai]
enabled = true
most_per_match = 7
most_in_all = 48            # no more than max_ai
level = "auto"              # "easy", "normal", "hard" or "auto"

[resource_config."arcade.core".queue]
max_matches = 12            # at one time; then players wait in a line
```

Do you want other numbers of players? `max` is people and AI players together, and `fill` is how many places AI players fill:

```toml
[resource_config."arcade.core".limits]
all = {max = 12, fill = 8}
derby = {max = 6, fill = 4}
```

Do you run your own mode? Then `[arena]` also needs `enabled = true`. Without it arenas are off.

## What is untested

**Tried in the game, one person with AI players (27 December 2026):** the lobby, the menu, the queue and all 30 minigames, on foot, with weapons and in cars.

**[untested]:**

- several real people in one match, over real connections;
- a full match of every game to its end: we played most of them for half a minute to a minute;
- a long evening on one server.

**What still looks odd:** a parachute prompt and a backpack while you fall, black bars when you don't press anything for half a minute, and names that show through walls.

Try it on a test server first, and tell us what breaks on the [Discord](https://discord.gg/playsixm).

## For people who write scripts

`msix.arena` makes an arena of your own: a private world with a stage of solid pieces, teams, weapons, cars and a match HUD. Permission: `sixm.arena`. It may still change in any release.

```lua
local stage

msix.commands.register("plate", "plate <session>: stand on a plate over the sea", function(args)
  local session = args[1]
  if not msix.arena.supported({session = session}) then return "You need SixM 0.2.48." end
  if not stage then
    stage = msix.arena.open({id = "plate", origin = {x = -1200, y = -1600, z = 420, heading = 0}}).arena
    msix.arena.build({arena = stage, pieces = {{id = 1, kind = "floor", x = 0, y = 0, z = 0, colour = "cyan"}}})
  end
  msix.arena.enter({arena = stage, session = session, at = {x = 0, y = 0, z = 0, heading = 0}})
  return "Up you go."
end)

msix.on("arena.fell", function(e, info)
  if info.source == "host" and e.arena == stage then msix.arena.leave({session = e.session}) end
end)
```

In the frame of the stage x is right, y is forward and z is up, in metres from `origin`. The place of a piece is the middle of its top. 

### Functions

| Function | What it does |
|---|---|
| `msix.arena.open{id, origin, kill_z?, time?, weather?, rules?}` | Makes a stage in a private world of its own. |
| `msix.arena.close{arena}` | Closes an arena. Everybody is back where they were. |
| `msix.arena.rules{arena, damage?, fall_damage?, shove?, cars_burn?, kill_z?}` | Changes the rules of an arena. |
| `msix.arena.build{arena, pieces, replace?}` | Adds solid pieces to the stage, 600 at most. |
| `msix.arena.set{arena, ids?, all?, state?, colour?, in_ms?, at_ms?}` | Changes the state or colour of pieces, now or a little later. |
| `msix.arena.move{arena, ids?, all?, motion, in_ms?, at_ms?}` | Makes pieces spin, slide or tilt. |
| `msix.arena.marks{arena, marks, to?}` | Draws gates, rings, beacons, arrows and walls. They are not solid. 96 at most. |
| `msix.arena.unmark{arena, ids?, all?, to?}` | Takes marks away. |
| `msix.arena.enter{arena, session, at, team?, colour?, frozen?}` | Brings a player in, with full health and their own weapons put away. |
| `msix.arena.place{arena, session, at, frozen_ms?}` | Puts a player somewhere on the stage, with the car they drive. |
| `msix.arena.freeze{arena, session?, on}` | Holds players still, or lets them go. Without a session: everybody. |
| `msix.arena.leave{session}` | Takes a player out, back to where they were, with their own weapons. |
| `msix.arena.loadout{arena, session?, weapons, armour?, health?}` | Gives exactly these weapons. An empty list: none. |
| `msix.arena.car{arena, session, model, at, colour?, locked?, strong?}` | Makes a car with the player in it. |
| `msix.arena.uncar{arena, session?}` | Takes the cars of the arena away. Without a session: all of them. |
| `msix.arena.push{arena, session, by, ragdoll_ms?}` | Throws a player, or the car they drive. |
| `msix.arena.pace{arena, session, factor}` | How fast a player walks and runs. |
| `msix.arena.spectate{arena, session, on}` | Lets a player who is out watch the others. |
| `msix.arena.trail{arena, session, on, colour?, length_m?, height_m?}` | A wall of light behind the car of a player. Who touches one: arena.cut. |
| `msix.arena.hud{arena, session?, top?, clock?, board?, goal?, banner?, toast?, count?, keys?}` | The words of a match on the screen. What you do not name stays; false takes a part away. |
| `msix.arena.state{arena}` | Where everybody is, in the frame of the stage. |
| `msix.arena.ai_add{arena, name, look?}` | A new AI player. It is not inside yet: use enter. |
| `msix.arena.ai_remove{session}` | Takes an AI player away. |
| `msix.arena.ai_do{arena, orders}` | Tells AI players what to do until you tell them something else. |
| `msix.arena.supported{session}` | Whether this player can be in an arena: arenas are on here and their SixM knows them. |
| `msix.arena.here{session}` | Whether this player stands in the world: their game has loaded and pages reach them. |

Every field: [`msix.arena`](../reference/msix.arena.md).

### Events

They come from the server: check `info.source == "host"`.

| Event | When | Fields |
|---|---|---|
| `arena.ready` | The player's game has built the stage and stands on it, or 15 s passed (then slow is true) | `arena`, `session`, `slow?` |
| `arena.step` | A player stands on another piece | `arena`, `session`, `piece`, `was` |
| `arena.fell` | A player fell below kill_z | `arena`, `session` |
| `arena.died` | A player died; killer is a session | `arena`, `session`, `killer?`, `weapon?`, `cause` |
| `arena.hit` | A player was hit by another one | `arena`, `session`, `by`, `damage` |
| `arena.shoved` | A player was shoved | `arena`, `session`, `by` |
| `arena.cut` | A player drove into a wall of light | `arena`, `session`, `by` |
| `arena.car_hit` | A player's car was rammed | `arena`, `session`, `by`, `speed` |
| `arena.car_lost` | A player's car is gone | `arena`, `session` |
| `arena.key` | A player pressed a key of the match HUD: "action" or "alt" | `arena`, `session`, `key` |
| `arena.left` | A player is out: reason "left", "closed", "quit" or "cannot" (their game could not build the stage) | `arena`, `session`, `reason` |
