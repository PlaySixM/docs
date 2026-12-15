# Commands and permissions

SixM has two kinds of permissions, and a command usually involves both:

- **Resource permissions** say what a resource may do: register commands, use the store, move
  money. The resource asks for them in `resource.toml`; the server owner grants them in
  `gameplay.toml [grants]`.
- **Player permissions** say what a player may do: kick, set the time, use your dispatcher
  command. They come from the player's roles: operator roles (owner, admin, developer, moderator,
  viewer) and custom roles in `server.toml`.

SixM 0.2.38.

## Commands

Permission `commands.register`.

```lua
msix.commands.register("acme-taxi-call", "acme-taxi-call <where>: call a taxi", function(args, invoker)
  -- args: the words after the name, as strings. invoker = {name = ..., console = true or false}
  return "A taxi is on its way."   -- the reply, shown to whoever ran it
end)
```

- **Names:** 1 to 32 of lower-case letters, digits, `_` and `-`, unique on the server. Prefix them
  with your resource's name to avoid clashes. 64 commands per resource.
- **Reply:** the handler's return value goes back to the caller. An `error()` reports a failure
  to the caller and is logged.
- **Console:** `script acme-taxi-call airport` runs it as the console (`invoker.console = true`).

### Player commands

Players run a command from the chat as `/acme-taxi-call airport` once the owner allows it:

```toml
# gameplay.toml
[player_commands]
allowed = [..., "acme-taxi-call"]
```

For a player, **the server inserts the player's own session as `args[1]`**. Your handler knows who
called, and nobody can act for someone else:

```lua
msix.commands.register("acme-taxi-call", "acme-taxi-call <where>", function(args, invoker)
  local session, where = args[1], args[2]
  if invoker.console then session, where = nil, args[1] end   -- the console has no session
  ...
end)
```

Map the session to the character before you act for the player (permission `sessions.read`):

```lua
local ok, character_id = pcall(msix.session.character, {session = session})
if not ok then return "Choose a character first." end
```

- A command not in `allowed` is refused for players. Operator commands are never player commands,
  and a name that is also an operator command stays the operator command.
- `[player_commands] no_session` lists commands that do not get the session first.
- Players run at most 5 commands a second (bursts of 10): `[limits] commands_per_second` and
  `command_burst` in `gameplay.toml`.
- Pages can run allowed commands too, the same way.

## Resource permissions

```toml
# resource.toml
permissions = ["commands.register", "sessions.read", "store"]
```

```toml
# gameplay.toml
[grants]
"acme.taxi" = ["commands.register", "sessions.read", "store"]
```

A resource holds what it requested **and** was granted, plus a baseline every resource has:
`log`, `events.listen`, `events.emit`, `timers`, `exports`, `resources.call`, `files.read`. A call
without the permission raises `<function> requires permission '<permission>'`. When a resource
requests something that is not granted, the server says so at start with the line to add.
Grants are read at start: restart the server after changing them.

```lua
if not msix.has_permission("store") then msix.log.warn("running without the store") end
```

[Permissions](../reference/permissions.md) lists every permission and the functions it unlocks.
Ask for as few as you can: each one is something the owner must decide to trust.

## Player permissions

### Operator roles

The owner gives people roles in the console (`operator set <name> moderator`) or on the website
([Operators](../hosting/operators.md)). Each role holds permissions:

| Role | Holds (with what it inherits) |
|---|---|
| `viewer` | `sixm.view`, `server.status`, `players.list` |
| `moderator` | viewer's, plus `sixm.moderate`, `players.kick`, `bans.read`, `bans.manage`, `server.announce` |
| `developer` | viewer's, plus `sixm.configure`, `resources.list`, `resources.manage` |
| `admin` | moderator's, plus `sixm.configure`, `resources.list`, `resources.manage` |
| `owner` | admin's, plus `sixm.team`, `sixm.security`, `allowlist.read`, `allowlist.manage`, `sixm.operators.read` |

### Custom roles

Add your own roles and permissions in `server.toml`, and give them to accounts:

```toml
# server.toml
[[roles]]
name = "dispatcher"
permissions = ["acme.dispatch.send"]

[access.assignments]
"sixm:sxm_0123456789" = ["dispatcher"]
```

### Checking a player's permission

Permission `sixm.players.permissions`:

```lua
if not msix.players.allowed({session = session, permission = "acme.dispatch.send"}) then
  return "You are not a dispatcher."
end
```

`msix.players.allowed` checks the player's operator role and custom roles. It returns `false`
for an unknown session. To read the operator role itself, use `msix.players.status{session}`
(permission `sixm.players.status`): `{ping_ms?, role?}`.

Name your permissions after your resource (`acme.dispatch.send`), so owners can tell where they
come from, and list them in your README.

## Putting it together

[A /command with a permission](../cookbook/command-with-permission.md) and
[An admin command](../cookbook/admin-command.md) are complete, tested resources. The
`roleplay.jobs` resource checks job bosses, staff roles and a custom permission together
([Roleplay](roleplay.md#roles-and-permissions)).

## Testing

```lua
test("only dispatchers may dispatch", function(s)
  s:stub("players.allowed", function(q) return q.session == "s1" end, "sixm.players.permissions")
  s:stub("session.list", function() return {} end, "sessions.read")
  local player = {name = "Bo", console = false}
  test.eq(s:command("dispatch", {"s2", "hello"}, player), "You are not a dispatcher.")   -- a player: session first
  test.eq(s:command("dispatch", {"hello"}), "Sent to 0 players.")                       -- the console
end)

test("without the grant the command does not exist", function(s)
  s:deny("commands.register")              -- before the resource starts
  test.fails(function() s:start() end, "requires permission 'commands.register'")
end)
```
