# F8 menu policy

**SixM 0.2.43, new default in 0.2.48.** The SixM Menu (F8) is the menu every SixM player has. A server decides who may open
it and which of its features work there: in `gameplay.toml`, and per player from Lua. A roleplay
server can keep the menu for staff only, switch noclip and god mode off for players, or turn the
menu off completely.

**From 0.2.48 players have no mod menu unless your server gives it to them.** The mod menu is the part of F8 that spawns cars, teleports, heals, gives weapons and more. Staff keep it (`admin` and `moderator`; an owner is both). F8 still opens for every player, with the Online page alone: character, homes, races, voice, the player list and leaving. Up to 0.2.47 everyone had everything.

To give the mod menu to everyone, add this to `gameplay.toml` and restart:

```toml
[menu]
mode = "everyone"
```

To give players only their own car:

```toml
[menu]
own_car = true
```

`mode = "freeroam"` and `mode = "heroes"` set `own_car = true` for you. `own_car = false` in your file takes it away.

## Configuration

```toml
[menu]
mode = "everyone"                 # the mod menu for "everyone", for "roles" (only `roles`), or F8 "off". Left out: staff only
roles = ["admin", "moderator"]    # mode = "roles": who may open it
own_car = true                    # without a mode: every player may still spawn, lock and repair a car (0.2.48)

[menu.features]                   # true / "allow", false / "deny", or the roles that keep it
teleport = ["admin", "moderator"]
vehicle_spawn = true
god_mode = ["admin"]
never_wanted = false
noclip = ["admin"]
spectate = ["admin"]
appearance = false                # your framework has its own character creator
```

| `mode` | Who opens F8 |
|---|---|
| not set | Every player, for the Online page. The mod menu is for `admin` and `moderator`, and for whoever `[menu.features]` names |
| `everyone` | Every player, mod menu included. `[menu.features]` still applies |
| `roles` | Players holding one of `roles`. For anyone else F8 shows one short notice, "The menu is turned off on this server", then does nothing |
| `off` | Nobody, owners included. A resource can still open it for one player (`msix.menu.set_policy`) |

A `[menu.features]` table without a `mode` is fine: what it names is as it says, the rest is for staff. With a `mode`,
what it does not name is allowed. A bad value stops the server with the key's name.

Without a `mode` the server says at start what players get, in a line with `menu_default`. Three features stay for everyone
unless you switch them off: `player_list`, `appearance` and `pvp_protection`.

### Features

| Feature | In the menu | The server also refuses |
|---|---|---|
| `teleport` | Teleport (the waypoint, places, saved locations, coordinates), its hotkeys, Online > Players > Teleport to Player | `online.players.teleport`, `player-teleport` |
| `vehicle_spawn` | The vehicle spawner, spawn by model, saved vehicles; delete, lock and unlock of the spawned car | `online.freeroam.spawn`, `.delete`, `.lock`, `.unlock`; `spawncar`, `dv`, `lock-car`, `unlock-car` |
| `vehicle_tools` | The Vehicle page: repair, protection, performance, mods and paint, jump, auto drive; their hotkeys; `/engineon` and `/engineoff` (0.2.49) | `online.freeroam.repair`, `repair-car` |
| `god_mode` | Player > God Mode and Health & Abilities | `online.freeroam.heal`, `heal-self` |
| `never_wanted` | Player > Wanted Level and Heat | |
| `weapons` | Weapons: give weapons, ammo, loadouts | |
| `noclip` | Player > Movement (noclip, run speed, super jump, freeze); the noclip hotkey | |
| `freecam` | Creator & Freecam; its hotkey | |
| `sandbox` | Ped spawner, bodyguards, spawn by hash, the Spooner and the sandbox toys | |
| `visuals` | Visuals: ESP, radar, info panel, markers, crosshair | |
| `player_list` | Online > Players and the waypoints to players | `online.players.list`, `online.players.waypoint`; `player-list`, `player-waypoint` |
| `spectate` | Online > Players > a player > Spectate | `online.players.spectate`, `player-spectate` (stopping never) |
| `appearance` | Online > Character (SixM's character creator) | `online.creator.set`, `.reset`; `creator-set`, `creator-reset` (reading a look never) |
| `pvp_protection` | Online > PvP Protection: no damage to or from other players ([SixM Online](sixm-online.md#pvp-protection-0243)) | `online.freeroam.pvp_protection`; a protection that was on is switched off |

Time and weather, traffic, money and the wardrobe are always the server's in SixM; they are not
features here.

### Roles

A role name is 1-32 of `a-z 0-9 _ -`. A player holds:

- their operator role (`owner`, `admin`, `developer`, `moderator`, `viewer`;
  [operators](../hosting/operators.md)) and every role it inherits: an owner is also an admin, a
  moderator and a viewer; an admin a moderator and a viewer; a developer a viewer;
- their roles from `server.toml [[roles]]` and the roles those inherit;
- roles a resource gives them for the menu (`msix.menu.set_policy{roles = ...}`).

Role changes (an operator added on the website, `operator set` in the console) reach the player's
game within a second.

## What players see

A player without any mod feature sees the Online page alone, without locked rows (SixM 0.2.48; an older SixM shows them
as LOCKED). Otherwise a blocked feature's rows show a **LOCKED** badge, greyed, with "Disabled on this server." as their
description; pressing one says "Teleport: Disabled on this server". A toggle that was on (god mode
switched on in single player) is switched off when the policy arrives. A blocked hotkey does
nothing and says the same. When the policy changes while the menu is open, the page updates at
once; when the menu is turned off while open, it closes.

The policy only applies while the player is on your server. In single player F8 is the full menu.

## Lua

Permissions: `sixm.menu.read` for `get_policy`, `sixm.menu.manage` for `set_policy`. Request them in
`resource.toml` and grant them in `gameplay.toml [grants]`. Reference: [msix.menu](../reference/msix.menu.md).

| Function | Returns |
|---|---|
| `msix.menu.get_policy(session)` | `{session, enabled, mode, features = {teleport = true, ...}, roles = {...}, overridden}`, or `nil` when the session is not playing |
| `msix.menu.set_policy(session, {enabled = bool, roles = {...}, features = {name = bool}})` | The new policy (`get_policy`'s shape). The player's game is told at once |
| `msix.menu.set_policy(session, nil)` | Clears this resource's word: the configuration applies again |

`set_policy`'s word wins over the configuration for that player: `enabled` opens or closes the menu,
each listed feature is switched on or off, and `roles` are held for the configuration's rules.
Unset fields keep the configuration's. It lasts until it is cleared or the player leaves (a lost
connection keeps it for the reconnect). An unknown key or feature, or a value that is not `true` /
`false`, raises an error.

```lua
-- A framework makes someone an admin: the configuration's admin rules now apply to them.
msix.menu.set_policy(session, {roles = {"admin"}})

-- On duty: noclip and god mode for this officer only.
msix.menu.set_policy(session, {roles = {"police"}, features = {noclip = true, god_mode = true}})

-- A player in a cutscene or in jail: no menu at all.
msix.menu.set_policy(session, {enabled = false})
```

### Event `sixm.menu.blocked`

`{session, character_id?, feature, method, source}` when a player tries a blocked feature. `source`
is `"server"` when the server refused one of the actions above (`method` is the UI method or
command), `"menu"` when the menu reports a press of a locked row or hotkey (`method` is empty). At
most one per player and feature every 2 s.

```lua
msix.on("sixm.menu.blocked", function(e)
  if e.source == "server" then msix.log.warn(e.session .. " tried " .. e.method) end
end)
```

The [resources](https://github.com/PlaySixM/resources) repository has `example.menu_policy`, a
complete resource: framework admins, a duty toggle and blocked attempts. The test kit has
`s:menu{...}` for the `[menu]` table, `s:player{roles = {...}}`, `s:menu_policy(session)` and
`s:menu_set(session, t)` ([Testing](testing.md)).

## What the server enforces, and what it cannot

The server refuses every action it serves itself when the feature is blocked for that player: the
UI methods in the table above, whoever sends them (the menu, a page, a modified game), and the
typed commands behind them. A modified game gets no vehicle, heal, repair, teleport to a player,
spectate, player list or look change from a blocked feature.

What the menu does on the player's own game (god mode, noclip, never wanted, weapons, ESP, the
sandbox, teleporting to a map place) never reaches the server: the menu hides it, but a modified
game or another mod menu could still do it. The server's own checks stay, whatever the policy:
other players' hits are decided by the server, wanted levels are shared by the server, and a jump
of position is treated as a teleport (`[combat] teleport_detect_m`). For roleplay servers that must
be sure, watch `sixm.menu.blocked` and keep your own server-side checks (positions from
`msix.world.player_pose`).
