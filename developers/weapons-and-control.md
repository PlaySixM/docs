# Weapons, handcuffs and the engine, per player

**Not yet seen in the game.** The server side is tested with stand-in players.

From 0.2.49. For police and army jobs, shops that sell weapons, minigames and rescue services. Nothing here happens to
anybody until a resource asks for it, and a game that is too old for it (up to 0.2.48) ignores it without an error: do not
build a rule on it alone.

## Weapons

Permission `sixm.weapons`. A weapon is the game's name (`"WEAPON_PISTOL"`) or its hash (`"0x5875B5DC"`); `ammo` is a whole
number from 0 to 9999.

```lua
-- An officer goes on duty: exactly these weapons, everything else goes.
msix.weapons.set({session = session, weapons = {
  {weapon = "0x5875B5DC", ammo = 120},
  {weapon = "WEAPON_STUNGUN"},
}})
msix.weapons.give({session = session, weapon = "0x5875B5DC", ammo = 60})   -- one more, or its rounds again
msix.weapons.remove({session = session, weapon = "WEAPON_STUNGUN"})
msix.weapons.release({session = session})                                  -- off duty: no longer looked after
```

| Function | Does |
|---|---|
| `msix.weapons.give{session, weapon, ammo?}` or `{session, weapons = {{weapon, ammo?}, ...}}` | Gives up to 16 weapons. Afterwards the player has **exactly** `ammo` rounds of that weapon's ammo; without `ammo`, what the game gives with it. For a weapon they already have it sets the rounds |
| `msix.weapons.remove{session, weapon}` or `{session, weapons = {"WEAPON_PISTOL", ...}}` | Takes up to 32 weapons |
| `msix.weapons.set{session, weapons = {{weapon, ammo?}, ...}}` | Exactly these (up to 16), every other weapon goes. `weapons = {}` takes all of them |
| `msix.weapons.release{session}` | Ends a `set`. The player keeps what they carry. `false` when there was none |
| `msix.weapons.list{session}` | The list of a `set` as `give` and `remove` left it: `{{weapon = "0x5875B5DC", ammo = 60}, ...}`; `nil` without a `set` |

- After a `set` the server looks after the list: the player gets it again after a respawn and a reconnection, and the starter
  weapons of `[spawn] starter_weapons` stay away. It ends with `release`, when the character stops playing and when the
  resource that set it stops. A `give` without a `set` is given once and is gone with the body.
- `give`, `remove` and `set` return `false` and do nothing when the player is not playing or is in a minigame's arena (that has
  its own weapons). A wrong name, too many weapons or bad ammo is an error.
- The player's game does it, once they stand alive and free. The server does not count rounds or weapons: after a respawn
  the rounds are the ones your script named, not the ones that were left. What a player picks up in the street is theirs until
  the next `set`.

## Hands up, handcuffs, held in place

Permission `sixm.players.control`.

```lua
msix.players.control({session = session, pose = "cuffed", weapons = false, vehicles = false})
msix.players.control({session = session})   -- free again
```

| Key | |
|---|---|
| `pose` | `"none"`, `"hands_up"` or `"cuffed"`. Everyone near sees it (at most 32 posed players in one instance) |
| `freeze = true` | The player cannot walk |
| `weapons = false` | They cannot draw, shoot or hit. The server also takes no hits of theirs, from two seconds after the call |
| `vehicles = false` | They cannot get into a vehicle or drive |

- Every call is the **whole** state: a key you leave out is normal again.
- It stays through a respawn and a reconnection, and ends when the character stops playing and when the resource that did it
  stops or restarts, so nobody stays cuffed by a script that is gone.
- `msix.players.controlled{session}` returns `{pose, freeze, weapons, vehicles}`, or `nil` when nothing holds the player.
- `false` when the player is not playing or is in an arena.

## The engine

`msix.players.engine{session, on = true}` (the same permission) starts the engine of the vehicle a player drives without
asking for a key, `on = false` stops it. Only for the driver; their game says why when it cannot.

Players have `/engineon` and `/engineoff` where the [menu policy](menu-policy.md) allows them `vehicle_tools`: staff on every
server, everybody with `mode = "everyone"`.

## The account id

`msix.players.identity{session}` (permission `sixm.players.identity`) returns the player's SixM account id, `"sxm_..."`: the
one `operators.toml`, the console and the website show. Use it for a list your server's owner fills in (staff, whitelist). It
stays the same across characters and name changes. `nil` for an unknown session.
