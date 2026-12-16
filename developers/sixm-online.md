# SixM Online for resource developers

SixM Online is the `online` [server mode](server-modes.md): freeroam plus activities and on-foot
trials, co-op missions, minigolf, pool, sessions, homes, a personal vehicle, a character creator,
emotes and name tags, player actions (waypoint, teleport, spectate), and rank and RP. It is made of ordinary Lua resources that ship with the
server. Your resources can sit beside them, add activity types, and talk to the SixM Online
interface. SixM 0.2.41.

## The resources

| Resource | Does | Player commands |
|---|---|---|
| `online.progression` | Rank and RP per character (official realm only), the realm check | `online-profile` |
| `online.activities` | Activity types and instances: lobby, countdown, results, rewards from a ledger | `activities`, `activity-join`, `activity-leave`, `activity-invite` |
| `online.races` | Checkpoint races on foot (vehicle races are off until the game supports them); a racer far off the route is warned and then leaves (0.2.41) | `race` |
| `online.sessions` | Public, solo and invite-only sessions (instances) | `online-session`, `session-public`, `session-solo`, `session-invite-only`, `session-invite`, `session-accept` |
| `online.homes` | An apartment per character: you start, and come back after a death, at its door (0.2.41); the inside of measured apartments with guests and a doorbell (0.2.41) | `home`, `home-move`, `home-spawn`, `home-route`, and from 0.2.41 `home-inside`, `home-invite`, `home-knock`, `home-letin`, `home-leave`, `home-kick`, `home-measure` |
| `online.garage` | A personal vehicle: register the car you drive, delivery on join and on request | `pv`, `pv-register`, `pv-request`, `pv-release` |
| `online.creator` | The character creator: one of the game's own people in one of their outfits, with body shape, body type, body parts and face shape, kept with the character | `creator`, `creator-set`, `creator-reset` |
| `online.missions` | Co-op missions: a lobby with a ready step, player caps, objectives checked from the server's positions, capped rewards (0.2.40) | `mission` |
| `online.minigolf` | Minigolf for 2-4 players: the server owns the turns, checks every shot and keeps the scorecard (0.2.40) | `minigolf` |
| `online.pool` | 8-ball for two players at the game's pool tables: server-run turns and rules (0.2.40) | `pool` |
| `online.social` | Name tags above other players and emotes everyone nearby sees (0.2.40); the other players of your session on your map (0.2.41) | `emote`, `emote-stop` |
| `online.chat` | Lobby chat (a joining player gets the last 20 lines, 0.2.41), the player list, and the player actions of F8 > Online > Players (0.2.41). It runs in the `freeroam` and `roleplay` modes too | `chat`, `players`, `player-list`, `voice-state` |

They are in every server package under `presets/freeroam/resources/` and in `examples\` of the
launcher's install folder. `online.chat` and `online.missions` are also in the
[resources repository](https://github.com/PlaySixM/resources/tree/main/resources/online.missions) as
a larger example of a type resource. Each one acts only for the caller: the server inserts the caller's own
session as the first argument of a player command.

## Realms

`gameplay.toml`:

```toml
[online]
realm = "community"     # or "official"
```

- **community** (every community server): progression is off (no RP, no rank). Add any resource.
- **official**: progression is on. At start, `online.progression` refuses the realm when a
  resource holds `economy.admin` or `economy.transfer` (only `online.activities` may) or a
  forbidden resource (`sandbox.freeroam`) is installed. The server then logs
  `online_realm_refused` and exits. An official realm also never reloads resources while it runs,
  so `resource watch` is off.

Develop on `community`. Each server has its own database: cash and RP never move between servers.

## msix.online

| Function | Permission | Does |
|---|---|---|
| `msix.online.realm()` | none | `"official"`, `"community"` or `""` (no `[online]` section) |
| `msix.online.resources()` | `sixm.online.policy` | `{{id, permissions}, ...}`: every installed resource and the permissions it holds |
| `msix.online.set_spawn{character_id, x, y, z, heading}` | `sixm.online.spawn` | Where the character enters the world (a home). The game loads the area first |
| `msix.online.clear_spawn{character_id}` | `sixm.online.spawn` | Back to the server spawn |

The spawn is kept in memory: set it again on `session.character_activated`. Heading is in degrees,
clockwise from +Y, like every heading in the Lua API. [Reference](../reference/msix.online.md).

## Rewards go through online.activities

On a SixM Online server only `online.activities` pays. It records each payout in the character's
reward ledger before it pays, uses the request key `activity:<instance>:<character>` for the cash
(`msix.economy.grant`) and the RP (`online.progression`), and so pays **once per instance and
character**, through crashes, repeated finishes and reconnects. Rewards are capped per participant
per instance (`max_cash_reward`, `max_rp_reward` in its config).

To pay players from your own activity:

1. Depend on it in `resource.toml`:

   ```toml
   [dependencies]
   "gameplay.characters" = "^2.0"
   "online.activities" = "^1.0"
   ```

2. Ask the owner to add your resource to its allow list in `gameplay.toml`:

   ```toml
   [resource_config."online.activities"]
   type_resources = ["online.races", "acme.darts"]
   ```

3. Register a type, create instances with rewards, and report finishes from your own server-side
   checks:

   ```lua
   local A = "online.activities"
   -- A type id is 1-32 of a-z 0-9 _ . . After a hot reload the type is still registered: ignore "conflict".
   local ok, err = pcall(msix.resources.call, A, "register_type", {id = "acme.darts", description = "Darts",
     mode = "foot", min_players = 1, max_players = 4, lobby_ms = 20000, countdown_s = 5})
   if not ok and not tostring(err):find("conflict", 1, true) then error(err, 0) end

   local iid = msix.resources.call(A, "create", "acme.darts", {name = "Darts at the pier", key = "pier",
     rewards = {cash = {500, 250, 100}, rp = {100, 50, 25}, dnf_cash = 0, dnf_rp = 10}})   -- whole units by position

   -- Later, when your own rules decide a player finished:
   local r = msix.resources.call(A, "finish", iid, character_id, {time_ms = elapsed_ms})
   -- r = {position, cash, rp, duplicate}; duplicate = true means it was already paid
   ```

| Export | Does |
|---|---|
| `register_type{id, description, mode, min_players, max_players, requirements, lobby_ms, countdown_s, direct_join, keep_seat_on_suspend}` | Registers an activity type. `direct_join = false` (0.2.40): players enter only through your resource, not `activity-join`. `keep_seat_on_suspend = true` (0.2.40): a player whose connection drops keeps their place until the reconnect grace ends |
| `create(type_id, {name, key, max_players, min_players, lobby_ms, countdown_s, invite_only, rewards, data})` | Opens an instance; returns its id |
| `invite(instance_id, session)`, `join(instance_id, session)`, `leave(session, reason)` | Invitations and participants |
| `finish(instance_id, character_id, {time_ms, cash?, rp?})` | A participant finished: paid at once by position. Refused unless the instance is active and the character still racing. `cash` and `rp` (0.2.40) replace the reward by position for this participant, so a co-op type decides each player's share; the per-instance caps still apply |
| `start(instance_id)` | 0.2.40. A lobby with at least `min_players` goes to its countdown now (a type's own ready step). `create(..., {start_when_full = false})` keeps a full lobby waiting for it |
| `complete(instance_id, "finished" \| "cancelled")` | Ends the instance; participants still racing get the DNF reward on `finished` |
| `instance(instance_id)`, `list()` | Snapshots |

Events from `online.activities` (check `info.source == "online.activities"`):
`online.activity.lobby`, `online.activity.joined`, `online.activity.left`,
`online.activity.countdown`, `online.activity.started`, `online.activity.ended`, and
`online.activity.resumed` when a reconnected player takes their kept place back (0.2.40).
`online.progression` emits `online.rank_up`.

A player who leaves or disconnects before finishing gets nothing for that instance.
`online.races` and `online.missions` are complete examples of type resources.

## Talking to the SixM Online interface

`msix.ui.send{session, name, data}` (permission `sixm.ui.send`) sends an `online.*` event to one
player's game. The game understands these:

| Name | Data | Shows |
|---|---|---|
| `online.notify` | `{text}` | A notification. `~y~`, `~b~`, `~s~` colour the text |
| `online.objective` | `{text, x?, y?, z?}` | The objective line, and a GPS route when a point is given. `text = ""` clears it |
| `online.blips` | `{layer, blips = {{id, kind, x, y, z}, ...}}` | Map blips for one layer (up to 32 characters), replacing that layer. `kind`: `home`, `race`, `race_finish`, `player`, `objective`, `objective_minor`, `vehicle`, and from 0.2.40 `mission`, `golf`, `pool` |

From 0.2.41 the pause map shows a name when the pointer is over a SixM blip. The name comes from the
blip's `kind` and the game's own text (for example Apartment, Races, Work for `mission`, Pool, Mini
Golf, Player, Personal Vehicle), not from your data: free text is never shown on the map. The
map's legend has a Free Roam section that lists these kinds. `online.chat`'s player actions add
three events of their own (`online.player.waypoint`, `online.player.teleport`,
`online.player.spectate`): see [Player actions](#player-actions-onlinechat).

Use a layer name of your own (`"acme.darts"`) so you never replace another resource's blips. Every
other `online.*` name is ignored by the game. Treat this as presentation only: the server state is
what counts, and the game may not show everything yet (blips and markers are still being checked
in game).

## Headings and angles

Every heading in the Lua API, in these events and in configuration is in **degrees**, clockwise
from +Y. In the current game build the game's own natives (`SET_ENTITY_HEADING`, `GET_ENTITY_HEADING`,
`SET_CAM_PARAMS` rotation) work in **radians**; SixM's game module converts at the native call.
Do not convert headings in Lua.

## Co-op missions (online.missions)

Small jobs several players do together, as activity type `mission.coop` of `online.activities`.

- **Data-driven.** Each `[[missions]]` entry in its `config.toml` has a player cap (`max_players`,
  at most 8), `min_players`, `max_runs` at once, a start area, a time limit and stages in order:
  `collect` (points anyone in the team passes), `reach` (`need` players in an area at once: `all`,
  `any`, `half` or a number), `hold` (`need` players in an area for `hold_s` in total) and `custom`.
- **Your own stages.** A `custom` stage is finished or failed by another resource listed in
  `stage_resources`, with the exports `stage_done(run_id, stage)` and `fail(run_id, reason)`. That is
  how a minigame plugs into a mission.
- **Lobby and ready.** `mission start <id>` opens a lobby or joins the open one; walking into a
  start area joins an open lobby. The mission starts when everyone is ready (`mission ready`) or
  when the lobby time runs out with at least `min_players` ready.
- **Leaving the mission area** (0.2.41, `[abandon]`): see [Leaving the route](#leaving-the-route-abandon).
- **Rewards** are paid only by `online.activities` (`finish` with each player's share). A player's
  share is the mission's reward times min(team, `full_team`) / `full_team`; nothing for a run that
  was too short or a player who took no part. Per account, kept in the store: a cooldown after a
  paid run, `daily_runs` per UTC day and daily cash and RP caps. `online.missions` holds no economy
  permission.

| Player command | Does |
|---|---|
| `mission [list]` | The missions |
| `mission start <id>` | Open or join that mission's lobby |
| `mission ready` | Ready or not ready |
| `mission leave` | Leave the lobby or the mission (no reward) |
| `mission kick <name>` | The host kicks at once; the others vote (a majority, at least two) |

Grants: `instances.read`, `vehicles.read`, `world.read`, `sessions.read`, `store`, `sixm.ui.send`,
`commands.register`, `timers`; `online.activities` lists it in `type_resources`.

## Leaving the route (`[abandon]`)

From 0.2.41 `online.races` and `online.missions` take a player out of a race or mission they have
left behind. While it runs (never in the lobby or the countdown, never after a racer finished), a
player farther than `foot_off_route_m` from the route (`vehicle_off_route_m` while in a vehicle) is
off it. For a race the route is the line through the last checkpoint passed and every checkpoint
still ahead; for a mission, the line from where the stage began through the targets still ahead.
After `confirm_s` off the route the player gets one notice and a countdown from `grace_s` on the
objective line; coming back cancels it at once, and the countdown pauses while the player gets
`returning_m` closer every `returning_s`. At zero, or after `max_off_route_s` off the route in
all, the player leaves as with Leave Race or Leave Mission: not finished, no reward. The other
mission members carry on, even below `min_players`. Nothing counts while the player is dead, and
for `respawn_ignore_s` after a respawn or a jump no vehicle could make (`teleport_m`).

The section is in each resource's `config.toml`; change it per server in
`[resource_config."online.races"]` or `[resource_config."online.missions"]`:

| Key | `online.races` | `online.missions` | Meaning |
|---|---|---|---|
| `enabled` | `true` | `true` | `false`: never |
| `foot_off_route_m` | 250 | 250 | Farther than this from the route is off it, on foot |
| `vehicle_off_route_m` | 500 | 500 | The same in a vehicle |
| `leg_factor` | 0.5 | 0.5 | A leg of L metres allows max(the distance above, L × `leg_factor`) |
| `confirm_s` | 3 | 5 | Off the route this long before the warning |
| `grace_s` | 30 | 30 | The warning's countdown |
| `returning_m`, `returning_s` | 15, 5 | 15, 5 | The countdown pauses while the player gets this much closer in this time |
| `max_off_route_s` | 180 | 180 | Off the route this long in all ends it even while heading back |
| `respawn_ignore_s` | 10 | 10 | Nothing counts this long after a respawn or a jump |
| `teleport_m` | 100 | 100 | A jump this far beyond what a vehicle covers is a respawn or a teleport |
| `dead_max_s` | 120 | 120 | A death with no respawn event pauses the check at most this long |
| `check_ms` | 500 | 500 | How often positions are checked |

## Apartments (online.homes)

Every character has an apartment, kept with the character (`characters.data` key `home`); the
first login gets a starter apartment. F8 > Online > Apartments lists them and moves you.

- **Where you start (0.2.41).** With `home_spawn_default = true` (its config, the default) a
  character starts at its apartment's door unless its player chose otherwise: Start at Home on or
  off (F8, `home-spawn on|off`) is the only thing that overrides it. `false` starts everyone at
  the server spawn unless they turn Start at Home on.
- **Back home after a death (0.2.41).** `gameplay.toml [combat] respawn_home_first = true` (set by
  the `online` mode; `respawn_at_home` must stay on) brings a dead character back at its home's
  door, whatever respawn point is nearer. Never in a race or mission: `online.homes` takes the home
  spawn away while the character is in an activity and gives it back when it leaves, so the
  activity's own respawn and the respawn points apply.
- **Inside an apartment (0.2.41).** An apartment can have an inside (`[homes.interior]` in its
  config) once someone stood on its `inside` point in game (`measured = true`). The server then
  puts everyone in the apartment in the owner's own instance (`home:<character>`), so nobody
  outside sees them. Guests come in by invitation or by ringing the doorbell. No apartment has a
  measured inside yet, so `home-inside` and `home-invite` answer `unavailable: your apartment has no
  inside yet` for now.
- **Export** `home_of(character_id)`: `{id, name, x, y, z, heading, parking?, spawn, inside}`,
  read-only. `spawn` is true only when the character really starts at home.

| Player command | UI method (F8) | Does |
|---|---|---|
| `home` | `online.home.get` | Your home and every apartment |
| `home-move <id>` | `online.home.move {home_id}` | Move to an apartment (not while you are inside one) |
| `home-spawn on\|off` | `online.home.spawn {enabled}` | Start at home or at the server spawn |
| `home-route` | `online.home.route` | GPS route to your door |
| `home-inside on\|off` | `online.homes.inside {enabled}` | Start inside your apartment (only with an inside) |
| `home-invite <player session>` | `online.homes.invite {player}` | Let a player into your apartment |
| `home-knock` | `online.homes.knock` | Ring the doorbell of the apartment you stand at |
| `home-letin <player session>` | `online.homes.letin {player}` | Let in a player who rang |
| `home-leave` | `online.homes.leave` | Leave the apartment you are in |
| `home-kick` | `online.homes.kick` | Ask your guests to leave |
| `home-measure <id> entrance\|inside\|wardrobe\|parking` | | Surveyors only (`surveyors` in its config): prints a config line for where you stand |

Config: `home_spawn_default`, `try_unmeasured_interiors` (a test server measuring an apartment),
`invite_ttl_s` (300), `knock_ttl_s` (120), `knock_radius_m` (8), `max_invites` (16), `surveyors`,
and per apartment `[homes.interior]` (`name`, `label`, `inside`, `wardrobe`, `measured`,
`zone_radius_m`, `zone_below_m`, `zone_above_m`). Grants: `world.read`, `timers`, `sessions.read`,
`characters.data`, `sixm.online.spawn`, `sixm.ui.send`, `commands.register`, and from 0.2.41
`ui.methods`, `instances.read`, `instances.manage`.

## Player actions (online.chat)

From 0.2.41 F8 > Online > Players lists everyone on the server, with **Waypoint to Nearest
Player** as the first row. Selecting a player opens their page: **Set Waypoint**, **Teleport to
Player**, **Spectate** and **Block Teleports**. They use the server's own positions, so they work at
any distance, and only with players of your own session (the same instance).

| UI method | Player command | Does |
|---|---|---|
| `online.players.waypoint {player?}` | `player-waypoint` | Sends you `online.player.waypoint {x, y, z, name}` (the GPS waypoint). Without `player`: the nearest other player of your session |
| `online.players.teleport {player}` | `player-teleport` | Sends you `online.player.teleport {x, y, z, heading, name}`; your game places you (and the car you drive) behind them once the ground has loaded. Ends spectating |
| `online.players.spectate {player}` | `player-spectate` | Your replication follows them (`msix.players.spectate`) and `online.player.spectate {active, session, entity, name, x, y, z, heading}` arrives every 0.5 s. Not from a vehicle |
| `online.players.spectate_stop` | `player-spectate-stop` | Stops spectating (`online.player.spectate {active = false, reason}`) |
| `online.players.block {player, blocked}` | `player-block` | Block Teleports: while you block a player, the server refuses their teleports, spectating, waypoints and locates of you. Kept with your character (by their character id, across rejoins and restarts), at most 200 |
| `online.players.locate {player?}` | `player-locate` | Positions only, no game effect: `{players = [{session, name, x, y, z, heading}]}` for one player or everyone else in your session. Works during an activity |

`player` is a session from `online.players.list`, whose rows now carry `session` and `blocked`.
Nobody can name themselves. Waypoints, teleports and spectating are refused while the caller is in
a race, co-op mission, minigolf or pool game (`online.activities`' events), and a teleport also
while the other player is in one. Spectating ends when they leave, go to another session, or
either of you joins an activity. Each answer is `{text, ...}`, the sentence the menu shows.

Settings, in `online.chat`'s `config.toml` (change them per server in
`[resource_config."online.chat"]`):

| Setting | Default | Meaning |
|---|---|---|
| `lobby_chat` | `true` | `false`: another resource owns the chat line; the player list stays |
| `locate_players` | `true` | Waypoints by the server and `online.players.locate` |
| `teleport_to_players` | `true` | Teleport to Player |
| `spectate_players` | `true` | Spectate |
| `locate_interval_s` | `1` | One waypoint or locate a second per player |
| `teleport_cooldown_s` | `20` | Between one player's teleports |

The `freeroam` and `online` modes leave them on; the `roleplay` mode turns all three actions off.
`online.chat` needs `world.read`, `instances.read`, `vehicles.read`, `sixm.players.spectate`,
`timers` and `characters.data` besides `sessions.read`, `sixm.ui.send`, `sixm.players.status` and
`commands.register`; without one of them the action that needs it answers that it cannot. The map's
player blips come from `online.social`, not from these settings: a server that wants no positions
shared at all also sets `player_blips = false` there.

## Minigolf, pool, emotes and name tags

- **`online.minigolf`** (type `minigolf`): 2-4 players take turns on a course. The server owns the
  turn order, the strokes and the scorecard; the shooter's game reports the ball's path and the
  server checks it before everyone's game replays it. Rewards by place through `finish`, only when
  two or more players finish, at most `daily_paid_games` per account per UTC day.
- **`online.pool`** (type `pool`): 8-ball for two players. The server owns the seats, the turns, the
  rules and the ball layout between shots; the shooter's game reports where the balls stopped and
  the server checks it. Each match is an `online.activities` instance and pays each player once;
  daily and per-pair caps per account. A mission's `custom` stage with `handler = "online.pool"` is
  played as a match.
- **`online.social`**: name tags (`nametags` on or off and `nametag_distance` in its config; each
  player can hide them on their own game) and emotes (`emote <id>`, `emote-stop`) that everyone
  near the player sees. The server refuses an unknown emote, a moving player, a player in a vehicle
  seat and requests over its rate limit. From 0.2.41 every other player of your session is a blip on
  your map, minimap and compass wherever they are (`online.blips` layer `players`, kind `player`;
  never players of another session): `player_blips` (on), `player_blips_ms` (1000) and
  `player_blip_step_m` (2) in its config. It needs `instances.read` granted; without it no player
  blips are sent.

These three ship with the server package only: their course, table and emote data come from the
game itself.

## Combat and the wanted level

`gameplay.toml [combat]` makes the server decide combat. It is on in the `freeroam`, `online` and
`roleplay` modes: damage between players on, nobody invincible, the wanted level on, and 15 seconds
of protection after a teleport, a respawn or a join. A player's game reports where its hits
landed, never an amount; the server checks distance, facing, rate and protection, and applies the
damage through the vitals service (armour first). From 0.2.41 a hit is judged against the victim's
recorded position within `rewind_ms` (500; 0 turns it off) that is closest to the attacker, since
the attacker saw the victim a moment ago, and in the `online` mode a dead character comes back at
its home's door (`respawn_home_first`, see [Apartments](#apartments-onlinehomes)).

| Resource event | Fields |
|---|---|
| `sixm.combat.hit` | `attacker_session`, `victim_session`, `attacker`, `victim` (character ids), `kind` (`firearm` or `melee`), `damage`, `killed` |
| `sixm.wanted.changed` | `session`, `character_id`, `level`, `was`, `source` (`own`, `shared` or `cleared`), `origin_session`, `reason` |

Both come from the server (`info.source == "host"`). The player's own game is told who killed them
and how long their spawn protection lasts. Stars are shared only with the players in the same
vehicle.

## Creator looks (msix.looks)

`msix.looks.people` and `msix.looks.expect` (permission `sixm.looks`) tell the server which models
are the character creator's people and which look each session saved: a player's game may then
show one of those people only as its own saved look. `online.creator` uses them; most resources
never need them. A look record is `{v = 2, model, outfit?, shape, since, changed}`: `shape` holds
`fat` and `muscle` and, when set, `type`, `parts` and `face`, and `outfit` is one of that person's
own outfits (8 hex digits). `online.creator.set` and `creator-set` take them all; the export
`look_of(character_id)` returns the saved look.
