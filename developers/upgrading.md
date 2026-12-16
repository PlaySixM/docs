# Upgrading to SixM 0.2.42

What changes for server owners and resource developers between SixM 0.2.40, 0.2.41 and 0.2.42. A
server set up by mode (`mode = "online"`, `"freeroam"` or `"roleplay"`) gets the new grants, player
commands and settings from the mode; read on if your `gameplay.toml` lists its own.

## From 0.2.41 to 0.2.42

0.2.42 brings cash from NPCs, a pool prompt with auto-start and pool hall doors, apartments in the
current game build's own safehouses, six races with a start gate and grid (vehicle races on), and
smoother players at speed. It also contains every 0.2.41 hotfix (0.2.41.1 to 0.2.41.7, below).

### Updating a 0.2.41 server

Automatic. 0.2.42 has three numbers, which a 0.2.41 server reads: the Linux installer's hourly timer
updates it while nobody is playing, Windows and Pterodactyl at the next start. The world
(`sixm-data`: database, configuration, resources and TLS identity) is kept and backed up first, so
players join with the same address and key.

| Platform | Update | Once, recommended |
|---|---|---|
| [Linux installer](../hosting/linux.md) | Automatic, or `sudo sixm update` (disconnects players) | Nothing |
| [Pterodactyl](../hosting/pterodactyl.md) | **Restart** with Auto Update on, or **Reinstall** | Import the new [egg](../hosting/egg-sixm.json) over the old one: hotfix versions after 0.2.42 (`0.2.42.1`) have a fourth number, which an older egg's installer refuses |
| [Windows](../hosting/windows.md) | Restart `start.cmd` | Nothing |
| [Docker](../hosting/docker.md) | The image is not published yet | |

**Your data folder's resources.** An update replaces the server program, not `sixm-data`. A server
set up from the preset runs the resources copied into `sixm-data/resources` at setup, so it keeps
the 0.2.41 versions until you copy the new ones. NPC loot and the smoother movement work at once;
for the rest:

1. Back up `sixm-data/gameplay.toml` and the four folders below.
2. Replace `online.activities`, `online.homes`, `online.pool` and `online.races` in
   `sixm-data/resources/` with the folders of the same name from the new server's
   `presets/freeroam/resources/`. Copy back any `config.toml` edits of your own.
3. In `sixm-data/gameplay.toml` add `"store"` to the `"online.homes"` grant, and set
   `vehicles_enabled = true` under `[resource_config."online.races"]` for vehicle races.
4. Restart the server. `resource info online.homes` shows `1.4.0` and `store` granted.

The new creator (more people, clothing pieces and tattoos) needs the new `online.creator`, its
`config.toml`, the appearance catalogue file next to `gameplay.toml` and the creator model list in
`gameplay.toml` together: a new data folder has them. A new install gets everything.

### Players

Players need the 0.2.42 launcher for the pool prompt, the race start gate and grid, NPC loot and the
server's cash on the HUD. Older clients still join and play: they miss those, are never credited for
loot, and keep the old 10 m/s movement bound. `min_client_version = "0.2.42"` (or
`--min-client-version 0.2.42`) refuses them with "Update required" once the launcher is out. A
0.2.42 client on a 0.2.41 server sees the 0.2.41 features.

### Grants

| Resource | Add | For |
|---|---|---|
| `online.homes` | `store` | Points a surveyor records with `/home survey` are kept across restarts. Without it they last until the next restart |

### Settings

| Where | What changed |
|---|---|
| `gameplay.toml [combat.loot]` | New: cash a player picks up from an NPC they killed becomes SixM cash, within `max_per_pickup` (2000), `max_per_hour` (10000) and `max_per_day` (50000). On with these defaults wherever `[combat]` is on, even without the table, so an updated server credits loot at once; `[combat.loot] enabled = false` turns it off. See [configuration](../hosting/configuration.md#combatloot-cash-from-npcs-0242) |
| `--join-wait-ms <1000-600000>` | New, default 120000: a client that joined may stay silent this long before its first message (a slow game start no longer drops the player). Connections that never say hello still close after 5 s |
| `--fast-motion-mps <10-60>` | New, default 60: a 0.2.42 player the game moves faster than 10 m/s (a car the server did not spawn, a long fall) is followed smoothly instead of jumping every 3 s. `10` keeps the old bound |
| `online.races` `vehicles_enabled` | `true` in the `online` mode and the preset (was `false`). A `gameplay.toml` with `[resource_config."online.races"] vehicles_enabled = false` keeps only the foot race |
| `online.races` `start_grid` | New, `true`: racers near the start are placed on a grid behind the start line at the countdown |
| `online.races` races | Six races built from positions driven in game, each run with the flow of traffic: `marina-dash` (foot), `marina-loop`, `north-sprint`, `west-straight`, `marina-northside`, `southern-highway`. Per race `start.heading` and `description` are new |
| `online.pool` | New: `auto_start`, `auto_start_radius_m`, `auto_start_countdown_s`, `auto_start_cooldown_s`, `auto_start_max_speed_mps`; `doors`, `door_radius_m`, `unsurveyed_doors`, `door_label` and per table `entrance`, `inside`, `interior`, `door_surveyed`; `surveyors` |
| `online.homes` `[[interiors]]` | Replaced (`online.homes` 1.4.0): the insides are now the game's own safehouses (`y-hotel-suite`, `vc-heights-apartment`, `starlet-motel-room`, `key-lento-house` and others). The Y Hotel suite is measured, so Rico Huxley and Banner can be entered; the other insides wait for `/home survey` (their apartments offer the street door until then). `hotel-room` and `sky-flat` are gone. An interior may give its game name hash as `hash` instead of `name`, and `source` / `entrance_source` say where a point came from |

### Player commands

| Command | Who | Does |
|---|---|---|
| `pool no` | Everyone | No to the auto-start countdown, and no auto-start for `auto_start_cooldown_s` |
| `pool survey [<table> entrance\|inside\|clear\|go]` | `online.pool` surveyors | Where you stand against the nearest table and its door; record its entrance or inside where you stand (kept in the store); forget them; go in through its door |
| `home survey [list \| <id> entrance\|inside\|wardrobe\|parking\|clear\|go]` | `online.homes` surveyors | Where you stand; the status of every apartment and interior; record a point where you stand (at once for everyone, kept in the store); forget; go into an interior |

Both are subcommands of `pool` and `home`, which the `online` mode already allows. `home-measure`,
`home-try` and `home-check` remain.

### Console

- `pool-table doors` lists the pool hall doors; `pool-table door <id> entrance|inside <session>`
  records one where that player stands, `pool-table door <id> clear` forgets it.
- `home-survey list | <id> entrance|inside|wardrobe|parking <session> | <id> clear` does what
  `/home survey` does, for operators.

### For resource developers

- **`online.activities` 1.3.0** has the export `activity_of(character_id)`: the instance id of the
  activity the character is in, or `nil`. A type resource asks it before it offers its own activity
  (`online.pool`'s auto-start never pairs a player who is in a race or mission). Like the other
  exports it answers resources listed in `type_resources` only. The SDK's `lua/sixm_online.lua`
  annotates the SixM Online exports.
- **Events to the game** (from the online resources, for page and client authors):
  `online.pool.near {table, name, state, waiting?, auto?}` to every player near a known table;
  `online.pool_door` with the nearest pool hall door; `online.race.grid {race_id, slot, x, y, z,
  heading}` at the first countdown; `online.race.lobby` also carries `start`, `start_aim`, `first`,
  `description` and `length_m`; `online.race.checkpoint` carries `from` and `finish`. The page
  method `online.pool.decline` is the F8 "Not Now".
- **NPC loot** is credited by the server itself, as an economy grant with the actor
  `server:npc-loot` and the reason "cash picked up from an NPC", so it shows in the character's
  ledger like any other grant. Resources need no change. `player.combat` tells the game `loot: true`
  where it is on.
- The player count a status query and the launcher show includes players who are dead or
  respawning (0.2.41 counted them out for a moment).

### Log lines

| `event` | Says |
|---|---|
| `npc_loot` | A wallet rise and what the server did with it (`outcome`: `credited`, `partly`, `capped`, `too-large`, `no-kill`, `no-kill-data`, `from-zero`, `duplicate`, `totals-unknown`, `refused`) |
| `npc_loot_reset` | A new wallet baseline (`why`) |

The start-up log has one `homes:` line per apartment: its door, its inside, and whether it is
`OFFERED`.

## The 0.2.41 hotfixes in 0.2.42 (0.2.41.1 to 0.2.41.7)

These fixes reached the official SixM Online server as 0.2.41.1 to 0.2.41.7 hotfixes. A community
server gets them with 0.2.42. Grants are unchanged.

### Settings

| Where | What changed |
|---|---|
| `gameplay.toml [gameplay] min_client_version`, `--min-client-version` | New: the oldest SixM release that may join, e.g. `"0.2.41.7"`. Older clients, and 0.2.41 and earlier (they name no release), are refused with "Update required ... Restart SixM to update."; the launcher shows it before starting the game. Off by default |
| `--snapshot-hz <10-120>` | New: how often the 16 nearest players and the vehicles within 150 m of each player are sent, default the simulation rate (20). Everything else in view stays at 10 Hz. `10` restores the 0.2.41 behaviour |
| Vehicle catalogue `metadata.air` | New: `"metadata": {"air": true}` streams a model as an aircraft (within `[vehicles] air_stream_radius_m`, sent every tick it moves) whatever its `category`. The package's catalogue sets it on `lazer` |
| Vehicle catalogue `max_speed_mps` | No longer refuses a driver. See Vehicles below |
| `vehicles.freeroam` `target_slack_m` | New, 20: extra reach for `getin` when the game names the car the player already sits in |
| `online.homes` `[[interiors]]` | New (`online.homes` 1.3.0): a catalogue of apartment insides that an apartment names with `interior = "<id>"` (its own `[homes.interior]` still works). Its candidates were replaced in 0.2.42 (above) |
| Character creator | `ag_beu_player01_m_00`, `ag_beu_player03_m_00` and `ag_beu_player02_f_00` are no longer offered (they cannot run). A character saved with one of them is asked to make a new look |

### Player commands

The `online` mode also allows `home-try` and `home-check` (`online.homes` surveyor tools; they check
`surveyors` themselves). Add them to your own `[player_commands] allowed` list if you keep one.

### Console

- `restart notice <minutes, or 90s> [reason]` tells every player the server restarts: now, 1 minute
  and 10 seconds before, and at zero. It restarts nothing; you restart the server at zero (`sudo sixm
  restart --in 5` does both). `restart notice cancel|status`, `restart reason <text>`.
- When the server stops, every connected player is told why (the notice, the reason, or "The server
  is restarting. Reconnect in a minute.").
- A server without a console reads commands from `operator-commands.txt` in the data folder, one per
  line, within a second, and deletes it ([configuration](../hosting/configuration.md#console-commands)).
- `sixm announce`, `sixm restart --in N [--reason ...]` and `sixm update --in N` on the Linux installer.

### Vehicles

- **No speed refusals.** A driver's samples are never refused for speed, in the open world or in a
  race or mission. A jump no driving explains (a teleport, a respawn, a stall) moves the car there
  as a relocation instead of freezing it. The 0.2.41 rule that refused a car's jump of more than
  300 m in a race or mission is gone: a race resource that relied on it must check positions itself.
- **Smoother at speed.** A vehicle over 30 m/s goes out every tick it moved, and the players riding a
  vehicle you see stay in your view at any distance.
- **Cars outlive their spawner.** `msix.vehicles.spawn_driven{..., bound = false}` keeps a car when
  its character stops playing (another player may drive on); it still goes once it stood empty for
  `idle_despawn_s`. `vehicles.freeroam` uses it: a car another player drives off with is marked
  `metadata.taken_by` and is no longer its spawner's, so their next `spawncar` or `dv` leaves it.
  `online.freeroam`'s `lock-car`, `unlock-car` and `repair-car` act only on your own car.
- **Clearer answers.** The `spawncar` cooldown says how many seconds are left; `getin` naming a car
  that moved off says how far it is.
- **Planes and helicopters** can be spawned from F8 > Vehicle Spawner (0.2.41.7 launcher).

### Players

A player whose game puts them more than 30 m from where the server has them (a teleport, F8 Teleport
to Player, an apartment door) is moved there by the server, so others see them at the destination
and they see the players there. It needs a 0.2.41.4 or newer client; it is refused while the player
is dead or seated in a server vehicle, for a gap under 20 m, or within 3 s of the last one.

### Log lines

| `event` | Says |
|---|---|
| `player_relocated` | The server moved a player where their game put them (`jump_m`, `instance`) |
| `player_relocation_refused` | It did not (`reason`) |
| `vehicle_relocated` | A car was moved where its driver's game had it (`jump_m`, `by` = `client` or `server`, `activity` = in a race or mission, `refused`) |
| `vehicle_spawned`, `vehicle_despawned` | Every spawn and despawn (`vehicle_id`, `model`, `reason`, position) |
| `net_stats` | After each `server_stats`: snapshot rate, messages, bytes and socket writes per second, status queries per second, `tick_late_max_ms`, `loop_max_ms` |

## From 0.2.40 to 0.2.41

### Grants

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

### Player commands

The `online` mode allows `home-inside`, `home-invite`, `home-knock`, `home-letin`, `home-leave`,
`home-kick` and `home-measure` (`online.homes`). Add them to your own `[player_commands] allowed`
list if you keep one. The player actions are F8 methods and need no entry there.

### Settings

| Where | What changed |
|---|---|
| `[combat] respawn_home_first` | New, `false` by default and `true` in the `online` mode and preset: a dead character comes back at its home's door (not in a race or mission). Needs `respawn_at_home` on |
| `[combat] rewind_ms` | New, 500: hits are judged against where the victim was up to this long ago (lag compensation; 0 turns it off) |
| `online.homes` `home_spawn_default` | New, `true`: characters start at their apartment's door unless their player turned Start at Home off. A choice made before 0.2.41 is kept |
| `online.chat` `locate_players`, `teleport_to_players`, `spectate_players` | New, `true`; the `roleplay` mode sets all three to `false`. A roleplay-style mode of your own should do the same |
| `online.races` and `online.missions` `[abandon]` | New, on: a player far from the route is warned and then leaves ([Leaving the route](sixm-online.md#leaving-the-route-abandon)) |
| `online.social` `player_blips` | New, on: the other players of your session on the map |
| Vehicle catalogue `seats` | Not new, now documented: the capacity, driver included, 1 to 16 ([Vehicle seats](api-reference.md#vehicle-seats)) |

### For resource developers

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

### For players (the 0.2.41 launcher)

- **Chat:** Y shows the chat history (the last 100 lines and your last 30 messages, Up recalls
  them); Page Up and Page Down scroll it; a new player sees the last 20 lobby lines; long lines and
  notifications wrap. The chat is logged on your PC under `%LOCALAPPDATA%\SixM\logs`
  (`chat-YYYY-MM-DD.log`, the newest 14 days).
- **Map:** other players of your session are on the map; every SixM blip has a name on hover; the
  legend has a Free Roam section.
- **Compatibility hosts:** a build of a supported compatibility host that SixM has not tested yet
  is allowed with a warning, and Prepare works from the host's installed folder: the launcher asks
  for the release ZIP only when a file cannot be found or checked, and names the file.
