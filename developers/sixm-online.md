# SixM Online for resource developers

SixM Online is the `online` [server mode](server-modes.md): freeroam plus activities and on-foot
trials, co-op missions, minigolf, pool, sessions, homes, a personal vehicle, a character creator,
emotes and name tags, player actions (waypoint, teleport, spectate), and rank and RP; from 0.2.43
also homes for sale, a garage of cars, furniture, staff money, street races, a taxi job and shared
robberies. It is made of ordinary Lua resources that ship with the server. Your resources can sit
beside them, add activity types, and talk to the SixM Online interface. SixM 0.2.47
([what changed](upgrading.md#from-0244-to-0246)).

## The resources

| Resource | Does | Player commands |
|---|---|---|
| `online.progression` | Rank and RP per character (official realm only), the realm check | `online-profile` |
| `online.activities` | Activity types and instances: lobby, countdown, results, rewards from a ledger | `activities`, `activity-join`, `activity-leave`, `activity-invite` |
| `online.races` | Checkpoint races on foot and, from 0.2.42, in vehicles: six routes with the flow of traffic, a start gate and a grid; a racer far off the route is warned and then leaves (0.2.41); joined on purpose, 2+ racers in their own cars, F8 > Online > Races (0.2.43) | `race` |
| `online.sessions` | Public, solo and invite-only sessions (instances) | `online-session`, `session-public`, `session-solo`, `session-invite-only`, `session-invite`, `session-accept` |
| `online.homes` | An apartment per character: you start, and come back after a death, at its door (0.2.41); the inside of measured apartments with guests and a doorbell (0.2.41) | `home` (from 0.2.42 `home survey`), `home-move`, `home-spawn`, `home-route`, and from 0.2.41 `home-inside`, `home-invite`, `home-knock`, `home-letin`, `home-leave`, `home-kick`, `home-measure` |
| `online.garage` | A garage of personal vehicles (2.0.0, 0.2.43): register the car you drive, one active car delivered on join and on request, the rest kept, parking at your home's garage | `pv`, `pv-register`, `pv-request`, `pv-release`, `pv-list`, `pv-select` |
| `online.property` | The Homes page: buy, sell back, set as home, GPS route (0.2.43, Experimental) | `homes` |
| `online.furniture` | Furnish your own home; everyone you let in sees the same room (0.2.43, Experimental) | `furnish` |
| `online.bank` | Staff money: give and take cash or bank (0.2.43) | `money`, `money-give`, `money-take` |
| `online.street` | Street races between two drivers in free roam, with optional bets, street rep and car meets (0.2.43, Experimental) | `streetrace` |
| `online.jobs.taxi` | Taxi fares in your own car, and rides other players call (0.2.43, Experimental) | `taxi` |
| `online.robberies` | The game's own store and bank robberies made shared; off in its config (0.2.43, Experimental) | `rob`, `rob-site` |
| `online.jobs.courier` | Parcels: load at a depot, five drops, paid for each one (0.2.46, Experimental) | `courier` |
| `online.business` | Businesses to buy; they earn while the owner plays, more after a supply run (0.2.46, Experimental) | |
| `online.city` | The City page: bank, sending money, homes, businesses, jobs, goals of the day (0.2.46, Experimental) | `city` |
| `online.underworld` | Street dealing, a buyer for stolen goods, stolen cars (0.2.46, Experimental) | `deal` |
| `online.messages` | [Texts with replies](reach-players.md#a-text-with-replies) from any resource (0.2.46) | `texts` |
| `online.texts` | SixM's words in [another language](reach-players.md#your-players-language) (0.2.46) | |
| `online.creator` | The character creator: one of the game's own people in one of their outfits, with body shape, body type, body parts and face shape, kept with the character | `creator`, `creator-set`, `creator-reset` |
| `online.missions` | Co-op missions: a lobby with a ready step, player caps, objectives checked from the server's positions, capped rewards (0.2.40) | `mission` |
| `online.minigolf` | Minigolf for 2-4 players: the server owns the turns, checks every shot and keeps the scorecard (0.2.40) | `minigolf` |
| `online.pool` | 8-ball for two players at the game's pool tables: server-run turns and rules (0.2.40); a prompt at each table, auto-start and pool hall doors (0.2.42) | `pool` (`pool no`, `pool survey`) |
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
| `finish_all(instance_id, {{character_id, time_ms, cash?, rp?, place?}, ...})` | 0.2.47 (`online.activities` 1.5). Everybody's finish at once, and the end of the activity. All of it is written down first, then paid one player at a time, so a call that is cut off or a restart loses nothing and pays nobody twice. `online.activity.ended` then has what each was paid |
| `complete(instance_id, "finished" \| "cancelled")` | Ends the instance; participants still racing get the DNF reward on `finished` |
| `instance(instance_id)`, `list()` | Snapshots |
| `activity_of(character_id)` | 0.2.42 (`online.activities` 1.3.0). The instance id of the activity the character is in, or `nil`. Ask it before you offer your own activity to a player |

```lua
-- 0.2.42: do not pull a player who is in a race or a mission into your activity.
local ok, busy = pcall(msix.resources.call, "online.activities", "activity_of", character_id)
if ok and busy then return "you are already in an activity" end
```

The SDK's [`lua/sixm_online.lua`](https://github.com/PlaySixM/sdk/blob/main/lua/sixm_online.lua)
annotates these exports and the other SixM Online exports for the editor.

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
| `online.blips` | `{layer, blips = {{id, kind, x, y, z}, ...}}` | Map blips for one layer (up to 32 characters), replacing that layer. `kind`: `home`, `race`, `race_finish`, `player`, `objective`, `objective_minor`, `vehicle`, and from 0.2.40 `mission`, `golf`, `pool`. 0.2.47 adds more: [Places on the map](reach-players.md#places-on-the-map) |

From 0.2.41 the pause map shows a name when the pointer is over a SixM blip. The name comes from the
blip's `kind` and the game's own text (for example Apartment, Races, Work for `mission`, Pool, Mini
Golf, Player, Personal Vehicle), not from your data: free text is never shown on the map. The
map has an Online tab from 0.2.47 that lists these kinds (up to 0.2.46 a Free Roam section). `online.chat`'s player actions add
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
  start area joins an open lobby. From 0.2.47 **E** in the start area does all of it: Start with the pay, Ready and Leave. The mission starts when everyone is ready (`mission ready`) or
  when the lobby time runs out with at least `min_players` ready.
- **Leaving the mission area** (0.2.41, `[abandon]`): see [Leaving the route](#leaving-the-route-abandon).
- **Rewards** are paid only by `online.activities` (`finish_all` with each player's share). A player's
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
`commands.register`, `timers`, and from 0.2.47 `sixm.interact`; `online.activities` lists it in `type_resources`.

## Races (online.races, 0.2.42)

**Joining (0.2.43).** A player joins a race only on purpose; a race no longer starts by itself for
someone driving through its start:

- `/race join <id>`, or **F8 > Online > Races**: every race with players joined and needed, the
  distance to its start, its state (Open, Waiting, Racing, Joined), Join Race, Leave Race and Set
  Waypoint to Start (page methods `online.races.list`, `join {race_id}`, `leave`, `route {race_id}`).
- **The start circle.** Every start has a circle (`[auto_join] radius_m`, 10 m) the game draws with
  the race's name (`online.race.areas` at login). A driver in their own car (standing still, for a
  foot race) who stays in it slower than `stop_mps` (2 m/s) for `hold_s` (5 s) joins its lobby: the
  objective line counts down, then reads "Waiting for players (1/2)". Driving out beyond `leave_m`
  (15 m) before the start leaves the lobby. Rolling through joins nothing; passengers and players on
  foot at a vehicle race never join; after a race a player leaves the circle once before it joins
  them again. Anyone else in a start area gets a chat hint (`start_hint`).

**Starting (0.2.43).** A race needs `min_racers` (2), and in a vehicle race each drives their own car
(`separate_cars`): a passenger or a racer on foot is taken out at the countdown with the reason, and
too few cancels the race for everyone ("Race cancelled: need at least 2 racers in separate cars").
`grid_lead_s` (5) before the lobby ends, every racer, wherever they are, is placed with their car on
the start grid (`online.race.grid`: two wide, rows 8 m apart, facing the start heading) and held
there until GO. A racer not at the start line `start_timeout_s` (45) after GO, or with no progress
toward the next checkpoint for `[idle] idle_s` (90), leaves the race; a race left with fewer than 2
racers ends at once. `race leave` works in every state.

Six races, each built from positions driven in game and run with the flow of traffic (a checkpoint
sits in the lane that goes the race's way): `marina-dash` (foot, 0.3 km), `marina-loop` (0.8 km),
`north-sprint` (0.9 km), `west-straight` (0.5 km), `marina-northside` (1.4 km) and
`southern-highway` (1.0 km), all point to point. `race list` shows each with its mode, length and
`description`. The `online` mode and the preset offer the vehicle races (`vehicles_enabled = true`).

- **Start line.** `start.heading` (clockwise degrees from north) is the road's direction at the start
  line, by default toward checkpoint 1. `online.race.lobby` carries `start`, `start_aim` (10 m down
  that heading), `first` (checkpoint 1), `description` and `length_m`; the 0.2.42 game draws a gate
  across the road at the start, chevrons down the road until just after GO, and checkpoint 1 from
  the lobby on. `online.race.checkpoint` also carries `from` (the start or the previous checkpoint)
  and `finish`, so the finish is a gate across the last leg.
- **Grid.** With `start_grid = true` each racer gets `online.race.grid {race_id, slot, x, y, z,
  heading}` before GO (0.2.43: `grid_lead_s` before the lobby ends, wherever they are): a two-wide
  grid behind the line (vehicles 6 m back, rows 8 m apart, 2 m either side; on foot 2 m and 1.6 m),
  facing the start heading. The game places the character and its car there like a respawn.
  Clients older than 0.2.42 are not placed.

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
- **Interior catalogue (0.2.41.7, `online.homes` 1.3.0).** `[[interiors]]` in its config lists
  apartment insides (`id`, `tier`, `label`, `name` (the game's interior) or `hash`, `inside`, optional
  `wardrobe` and `entity_sets`, `measured`, `zone_radius_m`, `zone_below_m`, `zone_above_m`,
  `source`). An apartment names one with `interior = "<id>"`; several apartments may share one,
  each owner in a private instance. A server move into an interior waits up to 30 s for the game to
  load it. A respawn after a death stays at the street door.
- **The game's safehouses (0.2.42, `online.homes` 1.4.0).** The catalogue now holds the current game
  build's own safehouses, each `inside` the standing point behind its front door: `y-hotel-suite`,
  `vc-heights-apartment`, `vc-heights-landing`, `starlet-motel-room`, `key-lento-house`,
  `little-cuba-flat`, `sky-residence` and `pegassi-penthouse`. The Y Hotel suite is measured, so
  Rico Huxley and Banner can be entered; the other insides wait for `/home survey` (until then
  their apartments offer the street door). A player counts as inside once the door
  put them within 2.5 m of `inside`. The start-up log has one `homes:` line per apartment (its door,
  its inside, `OFFERED` or not).
- **Surveying (0.2.42).** `home survey` prints where you stand; `home survey list` the status of
  every apartment and interior; `home survey <id> entrance|parking` (an apartment) or
  `inside|wardrobe` (an interior) records where you stand, at once for everyone on the server and
  kept in the store (`survey:<id>`, over `config.toml`): an `inside` makes the interior measured, an
  `entrance` makes the apartment choosable. `home survey <id> clear` forgets, `home survey <id> go`
  takes you into the interior. Each point is also logged as its `config.toml` line. It needs the
  `store` grant; without it the points last until a restart. The console's `home-survey` does the
  same for operators.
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
| `home-measure <id> entrance\|inside\|wardrobe\|parking` | | Surveyors only (`surveyors` in its config): prints a config line for where you stand. From 0.2.41.7 `<id>` may be an interior id (for `inside` and `wardrobe`) |
| `home-try [interior id]` | | Surveyors only (0.2.41.7): go into any interior from where you stand, alone, and out again to that spot. Without an id it lists the catalogue |
| `home-check` | | Surveyors only (0.2.41.7): your position against the nearest interior (distance, height, in its zone), your instance, inside or not |

Config: `home_spawn_default`, `try_unmeasured_interiors` (a test server measuring an apartment),
`[[interiors]]` (0.2.41.7), per apartment `entrance_source` (0.2.42),
`invite_ttl_s` (300), `knock_ttl_s` (120), `knock_radius_m` (8), `max_invites` (16), `surveyors`,
and per apartment `[homes.interior]` (`name`, `label`, `inside`, `wardrobe`, `measured`,
`zone_radius_m`, `zone_below_m`, `zone_above_m`). Grants: `world.read`, `timers`, `sessions.read`,
`characters.data`, `sixm.online.spawn`, `sixm.ui.send`, `commands.register`, from 0.2.41
`ui.methods`, `instances.read`, `instances.manage`, and from 0.2.42 `store`.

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
- **Pool in 0.2.42.** Every player near a known table gets `online.pool.near {table, name, state,
  waiting?, auto?}` and their game shows a prompt beside the table; the key joins. Two free players
  within `auto_start_radius_m` (15) of the same table, in the same session, both paid today and not
  in another activity (`activity_of`), get a countdown (`auto_start_countdown_s`, 10) and then a
  match; `pool no`, the F8 "Not Now" (`online.pool.decline`) or walking away holds it off for
  `auto_start_cooldown_s` (60). `auto_start = false` keeps only the prompt. Tables in rooms players
  cannot walk into may have a door (`[[tables]] entrance`, `inside`, `interior`), sent as
  `online.pool_door` to players within `door_radius_m` and used like an apartment door. Doors from
  map data are candidates (`door_surveyed = false`, offered with `unsurveyed_doors`); `surveyors`
  confirm them in game with `pool survey <table> entrance|inside` (kept in the store) and try them
  with `pool survey <table> go`. Operators: `pool-table doors`, `pool-table door <id> entrance|inside
  <session>|clear`.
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

**Health, damage and contact (0.2.43).** Characters have `[vitals] max_health` health, 200 in every
built-in mode (twice the game's base, as GTA Online), and the damage matches: a punch 20 (ten from
full health), a firearm hit 25 (eight body hits), at most 200 a second from everyone together. Between
players only ordinary punches and kicks land, and running, jumping or a punch does not knock a player
over (`[combat] players_takedowns = false`, `players_push = false`); NPCs keep the game's full melee.
A car that runs over or rams a player hurts them through the server (`vehicle_hits`). One accepted
hit is one server damage: the victim's game undoes the damage it deals itself through another
player's copy. After an accepted punch the victim's game gets `player.struck {kind, entity}` and
flinches ([configuration](../hosting/configuration.md#health-damage-and-contact-between-players-0243)).

**Starter weapons (0.2.43).** `gameplay.toml [spawn] starter_weapons` gives every player weapons on
joining and again after losing them (death, arrest, a new body), never more ammo for one they still
own, and takes them back when they leave. The SixM Online preset gives a suppressed Klose K17 with 120
rounds; no other server gives any unless it adds the key
([configuration](../hosting/configuration.md#spawn-sixm-0243)). The game gets
`player.starter_weapons {serial, reason, weapons}`.

**NPC loot (0.2.42).** Cash a player picks up from an NPC they killed becomes their character's
SixM cash: the 0.2.42 game reports its wallet and its NPC kills, and the server grants a wallet rise
within `[combat.loot] kill_window_s` (60) of a kill, up to `max_per_pickup`, `max_per_hour` and
`max_per_day` ([configuration](../hosting/configuration.md#combatloot-cash-from-npcs-0242)). It is an
ordinary economy grant (actor `server:npc-loot`, reason "cash picked up from an NPC"), so it shows in
the character's ledger; resources need no change. In the `online` mode the HUD and the F8 wallet show
the character's server cash.

| Resource event | Fields |
|---|---|
| `sixm.combat.hit` | `attacker_session`, `victim_session`, `attacker`, `victim` (character ids), `kind` (`firearm` or `melee`), `damage`, `killed` |
| `sixm.wanted.changed` | `session`, `character_id`, `level`, `was`, `source` (`own`, `shared` or `cleared`), `origin_session`, `reason` |

Both come from the server (`info.source == "host"`). The player's own game is told who killed them
and how long their spawn protection lasts. Stars are shared only with the players in the same
vehicle.

**Raising a wanted level (0.2.43).** `msix.combat.raise_wanted{session, level, label?}` (permission
`sixm.wanted`) gives a playing player at least `level` (1-5) as a shared level labelled `label` (the
game shows "Wanted: <label>", up to 0.2.46 "Wanted: you are with <label>"). It never lowers a level and never spreads to passengers;
it is lost like any shared level (`sixm.wanted.changed` level 0, reason `escaped`). `false` when
`[combat]` is off or the player is not playing. `online.robberies` uses it for everyone inside a
place being robbed.

**The game's wallet (0.2.43).** In the `online` mode the game's pocket cash is the character's SixM
cash both ways (`[economy] game_wallet = "sync"`): a server payment shows in the pocket, and what the
game itself takes (a repair, a shop) is charged to the character. NPC loot is still credited by the
rules above. See [The game's wallet](game-wallet.md).

## PvP protection (0.2.43)

A player's own switch, **F8 > Online > PvP Protection** (page method
`online.freeroam.pvp_protection {enabled}`). While it is on, the player takes no damage from other
players and deals none; the world's damage (falls, fire, NPCs, traffic, police, drowning) is
unchanged. Damage a player's own game deals through another player's copy (running them over, a
punch, an explosion) is undone by the game module.

| `[combat]` key | Default | |
|---|---|---|
| `pvp_protection` | `true` | `false` takes the switch away |
| `pvp_protection_default` | `false` | `true`: on for every character the first time it joins |
| `pvp_protection_cooldown_s` | `30` | between two changes of a player's switch |
| `pvp_protection_combat_s` | `15` | no switching it on this long after a hit between players |

Switching on is refused while wanted or within `pvp_protection_combat_s` of a fight; switching off is
never refused. A character keeps its switch across reconnects for the server's run. The F8 menu
policy's `pvp_protection` feature blocks it per player ([Menu policy](menu-policy.md)). The game
gets `player.pvp_protection {enabled, available, why?}`; the log line is `pvp_protection`.

## Homes for sale and furniture (0.2.43)

> **Experimental.** Tested offline and headless, not yet played in game.

Chat `/homes` or **F8 > Online > Homes** opens the Homes page: listings, your homes, buy (cash first,
then the bank), sell back (60%), set as home, a GPS route and the settings (start at home, start
inside, home notices). Inside your own home, H (or `/furnish`) opens the furniture editor. The
garage keeps several cars; driving your personal vehicle onto your home's garage point parks it and
takes you inside. The whole system, its configuration, its Lua exports and how to turn it on in
another mode are in [Homes, garages and money](property.md).

| Page method | Does |
|---|---|
| `online.property.overview` | Cash, homes owned, your home, the types, notices on |
| `online.property.listings {page, type, show, sort}` | A page of cards |
| `online.property.mine {page}` / `.detail {id}` | Your homes; a home's page |
| `online.property.buy` / `sell` / `pin` / `route {id}` | Buy, sell back, set as home, GPS route |
| `online.property.settings {spawn_at_home?, spawn_inside?, toasts?}` | The settings |
| `online.furniture.session`, `.catalogue {category, search, page}`, `.pieces {page}` | The editor's state, the catalogue, your pieces |
| `online.furniture.place {piece, variant, x, y, z, rz}`, `.move`, `.restyle`, `.remove`, `.undo`, `.redo`, `.done` | Change the room (owner only, inside the home) |

## Street races and the taxi job (0.2.43)

> **Experimental.** Tested offline and headless, not yet played in game.

- **Street races (`online.street`).** Drive next to another player's car and type `/streetrace` (or
  `/streetrace <name> [<stake>]`); they answer `/streetrace accept` or `/streetrace no`. The server
  picks a finish on a road about 1.3 km ahead, counts down where both stand and judges the race from
  the server's positions only (a teleport or a jump loses or voids it). Bets take each racer's own
  cash into `online.activities`' escrow (rank 5+, at most `pair_daily` paid races per pair of
  accounts a day); street rep tiers; car meets are off by default.
- **Taxi (`online.jobs.taxi`).** `/taxi start` in a car with at least two seats: fares come to you,
  each a one-player activity paid by `online.activities` (capped per hour and day). `/taxi call
  [<most $>]` on foot calls a ride from a player on duty; the fare is held in escrow and paid by the
  distance driven.

Both are activity types of `online.activities` (`type_resources`) and may hold stakes
(`stake_resources`). Events: `online.street.challenge`, `countdown`, `started`, `result`;
`online.taxi.fare`, `paid`, `ended`.

## Robberies (online.robberies)

> **Experimental, off by default.** Not yet played in game; turn it on with
> `[resource_config."online.robberies"] enabled = true`.

The game's own robberies (convenience stores, gas stations, liquor stores, jewellery stores, banks)
made shared. Whoever robs runs it in their own game: the clerk, the till, the cases, the vault. The
server keeps one robbery per place and makes it everyone's.

- **Places are learned.** No place ships: when a player's game reports a robbery site no place names,
  the server learns it where it has that player (never a position the client sends). Its kind comes
  from the interior the game says the player stands in (the game's interior names carry their type;
  120 robbable interiors are known), else `default_kind` (`store`), or `site_kinds["<hash>"]`.
  Optional `[[places]]` override them (`id`, `name`, `kind`, `x, y, z`, `radius_m`, `site` for
  shared clerks, `robbery_site`).
- **Start and crew.** A player's own crime inside a place (their wanted level rises) or the game's
  robbery report starts it. Everyone of the session inside, and those who walk in within
  `join_window_s` (20), is the crew. Stars are the game's own: the robber's game and its witnesses
  raise them and the server mirrors them. A kind's optional `wanted_level` (off) makes the server
  raise that level for everyone inside too (`msix.combat.raise_wanted`). A place's shared clerks
  (`[[population.sites]]`, [Shared world](shared-world.md#npc-sites)) put their hands up.
- **Take.** Exactly what the crew's games pick up inside, the game's own amounts, never scaled.
  While a member is inside, the resource claims their game-wallet rises (`msix.combat.claim_cash`,
  permission `sixm.cash.claim`), so they come as `sixm.wallet.rise` with outcome `claimed` and are
  never NPC loot (a till after the clerk was killed included). An ATM withdrawal inside is taken back
  out (`msix.players.game_wallet`). The kind's `max_take` caps the crew's total: an anti-cheat
  ceiling, never meant to cut a real haul.
- **Escape and pay.** The take is split evenly between the crew members who get outside
  `escape_radius_m` (150) with their stars lost for `escape_confirm_s` (10). Death, an arrest (the
  game's bust too), `/rob leave`, leaving or a teleport forfeits a cut. Paid once with request keys,
  cash and RP. A restart ends running robberies unpaid.
- **Limits.** No daily limit. Each place has a cooldown for everyone after any robbery, and each
  account `player_cooldown_s` (300) after one it was in: rob the next place instead.

| Kind | `max_take` | `cooldown_s` | `rp` |
|---|---|---|---|
| `store` | 1,500 | 600 | 150 |
| `gas` | 1,000 | 600 | 120 |
| `liquor` | 1,200 | 600 | 130 |
| `jewelry` | 100,000 | 1,800 | 800 |
| `bank` | 250,000 | 2,400 | 1,500 |
| `atm` | 2,000 | 600 | 60 (guessed; only through `site_kinds` or `[[places]]`) |

- **Events:** `online.robbery.started`, `online.robbery.ended` (`robbery_id, place, kind, site,
  robbery_site, sessions, x, y, z`) for resources; `online.robbery.state` and `online.robbery.ended`
  to players.

## Creator looks (msix.looks)

`msix.looks.people` and `msix.looks.expect` (permission `sixm.looks`) tell the server which models
are the character creator's people and which look each session saved: a player's game may then
show one of those people only as its own saved look. `online.creator` uses them; most resources
never need them. A look record is `{v = 2, model, outfit?, shape, since, changed}`: `shape` holds
`fat` and `muscle` and, when set, `type`, `parts` and `face`, and `outfit` is one of that person's
own outfits (8 hex digits). `online.creator.set` and `creator-set` take them all; the export
`look_of(character_id)` returns the saved look.
