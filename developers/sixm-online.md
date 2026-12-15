# SixM Online for resource developers

SixM Online is the `online` [server mode](server-modes.md): freeroam plus activities and on-foot
trials, sessions, homes, a personal vehicle, a character creator, and rank and RP. It is made of
ordinary Lua resources that ship with the server. Your resources can sit beside them, add activity
types, and talk to the SixM Online interface. SixM 0.2.39.

## The resources

| Resource | Does | Player commands |
|---|---|---|
| `online.progression` | Rank and RP per character (official realm only), the realm check | `online-profile` |
| `online.activities` | Activity types and instances: lobby, countdown, results, rewards from a ledger | `activities`, `activity-join`, `activity-leave`, `activity-invite` |
| `online.races` | Checkpoint races on foot (vehicle races are off until the game supports them) | `race` |
| `online.sessions` | Public, solo and invite-only sessions (instances) | `online-session`, `session-public`, `session-solo`, `session-invite-only`, `session-invite`, `session-accept` |
| `online.homes` | An apartment per character and spawning at home | `home`, `home-move`, `home-spawn`, `home-route` |
| `online.garage` | A personal vehicle: register the car you drive, delivery on join and on request | `pv`, `pv-register`, `pv-request`, `pv-release` |
| `online.creator` | The character creator: one of the game's own people, kept with the character | `creator`, `creator-set`, `creator-reset` |

They are in every server package under `presets/freeroam/resources/` and in `examples\` of the
launcher's install folder. Each one acts only for the caller: the server inserts the caller's own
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
| `register_type{id, description, mode, min_players, max_players, requirements, lobby_ms, countdown_s}` | Registers an activity type |
| `create(type_id, {name, key, max_players, min_players, lobby_ms, countdown_s, invite_only, rewards, data})` | Opens an instance; returns its id |
| `invite(instance_id, session)`, `join(instance_id, session)`, `leave(session, reason)` | Invitations and participants |
| `finish(instance_id, character_id, {time_ms})` | A participant finished: paid at once by position. Refused unless the instance is active and the character still racing |
| `complete(instance_id, "finished" \| "cancelled")` | Ends the instance; participants still racing get the DNF reward on `finished` |
| `instance(instance_id)`, `list()` | Snapshots |

Events from `online.activities` (check `info.source == "online.activities"`):
`online.activity.lobby`, `online.activity.joined`, `online.activity.left`,
`online.activity.countdown`, `online.activity.started`, `online.activity.ended`.
`online.progression` emits `online.rank_up`.

A player who leaves or disconnects before finishing gets nothing for that instance.
`online.races` is the complete example of a type resource.

## Talking to the SixM Online interface

`msix.ui.send{session, name, data}` (permission `sixm.ui.send`) sends an `online.*` event to one
player's game. The game understands these:

| Name | Data | Shows |
|---|---|---|
| `online.notify` | `{text}` | A notification. `~y~`, `~b~`, `~s~` colour the text |
| `online.objective` | `{text, x?, y?, z?}` | The objective line, and a GPS route when a point is given. `text = ""` clears it |
| `online.blips` | `{layer, blips = {{id, kind, x, y, z}, ...}}` | Map blips for one layer (up to 32 characters), replacing that layer. `kind`: `home`, `race`, `race_finish`, `player`, `objective`, `objective_minor`, `vehicle` |

Use a layer name of your own (`"acme.darts"`) so you never replace another resource's blips. Every
other `online.*` name is ignored by the game. Treat this as presentation only: the server state is
what counts, and the game may not show everything yet (blips and markers are still being checked
in game).

## Headings and angles

Every heading in the Lua API, in these events and in configuration is in **degrees**, clockwise
from +Y. In the current game build the game's own natives (`SET_ENTITY_HEADING`, `GET_ENTITY_HEADING`,
`SET_CAM_PARAMS` rotation) work in **radians**; SixM's game module converts at the native call.
Do not convert headings in Lua.

## Coming in 0.2.40

Not released yet; planned for SixM 0.2.40:

- **New resources:** `online.missions` (co-op missions with a lobby, player caps and capped
  rewards), `online.social` (emotes and name tags), `online.minigolf` and `online.pool`, all as
  activity types of `online.activities`.
- **online.activities:** `finish` takes a per-player `{cash, rp}` share (still capped), a new
  `start(instance_id)` export starts a ready lobby, and `create` takes `start_when_full = false`.
- **Combat:** `gameplay.toml [combat]` (damage between players decided by the server, a shared
  wanted level, respawn points, regeneration, items). Resource events `sixm.combat.hit` and
  `sixm.wanted.changed`; `player.died` names the `killer`.
- **Looks:** `msix.looks.people` and `msix.looks.expect` (permission `sixm.looks`), and body shape
  in the creator's look.
- New blip kinds `pool`, `mission` and `golf`.
