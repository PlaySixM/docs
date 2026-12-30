# Server modes

A **mode** says what kind of server this is: freeroam, SixM Online, roleplay, or one of your own.
It decides which resources run, which commands players have, the interface and HUD, spawn and
respawn, the world, and options every player's game receives (name tags, keybinds, F8 menu, world
features). Everything a mode decides can be changed in `gameplay.toml`, and a mode is plain TOML,
so you can write your own. SixM 0.2.49.

## Pick a mode: one line

At the top of `gameplay.toml`, before any `[section]`:

```toml
mode = "roleplay"
```

Or, without editing files:

| Where | How |
|---|---|
| Pterodactyl, Docker, systemd | The environment variable `SIXM_MODE=roleplay` |
| Command line | `sixm-server --server-mode roleplay` |

The command line wins over `SIXM_MODE`, which wins over `gameplay.toml`. At start the server prints
what it used:

```text
{"event":"mode","name":"roleplay","from":"gameplay.toml","chain":["roleplay"],"source":"built-in","description":"...","replaced_by_gameplay_toml":[]}
```

[`modes/gameplay.toml`](https://github.com/PlaySixM/resources/blob/main/modes/gameplay.toml) in the resources repository is a
complete `gameplay.toml` for a server set up by mode: the mode line, the server's identity and
examples of changes. The same folder has the built-in modes as files, to read or copy.

## Built-in modes

| Mode | Resources it starts | For |
|---|---|---|
| `freeroam` | `gameplay.characters`, `gameplay.lifecycle`, `vehicles.freeroam`, `online.freeroam`, `online.chat` | Drive and explore: one character, your own car from F8 (the rest of the mod menu is for staff from 0.2.48), lobby chat, the player list and its player actions (waypoint, teleport, spectate) |
| `online` | freeroam's, plus `online.progression`, `online.activities`, `online.races`, `online.missions`, `online.sessions`, `online.homes`, `online.garage`, `online.creator`, `online.social`, `online.minigolf`, `online.pool` and, from 0.2.43, `online.property`, `online.furniture`, `online.bank`, `online.street`, `online.jobs.taxi`, `online.robberies` (off in its config), and from 0.2.46 `online.jobs.courier`, `online.business`, `online.city`, `online.underworld`, `online.messages`, `online.texts` | SixM Online: activities, trials, co-op missions, minigolf, pool, sessions, homes for sale, a garage, furniture, staff money, street races, taxi and courier jobs, businesses, a city page with the bank, street dealing, texts with replies, the character creator, emotes and name tags, a respawn at your home's door (`[combat] respawn_home_first`, 0.2.41), the game's pocket cash kept as SixM cash (`[economy] game_wallet = "sync"`, 0.2.43) (rank and RP on an official realm only). See [SixM Online](sixm-online.md) |
| `roleplay` | `gameplay.characters`, `gameplay.lifecycle`, `gameplay.shops`, `gameplay.apartments`, `online.chat` (player list only, no player actions), `roleplay.core`, `roleplay.chat`, `roleplay.jobs` | Roleplay: characters chosen at join, jobs and duty, money and `/pay`, shops, apartments, `/me` `/do` `/ooc`. See [Roleplay](roleplay.md) |
| `heroes` (0.2.47, Experimental) | freeroam's, plus `powers.freeroam` | A superhero server: everyone picks a hero with **F2** and flies, super-jumps, throws cars or uses heat vision, with people and traffic on the street. See [Superpowers](powers.md) |
| `arcade` (0.2.48, in development) | freeroam's without `vehicles.freeroam`, plus `arcade.core` | A lobby and 30 minigames, with AI players in the free places. Never played in the game yet. See [SixM Arcade](arcade.md) |

Resources that are installed but not in the mode stay **stopped**: a server can ship every resource
and run only its mode's. `resource ensure <id>` starts one by hand. Without a mode, every installed
resource starts, as before modes existed.

## How a mode is applied

The server reads, in order, and each one wins over the one before:

1. the modes this one `extends` (the base first);
2. the mode;
3. `gameplay.toml`.

Tables merge key by key; any other value replaces the earlier one. To edit a list instead of
replacing it, add `+` or `-` to its name:

```toml
[resources]
"start+" = ["acme.taxi"]                  # run my resource too

[player_commands]
"allowed+" = ["taxi"]
"allowed-" = ["ooc"]                      # no OOC chat on my server

[grants]
"acme.taxi" = ["commands.register", "store"]
```

From 0.2.46 the `online` mode also brings the people at its shops and street places (`[[population.sites]]`). Add yours with the same plus:

```toml
[[population."sites+"]]
name = "my_bank"
x = 100.0
y = 200.0
z = 3.0
radius_m = 80
```

`[[population.sites]]` without the plus replaces them all, and then nobody stands at those places. In every other mode, and without a mode, both mean the same, and people must be switched on: `enabled = true` and a `models` list under `[population]`.

A `gameplay.toml` written before modes sets almost every section, so it hides most of a mode. The
`mode` event lists every setting `gameplay.toml` replaced (`replaced_by_gameplay_toml`). Remove
those sections, or start from the resources repository's `modes/gameplay.toml`.

`[vehicles] catalogue_file`, `[character_appearance]`, the server's identity (`[gameplay] server_id`,
`database`, `authentication`), `[auth]`, `[operators]` and `[online] realm` stay in `gameplay.toml`:
they belong to the installation, not to the kind of server.

## Write your own mode

Put `modes/<name>.toml` in the data folder (next to `gameplay.toml`). It has a `[mode]` table and
any `gameplay.toml` section:

```toml
# modes/townlife.toml
[mode]
name = "townlife"                  # the file name
description = "Roleplay without jobs, with a radio channel"
extends = "roleplay"               # optional: another mode applied first

[resources]
"start-" = ["roleplay.jobs"]
"start+" = ["acme.radio"]

[player_commands]
"allowed-" = ["job", "jobs", "duty", "hire", "fire", "promote"]
"allowed+" = ["radio"]

[grants]
"acme.radio" = ["sessions.read", "sixm.ui.send", "commands.register"]

[client.nametags]
show = "none"
```

Then `mode = "townlife"`. A file named after a built-in mode replaces it. Share a mode by sharing the
file with the resources it starts.

`sixm-server --check-resources resources --mode townlife` checks that every resource the mode
starts is installed and that its grants cover what each one requests.

What players get of the mod menu depends on `[menu]`, not only on the mode: [F8 menu policy](menu-policy.md).

Two common mistakes. From 0.2.47 the server names them in a `mode_warning` line at start:

- The `mode` line stands below a `[section]`. Then no mode is on: move it to the very top. `[listing] mode` is only
  the word the server list shows.
- `allowed` under `[player_commands]` replaces the mode's list, so the mode's own commands do not work. Add them, or
  write `"allowed+"` with only yours.

## What a mode controls

| What | Where | Applied by |
|---|---|---|
| Which resources run | `[resources] start` | The server |
| Permissions of each resource | `[grants]` | The server |
| Commands players may type (`/name`) | `[player_commands] allowed`, `no_session` | The server |
| Resource settings | `[resource_config."<id>"]` | The resource |
| Characters per account, duplicate logins, moving before choosing a character | `[gameplay] max_characters`, `duplicate_login`, `require_character_to_move` | The server |
| Where players respawn and join | `[[vitals.spawn_points]]` (name, x, y, z, heading); with `join = true` (0.2.46) players without a home also join there, otherwise at the marina | The server |
| Death and respawn | `[vitals]` (`runtime_respawn`, `respawn_health`, `respawn_clears_armor`) and `[resource_config."gameplay.lifecycle"]` (`respawn_delay_ms`, `spawn_point`) | The server and `gameplay.lifecycle` |
| Starting money (roleplay) | `[resource_config."roleplay.core"] starting_cash`, `starting_bank`, `currency` | `roleplay.core` |
| Chat channels (roleplay) | `[resource_config."roleplay.chat"] channels` / `extra_channels` | `roleplay.chat` |
| Jobs and grades (roleplay) | `[resource_config."roleplay.jobs"] jobs` | `roleplay.jobs` |
| Interface pages and HUD blocks | `[ui] profile`, `resources`, `hud_modules` | The game |
| Time, traffic and pedestrian density | `[world]`, `[world.density]` (`traffic`, `pedestrians`, 0-1) | The server, then every game |
| Server listing | `[listing] mode`, `tags` | The directory |
| Name tags, keybinds, F8 menu, native HUD, world features | `[client]` (below) | Every player's game |

## Client options (`[client]`)

The server checks them at start (an unknown key or a bad value stops it with the reason) and sends
them to every player in the `ui.profile` event, with the mode's name.

```toml
[client.nametags]
show = "staff"          # "all", "none", or "staff": only operators see name tags
distance_m = 15         # 1-500
roles = true            # operators' role tag next to their name

[client.keybinds]       # key names: F1-F12, A-Z, 0-9, TAB, CAPSLOCK ...
menu = "F8"
chat = "Y"
push_to_talk = "N"

[client.menu]           # the F8 menu's sections, in this order
sections = ["players", "chat", "voice", "controls", "server_info"]   # also "vehicles"

[client.hud]            # native HUD parts to hide
hide = ["wanted", "money"]   # minimap, health, armour, wanted, weapon, money, status (0.2.49), online_map, area_name, vehicle_name

[client.world]          # game features to turn off (false) or keep (true)
wanted_level = false
police_dispatch = false
ambient_vehicles = true
ambient_peds = true
lock_on = true          # aim lock-on (0.2.46)
idle_camera = true      # the camera that starts after a while without input (0.2.46)
vehicle_keys = true     # "Clone Key" on modern cars (0.2.49)

[client.command_keys]   # 0.2.49: a key runs one of your player commands (without the slash), at most 16
X = "handsup"
NUM1 = "me waves"
```

What the server enforces does not depend on these: a command not in `[player_commands]` is refused,
and the F8 menu's vehicle actions answer "unsupported" when the mode runs no vehicle resource,
whatever the menu shows.

**In the game.** `[client.world]` and `[client.hud]` work from 0.2.46, for players with the 0.2.46 launcher or
newer. Older ones ignore them.

| Option | What players notice |
|---|---|
| `wanted_level = false` | No stars. They cannot switch them on again |
| `police_dispatch = false` | Stars stay, but the game sends no police. The server's own police still come |
| `ambient_peds = false` | None of the game's own people. Shop staff and the server's own people stay |
| `ambient_vehicles = false` | None of the game's own traffic, parked cars and trains. The server's cars stay |
| `lock_on = false` | Aiming does not lock on to people. Not tried in the game yet |
| `idle_camera = false` | Ends the camera that starts when nobody touches anything. While a page is open it always ends. Not tried in the game yet |
| `hide = ["money"]` | No cash on SixM's panel |
| `hide = ["online_map"]` | No Online tab in the game's own map. From 0.2.47. Not tried in the game yet |
| `hide = ["minimap"]` | No minimap on foot. In a car the game still shows it |
| `vehicle_keys = false` | No "Clone Key": street cars open without breaking a window, and every vehicle starts without the story's Key Cloner. Cars locked by the server or by a player stay locked. From 0.2.49. Not tried in the game yet |
| `hide = ["status"]` | None of SixM's panel at the bottom left: time, date, ping, microphone, cash and the server's name. Joining and connection problems are still said. For a server with a HUD page of its own; show the microphone there. From 0.2.49. Not tried in the game yet |

`[client.command_keys]` needs SixM 0.2.49 [untested in the game]. A press counts only while the player is in the game: not in
the F8 menu, a page or the chat box. It is the same as typing the command, so `[player_commands]` and the command's own checks
decide, and the answer appears in the chat feed. Usable are A-Z without W, A, S, D, E and F, 0-9 and NUM0-NUM9. The game itself
uses many of these letters too (Q takes cover, R reloads) and still does so: choose keys it leaves alone, such as X, and tell your
players.

For one player only, use [`msix.players.set_client_options`](../reference/msix.players.md). The other values of
`hide` and the tables `[client.nametags]`, `[client.keybinds]` and `[client.menu]` are checked and sent, but
change nothing in the game yet. Players choose the chat and player-list keys in **F8 > Online > Controls** (Y and
Page Up by default). To close the F8 menu or parts of it, use [`[menu]`](menu-policy.md).

## Without a mode

`[resources] start` works without a mode: a `gameplay.toml` with a start list runs only those
resources.

## Resources a mode needs

A mode only starts resources that are installed in `resources/`. When one is missing, the server
prints a `resource_failed` line that names it and starts the rest. The server package
installs the resources the `freeroam` and `online` modes start, `gameplay.lifecycle` included. From
0.2.46 it puts the ones a built-in mode needs there by itself, the five for `roleplay` included, when you
have none of them yet. A 0.2.44 server has those five in `optional/roleplay/`: copy them into `resources/`
before you switch ([Roleplay](roleplay.md#set-it-up)). They are also in the
[resources](https://github.com/PlaySixM/resources) repository.
