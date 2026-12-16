# Upgrading to SixM 0.2.41

What changes for server owners and resource developers between SixM 0.2.40 and 0.2.41. A server set
up by mode (`mode = "online"`, `"freeroam"` or `"roleplay"`) gets the new grants, player commands and
settings from the mode; read on if your `gameplay.toml` lists its own.

## Grants

The built-in modes and the online preset grant more to three resources. A `gameplay.toml` with its
own `[grants]` for them must add these, or the new features answer that they cannot:

| Resource | Add | For |
|---|---|---|
| `online.chat` | `world.read`, `instances.read`, `vehicles.read`, `sixm.players.spectate`, `timers`, `characters.data` | The [player actions](sixm-online.md#player-actions-onlinechat): waypoint at any distance, nearest player, teleport, spectate, Block Teleports |
| `online.social` | `instances.read` | The other players of your session on your map (never players of another session) |
| `online.homes` | `ui.methods`, `instances.read`, `instances.manage` | The apartment's inside, guests and the doorbell (F8 methods and the owner's private instance) |

`online.chat`'s grant in full:

```toml
[grants]
"online.chat" = ["sessions.read", "sixm.ui.send", "sixm.players.status", "commands.register", "world.read", "instances.read",
                 "vehicles.read", "sixm.players.spectate", "timers", "characters.data"]
```

## Player commands

The `online` mode allows `home-inside`, `home-invite`, `home-knock`, `home-letin`, `home-leave`,
`home-kick` and `home-measure` (`online.homes`). Add them to your own `[player_commands] allowed`
list if you keep one. The player actions are F8 methods and need no entry there.

## Settings

| Where | What changed |
|---|---|
| `[combat] respawn_home_first` | New, `false` by default and `true` in the `online` mode and preset: a dead character comes back at its home's door (not in a race or mission). Needs `respawn_at_home` on |
| `[combat] rewind_ms` | New, 500: hits are judged against where the victim was up to this long ago (lag compensation; 0 turns it off) |
| `online.homes` `home_spawn_default` | New, `true`: characters start at their apartment's door unless their player turned Start at Home off. A choice made before 0.2.41 is kept |
| `online.chat` `locate_players`, `teleport_to_players`, `spectate_players` | New, `true`; the `roleplay` mode sets all three to `false`. A roleplay-style mode of your own should do the same |
| `online.races` and `online.missions` `[abandon]` | New, on: a player far from the route is warned and then leaves ([Leaving the route](sixm-online.md#leaving-the-route-abandon)) |
| `online.social` `player_blips` | New, on: the other players of your session on the map |
| Vehicle catalogue `seats` | Not new, now documented: the capacity, driver included, 1 to 16 ([Vehicle seats](api-reference.md#vehicle-seats)) |

## For resource developers

- **`msix.players.spectate{session, target?}`** (permission `sixm.players.spectate`): what one
  player's game streams follows another player of the same instance. See the
  [scripting reference](../reference/msix.players.md).
- **`online.players.list`** rows carry each player's `session` (what the player actions name) and
  `blocked`; the `online.chat` page event carries `earlier` for the recent lines a joining player is
  sent.
- **`sixm-server --new-resource <id> --ui`** writes `ui/<page>/api.json` and `[client] ui` in
  `resource.toml`, so the generated page is sent to players and can call its method as generated.
- **Events the game understands:** `online.player.waypoint`, `online.player.teleport` and
  `online.player.spectate` ([Player actions](sixm-online.md#player-actions-onlinechat)). Every SixM
  map blip shows a name on hover, taken from its `kind`.
- **Vehicles:** players ride together as passengers in every game that shows the car. A driver's
  game puts its car back in step after the server refused its samples, and a driver whose game
  stops sending them loses the seat after 15 s (60 s while the car may still be loading). In a race
  or mission the server refuses a car's jump of more than 300 m.

## For players (the 0.2.41 launcher)

- **Chat:** Y shows the chat history (the last 100 lines and your last 30 messages, Up recalls
  them); Page Up and Page Down scroll it; a new player sees the last 20 lobby lines; long lines and
  notifications wrap. The chat is logged on your PC under `%LOCALAPPDATA%\SixM\logs`
  (`chat-YYYY-MM-DD.log`, the newest 14 days).
- **Map:** other players of your session are on the map; every SixM blip has a name on hover; the
  legend has a Free Roam section.
- **Compatibility hosts:** a build of a supported compatibility host that SixM has not tested yet
  is allowed with a warning, and Prepare works from the host's installed folder: the launcher asks
  for the release ZIP only when a file cannot be found or checked, and names the file.
