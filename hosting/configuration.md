# SixM server configuration reference

A SixM server's world lives in one **data directory** (`sixm-data` from setup). This page
describes what is in it and every setting the freeroam preset uses. Settings that are not
listed keep their defaults. This page describes the SixM 0.2.49 server.

## The data directory

| Path | Contents | Edit? |
|---|---|---|
| `server.toml` | Identity, name, player limit, network, access, logging, management API | Yes. `start` rewrites name, description, `max_players`, port and address when given |
| `gameplay.toml` | Accounts, the realm, resources and grants, player commands, UI, world, vehicles | Yes, then restart |
| `operators.toml` | [Operators](operators.md): SixM accounts with a role, set in the console or by the website team | Usually through `operator set`. By hand only while stopped |
| `resources/<id>/` | Lua resources, one folder each with `resource.toml` | Yes. `resource refresh` / `resource ensure <id>` load changes without a restart |
| `vehicle-catalogue.json`, `runtime-capabilities.json`, the appearance catalogue | Catalogues of real game models and capabilities the SixM client supports | No: only list real game assets the client reports |
| `PRESET`, `tls-pin.txt` | The preset name and the current TLS pin (written by setup) | No |
| `JOIN.txt` | What players enter in the launcher: address, port, TLS key (written when the server is up) | No |
| `backups/` | `state/` as it was before each automatic update, the newest three | Restore by hand while stopped |
| `state/` | `gameplay.db` (the world), `tls/` (the TLS identity), backups, run state | Never by hand. Back it up while the server is stopped |
| `logs/`, `crashes/` | Logs and crash reports | Read only |

## Command line

`start.sh` and `start.ps1` run `sixm-server` with `--data <dir> --bind <address> --port <port>`
from `server.toml`, the flags in `presets/freeroam/launch.args`, `--diagnostics-ms 60000`, and
`--console 1` unless you pass `--no-console` / `-NoConsole`. The launch flags are the official
server's:

| Flag | Meaning |
|---|---|
| `--transport tcp` | TCP transport (TLS 1.3 on top) |
| `--tls required` | Every connection uses TLS. SixM accounts need it: join tokens are bound to the server's key |
| `--require-account-status 1` | A banned or locked SixM account cannot join |
| `--require-runtime-ready 1`, `--require-spawn-target 1` | A player joins once their game reports a ready runtime at the spawn |
| `--marina-spawns 1`, `--world-id 7001`, `--spawn-x/-y/-z/-heading` | The shared marina spawn and its world frame. These values are fixed: the server refuses other ones with marina spawns |
| `--allow-hosts <hosts>` | The game hosts the SixM client supports. Keep the preset's value |

Other useful flags (pass them after `--` to `start.sh`, or with `-ExtraArgs` on Windows):

| Flag | Meaning |
|---|---|
| `--hz <10-120>` | Simulation rate, default 20 |
| `--snapshot-hz <10-120>` | How often the 16 nearest players and the vehicles within 150 m of each player are sent, default the simulation rate. Everything else in view is sent at 10 Hz. `10` sends everything at 10 Hz, as before 0.2.41.7 |
| `--diagnostics-ms <ms>` | Interval of `server_stats` lines, 0 to turn them off. From 0.2.41.7 each is followed by a `net_stats` line: snapshot rate, messages, bytes and socket writes per second, status queries per second, the latest tick start (`tick_late_max_ms`) and the longest loop pass (`loop_max_ms`) in the interval |
| `--min-client-version <release>` | Refuse clients older than this SixM release with "Update required" (0.2.41.7; wins over `min_client_version` in gameplay.toml) |
| `--join-wait-ms <1000-600000>` | 0.2.42: how long a client that has joined may stay silent before its first message, default 120000 (2 minutes), so a player whose game is still loading keeps their place. A handshake step may take 30 s; a connection that never says hello still closes after 5 s. Earlier servers closed any silent connection after 5 s |
| `--smooth-sync 0` | 0.2.43: without it (the default) the server grants smooth movement for 0.2.43 clients (each movement carries the game's position and velocity about 30 times a second, compact pose batches, and send rates per viewer by distance and speed, so others are drawn every frame). With `0` it grants none of it: players move as in 0.2.42. Older clients never get it |
| `--fast-motion-mps <10-60>` | 0.2.42: how fast a player's own movement may move them on the server, default 60. A player the game moves faster than 10 m/s (a car, bike or boat the server did not spawn, a long fall) is followed smoothly instead of crawling at 10 m/s and jumping 30-85 m every 3 s. `10` keeps the 10 m/s bound of earlier releases. A teleport already takes a player anywhere, so no position becomes reachable that was not before. Clients older than 0.2.42 keep the old bound |
| `--stop-file .sixm-stop-<32 hex>` | Stop gracefully when this file appears in the data directory (Windows `-StopFile`) |

## Start settings and environment variables

`start.sh` / `start.ps1` take these as options or from the environment (options win). Name,
description, player limit, port and address are saved to `server.toml` before the start;
`--configure` / `-Configure` saves them without starting.

| Option | Variable | Meaning |
|---|---|---|
| `--data` / `-Data` | `SIXM_DATA` | The data directory. Default: `sixm-data` next to the server folder |
| `--name`, `--description` | `SIXM_NAME`, `SIXM_DESCRIPTION` | `[server] name`, `description` |
| `--max-players` / `-MaxPlayers` | `SIXM_MAX_PLAYERS` | `[server] max_players` |
| `--port`, `--address` | `SIXM_PORT`, `SIXM_ADDRESS` | `[network] port`, `address` |
| `--public-address` / `-PublicAddress` | `SIXM_PUBLIC_ADDRESS` | The address the join block shows. Default: from the panel, the bind address or the route table; nothing is sent anywhere to find it |
| | `SIXM_PUBLIC_PORT` | The port the join block shows (a container, when the published port differs) |
| `--no-update` / `-NoUpdate` | `SIXM_AUTO_UPDATE=0` | No update check before the start |
| | `SIXM_VERSION` | `latest` (default) or an exact version: the start moves to it |
| | `SIXM_DOWNLOADS` | Where updates come from. Default `https://downloads.sixm.win/server`; a mirror with the same layout works |
| | `SIXM_REGISTRATION_ID`, `SIXM_REGISTRATION_KEY` | A sixm.win registration, so the launcher lists the server (Docker, the Pterodactyl egg's Registration variables). Saved in `state/registration.json`; see [Registration](registration.md) |

### Auto-update

Before each start the script reads `latest.txt` from the downloads (10 s limit). When a newer
version is there, or `SIXM_VERSION` names another one, it downloads the archive and its
`.sha256`, checks both and every file in `SHA256SUMS`, archives `state/` to `backups/`, moves the
server folder's contents to `<folder>.previous` and puts the new version in the same folder, then
runs the new start script with the same options. Any failure (no network, a checksum, a locked
file) keeps the current version and starts it, with one line saying why. A server installed from
a custom Pterodactyl `DOWNLOAD_URL` never updates itself. The Linux service updates from its
hourly timer instead (as root, only while nobody is playing), and a container image by its tag (the image is not published yet).

### Status

`status.sh` / `status.ps1` send the server a pinned status query and print one line
(`up: <name>, 3/16 players, version 0.2.40, TCP port 30122`, exit code 0) or `down: ...` (exit
code 1). `--port-only` / `-PortOnly` only checks that the port is open: no connection, so no line
in the server log. A status query from outside works too: `bin/sixm-client --host <address>
--port <port> --query 1 --tls-pin <pin>`.

## server.toml

### `[server]`

| Key | Freeroam preset | Meaning |
|---|---|---|
| `id` | random, 32 hex digits | Stable identity in logs and the management API. Do not change it |
| `name` | from setup | 1 to 64 characters, shown in the launcher and status queries |
| `description` | from setup | At most 240 characters in the setup scripts (the server allows 512) |
| `max_players` | 16 | 1 to 64 in the scripts. The idle server uses little CPU; test before raising it |
| `state_directory` | `state` | Do not change |
| `autostart_resources` | true | Start every resource at start |

### `[network]`

| Key | Freeroam preset | Meaning |
|---|---|---|
| `address` | `0.0.0.0` | Listen address: `0.0.0.0` for every IPv4 interface, `127.0.0.1` for this computer only |
| `port` | 30122 | TCP port players connect to |

### `[access]`

| Key | Default | Meaning |
|---|---|---|
| `allowlist` | false | Only allowlisted accounts may join (`allowlist add sixm:<id>` in the console) |
| `maintenance` | false | Only staff may join |
| `assignments` | none | `"sixm:<id>" = ["admin"]` gives an account a role |

Players are identified as `sixm:<account id>`. Bans and the allowlist are managed in the
console (`ban add`, `allowlist add`). They are kept in `state/`.

### `[logging]`, `[shutdown]`, `[monitoring]`

`level` (`info`), `directory` (`logs`), file rotation, `grace_seconds` for a stop, warnings
before a scheduled restart (`restart schedule 10m`).

### `[management_api]`

Off by default. It is an HTTP API for panels and tools: players, bans, resources, and every
console command through `POST /api/v1/commands`. It has no TLS of its own. Keep it on
`127.0.0.1`, or put it behind a TLS reverse proxy with `allow_remote = true`. Keys are stored
as SHA-256 hashes: `keys = [{ name = "panel", sha256 = "<64 hex>" }]`, and the identity
`api:panel` needs a role in `[access.assignments]`.

## gameplay.toml

### `[gameplay]`

| Key | Freeroam preset | Meaning |
|---|---|---|
| `server_id` | the `[server] id` | Identity of this world's database. Characters and money belong to it |
| `database` | `state/gameplay.db` | SQLite database |
| `resources` | `resources` | Resource folder |
| `authentication` | `sixm` | SixM accounts. `synthetic` is for development only and cannot be bound to a public address without `--allow-remote-synthetic 1` |
| `require_character_to_move` | true | Players choose or create a character before they move |
| `max_characters` | 1 | One persistent character per account |
| `duplicate_login` | `reject` | A second login of the same account is refused |
| `script_time_per_call_ms` | `250` | The processor time one script call may use, in ms (50 to 1000). Waiting for the disk or for other programs hardly counts. A call that keeps waiting ends after 20 times this in real time (5 s with 250): the log says `time limit exceeded (real time: ...)`, and the disk or the machine is too slow. A plain `time limit exceeded` is a script that works too long: fix it, or raise this. Up to 0.2.46 this was real time, database writes included |
| `appearance_file` | `runtime-capabilities.json` | What the client runtime supports |
| `min_client_version` | none | 0.2.41.7: the oldest SixM release that may join, e.g. `"0.2.41.7"`. Older clients, and 0.2.41 and earlier (they name no release), are refused with "Update required: ... Restart SixM to update."; the launcher shows it before starting the game. Set it only once that release is out |

### `[auth]`

| Key | Freeroam preset | Meaning |
|---|---|---|
| `issuer` | `https://auth.sixm.win` | The SixM account service that signs join tokens |
| `require_online_status` | true | Check that the account is not banned or locked |
| `online_status_unavailable` | `admit` | 0.2.43: when this machine cannot reach the account service, `admit` a login on its verified join token (signature, this server's key, expiry, one use) or `refuse` it. Absent: `admit` on community servers (0.2.42 refused), `refuse` on an official realm, which cannot use `admit`. Each such login is logged as `login_unchecked`, and the doctor reports the failing check |

### `[online]`

| Key | Freeroam preset | Meaning |
|---|---|---|
| `realm` | `community` | **Community servers must use `community`.** `official` is reserved for SixM's own servers: it turns on official RP and rank, and refuses sandbox resources and any resource that could mint money |
| `ambient_enabled` | false | Experimental shared ambient traffic. Keep it off |

### `[listing]`

`region`, `mode` (`freeroam`), `tags` (`["community", "freeroam"]`), `visibility` (`private`).
These are shown in status queries. The launcher's server list needs a registration on sixm.win:
see [Registration](registration.md).

### `[limits]`

`commands_per_second` (5), `command_burst` (10) and `login_attempts` (3) per player.

### `[player_commands]`

`allowed`: the commands players may type (`/spawncar`, `/dv`, `/heal-self`, `/chat`, ...). A
command a resource registers stays unavailable to players until it is listed here. Admin
commands are never player commands. From SixM 0.2.38 players type them in the chat with a slash
(`/job-start`); a name that is also an operator command stays the operator command.

### `[grants]`

The permissions each resource gets: `"<resource id>" = ["permission", ...]`. A resource
requests permissions in its `resource.toml`. It gets only the ones requested **and** granted
here. Grants are read at start. The freeroam preset grants:

| Resource | Purpose |
|---|---|
| `gameplay.characters` | Login and the one-character flow |
| `online.freeroam` | Personal actions: heal, repair, lock |
| `online.chat` | Lobby chat, the player list, and from 0.2.41 the player actions (waypoint, teleport, spectate, Block Teleports) |
| `vehicles.freeroam` | One personal vehicle each, from the full catalogue (F8 or `/spawncar`; from 0.2.48 for players only with `[menu] mode = "everyone"` or `own_car = true`) |
| `online.sessions` | Public, solo and invite-only sessions |
| `online.homes` | Homes (choose an apartment), the home spawn, and from 0.2.41 the inside of measured apartments with guests. From 0.2.42 also `store`: points a surveyor records with `/home survey` are kept across restarts |
| `online.garage` | The personal vehicle: register, delivery on join and on request, blip, free replacement |
| `online.creator` | The character creator: the look kept with each character |
| `online.social` | Name tags above other players (on or off, reach), the other players of your session on the map (0.2.41), and emotes everyone nearby sees: dance, smoke, drink |
| `online.activities`, `online.races` | Activities and races: on foot, and from 0.2.42 in vehicles too (`vehicles_enabled = true`), with a start gate and grid |
| `online.missions` | Co-op missions: lobby with a ready step, per-mission player caps, rewards with per-account cooldowns and daily caps (`store`) |
| `online.minigolf`, `online.pool` | Minigolf and 8-ball pool as activities, with small rewards and daily caps. From 0.2.42 a pool table shows a prompt to players near it, two free players near one table start a match after a countdown, and some tables have a door |
| `online.progression` | Inactive on a community realm (no RP or rank) |

Grant a new resource only the permissions it needs. Permissions that move money
(`economy.admin`, `economy.transfer`) let a resource create or move cash on your server.

### `[resource_config."<id>"]`

Overrides keys of a resource's own `config.toml`. Example: `[resource_config."online.races"]
vehicles_enabled = false` leaves only the foot race (the preset offers vehicle races from 0.2.42).

The 0.2.42 and 0.2.43 keys of the SixM Online resources, each set in the resource's `config.toml` or here:

| Resource | Key (default) | Meaning |
|---|---|---|
| `online.races` | `vehicles_enabled` (`true`) | Offer the vehicle races; `false`: only the foot race |
| `online.races` | `start_grid` (`true`) | At the countdown each racer within 150 m of the start is placed on a two-wide grid behind the start line, facing the road |
| `online.races` | per race `start.heading`, `description` | The road's direction at the start line (clockwise degrees from north; default toward checkpoint 1), and a line shown in `race list` |
| `online.pool` | `auto_start` (`true`), `auto_start_radius_m` (15), `auto_start_countdown_s` (10), `auto_start_cooldown_s` (60), `auto_start_max_speed_mps` (2.5) | Two free players near the same table get a countdown, then a match. Saying no (`/pool no`, walking away) holds it off for the cooldown. Only players still paid today are paired |
| `online.pool` | `doors` (`true`), `door_radius_m` (60), `unsurveyed_doors` (`false` from 0.2.43), `door_label` (`"Pool hall"`), per table `entrance`, `inside`, `interior`, `door_surveyed` | A door into a pool hall that players cannot walk into, used like an apartment door. Only doors a surveyor confirmed are offered, and tables nobody can reach get no blip; `unsurveyed_doors = true` offers the others too (test servers) |
| `online.pool` | `surveyors` (`[]`) | Account ids or display names that may use `/pool survey` |
| `online.bank` | `welcome_cash` (100000), `welcome_round` (`"0.2.43"`) | 0.2.43: every character gets `welcome_cash` dollars in cash once per round, on its first join in that round (new characters on their first join, existing ones on their first join after the round starts). A new `welcome_round` pays everyone again; `welcome_cash = 0` turns it off |
| `online.bank` | `staff_roles` (`["owner"]`), `permission` (`"sixm.money"`), `max_amount` (10000000) | 0.2.43: who may use `/money-give` and `/money-take`, and the most in one command |
| `online.robberies` | `enabled` (`false`), `[kinds.<kind>]` `max_take`, `cooldown_s`, `rp`, `player_cooldown_s` (300) | 0.2.43: shared robberies, see [SixM Online](../developers/sixm-online.md#robberies-onlinerobberies). No daily limit: each place's cooldown (10 min stores, gas and liquor, 30 jewellery, 40 banks), each account's `player_cooldown_s` and the kind's `max_take` bound it |
| `online.homes` | `[[interiors]]`, `try_unmeasured_interiors` (`false`), `surveyors` (`[]`) | The apartment insides. 0.2.42 replaces the catalogue with the current game build's own safehouses. The Y Hotel suite is measured, so Rico Huxley and Banner can be entered; the other insides wait for `/home survey <id> inside` (kept in the store), their apartments offering the street door until then. `try_unmeasured_interiors = true` offers them to everyone: test servers only |

### `mode`, `[resources]`, `[client]` (SixM 0.2.38)

`mode = "<name>"` at the top of the file (or `SIXM_MODE`, or `--server-mode`) layers a server mode
under this file: `freeroam`, `online`, `roleplay`, `heroes` (0.2.47) or `modes/<name>.toml`. `[resources] start` lists
the resources to start (the others stay stopped). `[client]` holds the options sent to every
player's game: name tags, keybinds, F8 menu sections, native HUD parts, world features. All three
are described in [Server modes](../developers/server-modes.md).

`[resources] update_unedited` (0.2.46, default `true`): the server updates SixM's own resources in your
`resources` folder when you never edited them. `false` leaves them alone. See
[Updating](updating.md#the-resource-lines-in-the-log).

### `[development]`

`watch_resources = true` turns on hot reload at start (`resource watch on`): a running resource
whose files change is restarted. For development servers; an official realm refuses it.

### `[ui]`

`profile` (`online`), `resources` (the in-game interface parts: `hud`, `notifications`,
`freeroam`, `chat`) and `hud_modules`.

### `[presence]` (SixM 0.2.43)

Whether players' Discord shows your server while they play. Without this section it is on: "Playing
on <server name>", the player count, the time since they joined and a Get SixM button. The wording
is SixM's; a server can turn it off but not write its own text.

```toml
[presence]
enabled = false    # players' Discord shows nothing for your server
```

Players can turn it off for themselves in the launcher (Settings > Privacy and diagnostics >
Discord status).

### `[vitals]`

`runtime_respawn` (true: the game respawns the player), `respawn_health`,
`respawn_clears_armor`, and `[[vitals.spawn_points]]` (the marina spawn). From 0.2.46 a point with
`join = true` is also where players without a home join.

`max_health` (0.2.43; default 100, **200 in the `freeroam`, `online` and `roleplay` modes and the
preset**): a character's health and its maximum. 200 is twice the game's base health, as GTA Online
players have more than people on the street. Respawns and teleport heals fill it, regeneration stops
at `[combat] regen_cap_percent` of it, and the game shows the share. The modes set the damage to
match (see [`[combat]`](#combat)); a `gameplay.toml` that sets its own `[combat]` damage keeps it, so
change both together.

### `[spawn]` (SixM 0.2.43)

`starter_weapons`: weapons every player gets on joining, as GTA Online's pistol, and again after a
death, an arrest or a new body if the game took them away. A player who still owns one gets no more
ammo for it, and SixM takes them back when the player leaves, so the story save never keeps them.
Absent (the default): none. The SixM Online preset gives a suppressed pistol:

```toml
[spawn]
starter_weapons = [{weapon = "0x5875B5DC", ammo = 120, components = ["0x15DDE7F6"]}]   # Klose K17, a suppressor
```

`weapon` is the game's weapon hash (or its name), `ammo` the least the player gets of its ammo type
(0-9999), `components` the attachments fitted when it is drawn. At most 8 weapons. Players need the
0.2.43 launcher; older clients get nothing. A bad entry stops the server with its position.

### `[world]`

`start_hour`, `start_minute`, `time_scale`, `time_frozen`, `weather`, `weather_cycle`, and
`[world.density]` `traffic` / `pedestrians` (0.6 in the preset: lighter than single player).
`[world.capabilities]` lists what the client runtime can apply.

`open_places` (0.2.43; `true` in the preset, `false` by default): the story decides which places of
the map are open (shops, apartments, offices with insides), so players at different points of the
story would see a different world. With `open_places = true` every player's game opens the same
places while they are on your server, and closes the ones it opened when they leave, so their story
is as it was. A few story places stay as the story has them.

### Winter

From 0.2.46. Snow lies on the ground, the roofs, the trees and the hedges for everyone on your server. Players download nothing extra. Put this in `gameplay.toml` and restart the server:

```toml
[world.capabilities]
weathers = ["clear", "sunny", "highpressure", "scattered_clouds", "clouds", "mixed", "haze", "misty",
            "overcast_light", "overcast", "drizzle", "shower", "rain", "heavyrain", "thunder", "thunder_storm", "fog",
            "snow_clear", "snow_cloudy", "snow_light", "snow", "snow_heavy", "blizzard"]

[world.dynamic_weather]
enabled = true
min_minutes = 10
max_minutes = 20
transition_s = 90
step = 1
types = [{name = "snow_clear", weight = 25, level = 0}, {name = "snow_cloudy", weight = 20, level = 1},
         {name = "snow_light", weight = 20, level = 1}, {name = "snow", weight = 20, level = 2},
         {name = "snow_heavy", weight = 10, level = 3}, {name = "blizzard", weight = 5, level = 3}]
```

**Does your file already have `[world.capabilities]` or `[world.dynamic_weather]`?** Then change the lines there. The same table twice is an error, and the server does not start. Keep the other lines you have under `[world.capabilities]`.

| Weather | What players see |
|---|---|
| `snow_clear` | Snow on the ground, clear sky |
| `snow_cloudy` | Snow on the ground, grey sky |
| `snow_light`, `snow`, `snow_heavy` | Falling snow, from a little to a lot |
| `blizzard` | Falling snow and strong wind |

- **How often:** a higher `weight` comes more often. `min_minutes` and `max_minutes` say how long one weather lasts.
- **Just for an evening:** leave `types` alone and add only the names to `weathers`. Then staff type `/weather snow`, and `/weather auto` goes back to normal ([in-game commands](ingame-commands.md)).
- **The end of winter:** put your old `types` back and restart. The snow goes with the first other weather. It also goes when a player leaves your server.
- Players need SixM 0.2.46. With an older version they see their game's own weather.
- We saw it in the game: snow on the ground, roofs and trees, thick white flakes, also while driving, and tracks from feet and tyres.

#### Winter clothes

While it snows, the people your server puts in the world wear hoodies, jackets and coats: people on the street, drivers, and police and shop staff whose model has warm clothes. Every player sees the same clothes, also with an older SixM. Players and the game's own story people keep what they wear.

This is **on by itself** on every server where it snows and `[population]` is on. You add nothing. Know two things:

- **Your own `models` make room.** While it snows, SixM's winter people are on the street and in the cars, not the ones from `[population] models`. When the snow goes, yours come back.
- **Nobody changes in front of a player.** When the weather turns, only people 80 m or more from every player change. Those close by stay as they are until the players move on.

To turn it off, put this in `gameplay.toml` and restart:

```toml
[population.winter]
enabled = false
```

To choose for yourself, write one or both of these lines instead:

```toml
[population.winter]
looks = ["a_m_y_aa_streetwear_casual_mixed_mid_00: 3, 7, 12"]  # your own warm looks, numbers from 0, in place of SixM's list
people = ["a_m_y_aa_streetwear_casual_mixed_mid_00"]           # who is on the street; [] for your own `models`
```

Everyone in `people` needs warm looks, from SixM's list or from your `looks`. A wrong name or number stops the server at start and says why. More about `[population]`: [Shared world](../developers/shared-world.md).

### `[vehicles]`

`catalogue_file` (`vehicle-catalogue.json`, real game models only), `max_per_owner`,
`max_spawned` (256), `stream_radius_m` (400), `air_stream_radius_m` (3000), `stream_hz` (4),
`track_driver_pose` and `driver_wrecks`. Each catalogue model's `seats` (1 to 16, the driver
included) is how many players can sit in it: set it to the game model's real seat count. Too many,
and a player the server seats cannot be shown in the car; too few, and the other seats stay empty.

From 0.2.41.7 a model's `max_speed_mps` no longer refuses its driver: vehicles sync at any speed,
and a jump no driving explains is taken as a relocation (logged as `vehicle_relocated`).
`"metadata": {"air": true}` on a model streams it as an aircraft (within `air_stream_radius_m`, sent
every tick it moves) whatever its `category`; the package's catalogue sets it on `lazer`.

### `[combat]`

On in the `freeroam`, `online` and `roleplay` modes and in the preset; off when the section is
absent. The server decides combat between players. Defaults: damage between players on, nobody
invincible, wanted level on (stars are shared with the occupants of a wanted player's vehicle).
After every teleport (the join, a respawn, a home door) a player has full health and takes no
damage for `teleport_protection_s` (15 s); the protection ends when they hit someone. Other keys
set damage, ranges, regeneration (`regen`, up to `regen_cap_percent`), `[combat.wanted]` and
`[[combat.respawn_points]]`; the preset's `gameplay.toml` has a comment on each.

0.2.41 adds two keys. `rewind_ms` (500, 0 to 1000): a hit is judged against the victim's position
within this long that is closest to the attacker, since the attacker saw the victim a moment ago
(0: the current position only). `respawn_home_first` (`false`; `true` in the `online` mode and
preset): with `respawn_at_home` on, a dead character comes back at its home's door whatever respawn
point is nearer, except in a race or mission.

#### Health, damage and contact between players (0.2.43)

With `[vitals] max_health = 200` the modes and the preset change the damage to match, so a fist
fight takes ten punches and a gun eight body hits, as in GTA Online:

```toml
[combat]
firearm_damage = 25             # per hit before armour (was 20)
melee_damage = 20               # a punch (was 10)
victim_damage_per_second = 200  # from everyone together (was 100)
regen_per_tick = 4              # health per second, up to regen_cap_percent (was 2)
players_takedowns = false       # no takedowns, stealth kills, chokeholds, grabs, finishers or knockouts on players
players_push = false            # running, jumping or a punch does not knock a player over
vehicle_hits = true             # a car that hits a player hurts them through the server
vehicle_reach_m = 12
vehicle_min_speed_mps = 2
```

The heal items follow: a snack heals 50, a medkit 200.

- **`players_takedowns`, `players_push`** (both `false` by default). Between players only ordinary
  punches and kicks land; NPCs keep the game's full melee. `players_push = false` keeps players on
  their feet when someone runs or jumps into them or punches them; bullets, explosions, cars, fire
  and falls are unchanged. `true` allows each again.
- **One hit, one damage.** Wherever the game shows the server's health, the victim's game undoes the
  damage it deals itself through another player's copy (its punch, its car, its explosion), so an
  accepted hit counts once. A 0.2.42 client does not, so fights with one are less exact.
- **Cars** (`vehicle_hits`, on by default). Run-overs, rams and the occupants of a car hit in a crash
  are hurt, as in GTA Online. Walking or jumping into a player does nothing.

#### `[combat.loot]`: cash from NPCs (0.2.42)

Cash a player picks up from an NPC they killed rises in the game's own wallet; the server credits
that rise to the character's SixM cash (an economy grant with the actor `server:npc-loot`), but only
within `kill_window_s` of an NPC kill the player's game counted, and `pickups_per_kill` rises per
kill. An ATM, a saved game, a story character switch or the player's own dropped cash is not loot. It
is on with these defaults wherever `[combat]` is on, even without the table (the modes and the preset
write it out):

```toml
[combat.loot]
enabled = true          # false: nothing is credited
require_kill = true     # false: any wallet rise counts (only if the game's kill reading fails)
kill_window_s = 60
pickups_per_kill = 1
max_per_pickup = 2000   # a larger single rise is ignored as trainer money
max_per_hour = 10000    # counted from the character's npc-loot grants in the ledger: a restart does not reset them
max_per_day = 50000
```

A new body, a death, a respawn or a reconnect starts a new wallet baseline. While loot is on, the
0.2.42 game module keeps the game's own wallet low (story cash above it is not converted into SixM
money) and the HUD and the F8 wallet show the character's server cash. Clients older than 0.2.42
are never credited. Each decision is a log line (`npc_loot`, see
[troubleshooting](troubleshooting.md)). Lower the limits for a tighter economy, or set
`enabled = false`.

#### PvP protection and weapon checks (0.2.43)

```toml
[combat]
pvp_protection = true           # each player's own switch in F8 > Online (no damage to or from players); false removes it
pvp_protection_default = false  # true: on for every character the first time it joins
pvp_protection_cooldown_s = 30  # between two changes of a player's switch (0-3600)
pvp_protection_combat_s = 15    # no switching it on this long after a hit between players, or while wanted (0-3600)
weapon_checks = "log"           # hits checked against the shooter's weapon state: "log" (weapon_check lines) or "off"
aim_cone_deg = 45               # 5-180: a firearm hit within this of a fresh aim direction
```

`pvp_protection` is on by default wherever `[combat]` is on. The menu policy's `pvp_protection`
feature can block it per player. See [SixM Online](../developers/sixm-online.md#pvp-protection-0243).

### `[weapons]` (SixM 0.2.43, experimental)

Other players see what a player holds, aims, fires and reloads. On by default for 0.2.43 clients.

| Key | Default | Meaning |
|---|---|---|
| `enabled` | `true` | `false`: no weapon state is exchanged |
| `allowed` | `"any"` | Or a list of weapon hashes (`["0x1B06D571"]`): the others are shown holstered |
| `deny` | `[]` | Weapon hashes always shown holstered (logged as `weapon_denied`) |
| `max_shots_per_second` | `20` | Shots above it are not shown (logged as `weapon_fire_rate`) |
| `[weapons.pellets]` | 1 | Projectiles per shot by weapon hash, for the hit check (shotguns) |

### `[economy]` (SixM 0.2.43)

| Key | Default | Meaning |
|---|---|---|
| `game_wallet` | `"off"` | `"read"`: games report their own wallet and bank app balance (`msix.players.game_wallet`); `"mirror"`: the game's pocket cash also shows the character's server cash; `"sync"` (the `online` mode and the preset): the mirror, and the game's own spends are charged to the character's cash. Experimental. [The game's wallet](../developers/game-wallet.md) |
| `game_wallet_cap` | `20000` | The most the pocket shows, 1-1000000000 dollars. Above 20000 the 0.2.43 game module raises GTA VI's own $20,000 pocket limit, so the pocket shows the whole SixM cash (an older game module keeps $20,000). The `online` mode and the preset set 1000000000 |
| `game_bank` | `"off"` | `"read"` reports the bank app balance without `game_wallet`. `"mirror"` is refused |

### `[menu]` (SixM 0.2.43, new default in 0.2.48)

Who has the mod menu (F8) and which of its features work here ([Menu policy](../developers/menu-policy.md)).
Absent: staff only; players keep the Online page of F8. Up to 0.2.47: everyone, every feature.

| Key | Default | Meaning |
|---|---|---|
| `mode` | none: the mod menu is for `admin` and `moderator` | `"everyone"`, `"roles"` (players holding one of `roles`) or `"off"` |
| `roles` | none | Role names for `mode = "roles"`: operator roles (with their inheritance) and `server.toml [[roles]]` |
| `own_car` (0.2.48) | `false`; `true` in the modes `freeroam` and `heroes` | Without a `mode`: every player may spawn, lock and repair a car of their own |
| `[menu.features]` `<feature>` | with a `mode`: `true`; without: staff | `true` / `"allow"`, `false` / `"deny"`, or a list of roles. Features: `teleport`, `vehicle_spawn`, `vehicle_tools`, `god_mode`, `never_wanted`, `weapons`, `noclip`, `freecam`, `sandbox`, `visuals`, `player_list`, `spectate`, `appearance`, `pvp_protection` |

The server refuses the actions it serves for a blocked feature (vehicle spawns, repair, heal,
teleport to a player, spectate, the player list, look saves) and the typed commands behind them. A
bad value stops the server with the key.

### `[network]` in gameplay.toml (SixM 0.2.49)

`upnp = true` asks the home router to open the server's port ([Let the router open the port](upnp.md)). Off without it.
The port and the address stay in `server.toml`.

### `[population]` (SixM 0.2.43, experimental)

The shared world: pedestrians, traffic, parked cars, police and NPC sites the server decides and
every player sees the same. Off by default; every key, with examples, is on
[Shared world](../developers/shared-world.md).

| Key | Default | Meaning |
|---|---|---|
| `enabled` | `false` | Turns the population on |
| `classes` | `["pedestrians"]` | Any of `"pedestrians"`, `"traffic"`, `"parked"` |
| `models` | none | Pedestrian and driver models, `"<16 hex digits>[:outfits]"`. Required with pedestrians or traffic (or `[online] ambient_ped_models`) |
| `peds_per_area`, `spawn_min_m`, `spawn_max_m`, `owner_radius_m`, `despawn_after_s` | 32, 25, 90, 200, 10 | Pedestrians |
| `cars_per_area`, `parked_per_area`, `car_spawn_min_m`, `car_spawn_max_m`, `cruise_min_mps`, `cruise_max_mps`, `driving_style`, `car_despawn_after_s` | 20, 20, 60, 180, 9, 15, 786603, 10 | Traffic and parked cars |
| `car_models`, `car_looks`, `road_spots`, `parked_spots`, `spots`, `seed` | empty | Car models (16 hex digits; empty: the catalogue's ground cars), paints, fixed spots, a fixed random seed |
| `[population.police]` | `enabled = false` | `ped_models`, `vehicle_models`, `units_per_star` (1), `max_units` (4), `peds_per_unit` (2), `spawn_min_m` (70), `spawn_max_m` (160), `spawn_every_s` (2), `arrest` (true), `arrest_radius_m` (3), `arrest_hold_s` (3) |
| `[population.winter]` | on, with SixM's lists | 0.2.46: `enabled` (true), `looks` (`"<model>: 3, 7, 12"`), `people` (models; `[]`: your own `models`). [Winter clothes](#winter-clothes) |
| `[[population.sites]]` | none | `name`, `instance`, `x`, `y`, `z`, `radius_m` (120), `despawn_after_s` (20), `max_extras` (32), `ambient_models`, and `[[population.sites.npcs]]` (`model`, `outfit`, `x`, `y`, `z`, `heading`, `behaviour`) |

An unknown key or a value out of range stops the server with the key's name.

From 0.2.49:

- `viewer_peds` and `viewer_cars` (0 to 32): the most people and cars of the server's street one player's game shows at a time.
  Every game draws all of them, so these two decide how heavy the street is on a player's PC; `peds_per_area` and
  `cars_per_area` only decide how full the world is kept. One owner measured 13 to 21 frames a second with 32 and 32, and 30 to 40
  with 12 and 12, in the same place. 16 and 16 is a good start (the `heroes` mode has it); without the lines it is 32 and 32.
  Both also work on 0.2.48.
- `keep_out = ["x y z radius", ...]` (at most 32, radius 5 to 1000 m): places where the server puts nobody and no car, such as a
  base, an arena or a set for a story. People and cars from outside may still come in. [untested in the game]
- `drivers` (0 to 128, 0 without it): how many cars your scripts may put a driver in, also with `enabled = false`
  ([People who drive for your script](../developers/npc-drivers.md)).

### `[powers]` and `[hoverbike]` (SixM 0.2.47, experimental)

Both are off unless `enabled = true`. Without it no resource can use them. A wrong value stops the server at start with
the reason. How to set them up: [Superpowers](../developers/powers.md) and [Hoverbike](../developers/hoverbike.md).

| `[powers]` | Default | Meaning |
|---|---|---|
| `enabled` | `false` | The switch |
| `everyone` | none | What every player has without a resource: `"flight"`, `"jump"`, `"strength"`, `"heat_vision"` |
| `allow` | all four | A power not listed is off, whatever a resource gives |
| `flight_mps`, `jump_m`, `look` | 40, 15, none | For `everyone`, and for a grant without its own numbers: speed 5-80, jump 2-60, trail `none`, `sky`, `ember` or `storm` |
| `safe_spawn_m` | 20 | No strength and no heat vision within this many metres of a spawn point. 0: everywhere |
| `[[powers.safe]]` | | More such places: `x`, `y`, `z`, `radius` (at most 64) |
| `[powers.strength]` | on | `players`, `people`, `cars`, `players_cars` (all `true`), `damage` (15), `damage_people` (35), `force` (1.0, 0.25-1.5) |
| `[powers.heat_vision]` | on | `players`, `people`, `cars` (all `true`), `damage` (12 a second, 0-200), `damage_people` (40) |

`mode = "heroes"` sets its own: `safe_spawn_m = 60`, strength `damage = 25` and `damage_people = 40`.

| `[hoverbike]` | Default | Meaning |
|---|---|---|
| `enabled` | `false` | The switch |
| `top_speed_mps`, `max_bikes` | 60, 16 | 15-75 with boost; 1-64 on the server at once |
| `rockets`, `homing` | `true` | `homing = false`: straight rockets only |
| `rocket_count`, `cooldown_s`, `reload_s` | 20, 1, 30 | `reload_s = 0`: only a script fills it up |
| `lock_range_m` | 300 | 0-400 |
| `flares`, `flare_count`, `flare_cooldown_s`, `flare_s` | `true`, 20, 5, 4 | `flare_s`: how long no rocket can lock the bike |
| `damage_players`, `damage_vehicles`, `damage_people`, `blast_m` | 70, 450, 200, 6 | At the centre of the blast. 0: harmless |
| `street_cars`, `street_people` | `true` | Whether rockets hit the shared street |
| `burn_s`, `throw_force` | 8, 1.0 | 0-10 seconds of fire; 0-2 |
| `safe_spawn_m`, `[[hoverbike.safe]]` | 40 | Places where no rocket is fired or hurts |

### `[arena]` (SixM 0.2.48, in development)

Arenas for minigames: [SixM Arcade](../developers/arcade.md). `mode = "arcade"` switches them on. Never played in the game yet.

| Key | Default | Meaning |
|---|---|---|
| `enabled` | `false` | The switch |
| `max_arenas` | 24 | Matches at one time, 1-64 |
| `max_ai` | 48 | AI players in all of them together, 0-128 |

### `[http]`: letting resources call external services

Resources reach nothing outside the server until you allow it. Grant `http.request` in `[grants]`
and list the URL prefixes in `gameplay.toml`:

```toml
[http]
allow = ["https://api.example.com/v1/"]                  # every resource with http.request

[http.resources."acme.core"]                             # one resource only
allow = [{ url = "https://backend.internal:8443/api/", private = true }]
headers = { Authorization = { env = "ACME_API_TOKEN" } }
```

- HTTPS only, certificates always checked. Plain `http://` works only for `localhost`, a private IP
  address or a name you mark `private = true`.
- A name that resolves to a private, loopback or cloud metadata address is refused unless the entry
  says `private = true` (metadata: only an entry that is that exact IP address).
- `headers` are added by the server: the resource never sees the token. Use `{ env = "NAME" }` or
  `{ file = "path" }` to keep it out of `gameplay.toml`.
- Limits per resource: `max_in_flight` (4), `requests_per_second` (10), `timeout_ms` (10 s), body sizes.
- On an official realm everything is refused unless `allow_on_official_realm = true`.
- A mistake in `[http]` stops the server at startup and names the key.

Resource developers: [Outbound HTTP](../developers/http.md).

### `[operators]`

| Key | Default | Meaning |
|---|---|---|
| `owners` | none | SixM account ids (`sxm_...`) that are always owners, whatever `operators.toml` and the website say ([Operators](operators.md)) |
| `file` | `operators.toml` | Where the operators are stored, relative to the data directory |

### `[instances]`, `[character_appearance]`

`default_instance` (`world`). `catalogue_file` and `reportable_base_models` for character
looks: the catalogue lists only appearance fields the client supports, and the server refuses
unknown ones. `client_catalogue_etag` (0.2.42.1, default: the catalogue's own) is the etag game
clients are told: a catalogue that only adds people keeps `"8a5a65a38008785d"`, which every client
since 0.2.38 accepts.

## Console commands

Type these into the server window or the panel console (`help` lists them all):

| Command | Does |
|---|---|
| `status`, `players` | Server state, connected players |
| `kick <session> [reason]`, `ban add <identity> [duration] [reason]`, `ban remove <identity>` | Moderation (`players` lists session ids) |
| `announce <text>` | Message to every player |
| `allowlist add/remove/list`, `maintenance on/off` | Access |
| `resource list` | Resources and their state |
| `resource start/stop/restart <id>` | Lifecycle. `restart` reloads the files and manifest |
| `resource refresh` | Rescan `resources/` and add new folders (stopped) |
| `resource ensure <id>` | Start, or restart when running. A new folder is found by a rescan |
| `resource info <id>` | State, version, dependencies, permissions requested, granted and missing, last error |
| `resource watch on/off/status` | Hot reload: a saved file restarts its resource ([developers](../developers/host-your-server.md)) |
| `restart schedule <delay> [reason]` | Restart with warnings to players. From 0.2.46 the whole server starts again and reads `gameplay.toml` again; on Windows it must have been started with `start.cmd` or `start.ps1` |
| `resource update <id>` | 0.2.46: updates the files of a SixM resource that you did not edit |
| `restart notice <minutes, or 90s> [reason]` | 0.2.41.7: tells every player the server restarts, now, 1 minute and 10 seconds before, and at zero. It restarts nothing: you restart the server when it reaches zero (`sudo sixm restart --in 5` does both). `restart notice cancel`, `restart notice status` |
| `restart reason [text]` | 0.2.41.7: what players are told when the server closes. Without it they read "The server is restarting. Reconnect in a minute." |
| `gameplay backup` | Back up the gameplay database into `state/backups` |
| `operator set <sxm_id or name> <role>` | Gives an account a role: owner, admin, developer, moderator or viewer ([Operators](operators.md)) |
| `operator remove <sxm_id or name>`, `operator list` | Takes a role away, or lists the operators with their roles and sources |
| `voice status`, `voice mute/unmute <session or name>`, `voice range <session or name> <m>` | Proximity voice (with `--voice 1`) |
| `audit [count]` | Recent administrative actions, including operators' in-game commands |
| `registration` | The sixm.win registration and the last heartbeat ([Registration](registration.md)) |

Operators also have [in-game commands](ingame-commands.md) such as `/kick`, `/ban` and `/time`,
which they type in the lobby chat.

From 0.2.41.7, when the server stops (a restart, an update, `systemctl stop`, Ctrl+C) every connected
player is told why before the connection closes: the `restart notice` or `restart reason` text, or
the default sentence.

Without a console (a service started without `--console 1`), write commands into
`operator-commands.txt` in the data directory, one per line (0.2.41.7). The server runs them within a
second and deletes the file; its replies are `console` lines in the log. Write the file elsewhere
and move it in, so the server never reads half a line:

```sh
echo 'restart notice 5 update' > /tmp/cmd && sudo install -o <server user> -m 600 /tmp/cmd <data>/operator-commands.txt
```

`resource refresh` and `resource ensure` need the 0.2.31-hosting.1 server artifacts or later;
`resource info` and `resource watch` in SixM 0.2.38. On an official realm they refuse to add or
reload resources while the server runs, because the realm's isolation check runs at start.

The server program also has developer tools that run instead of the server:
`--new-resource`, `--test-resource` and `--check-resources` ([Create your first resource](../developers/first-resource.md)).
