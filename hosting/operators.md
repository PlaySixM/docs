# Server operators

Operators are the host of a SixM server and the people who help run it. Each one is a SixM
account with a role. The role decides which [in-game commands](ingame-commands.md) they can use.
The roles and their permissions are the same as the team roles on the website dashboard:

| Role | Permissions | In game |
|---|---|---|
| `owner` | view, configure, moderate, team, security | Everything below |
| `admin` | view, configure, moderate | Moderation and world settings |
| `developer` | view, configure | World settings and resource restarts |
| `moderator` | view, moderate | Kick, ban, mute and announcements |
| `viewer` | view | The player list with account ids, and server information |

Players without a role can only use `/help`.

## Make yourself the owner

You need your SixM account id (`sxm_` followed by 10 characters). Use one of these methods:

**From the console while you play.** Start the server, join it from the launcher, then type
your in-game name into the server console:

```
operator set YourName owner
```

The console is the server window on Windows, the terminal on Linux, or the **Console** tab in
Pterodactyl. Your role is stored by account id, so it stays after you leave or the server
restarts. Type `players` in the console to see who is connected and their `sixm:sxm_...`
identities.

**From the console with your account id.** This works while you are offline:

```
operator set sxm_0123456789 owner
```

**In gameplay.toml.** Owners listed there are always owners, and only that file can change
them. This suits a panel or an automated install:

```toml
[operators]
owners = ["sxm_0123456789"]
```

Restart the server after you edit `gameplay.toml`.

## Add your team

Use the website or the console. Both methods can be used on the same server.

**On the website.** On the dashboard, open your server and add people under **Team**. The
dashboard applies the team to a connected server within 30 seconds.
It also removes people you remove from the team. These operators are marked `website`.

**In the console.**

```
operator set <sxm_id or name> <role>     give a role (or change it)
operator remove <sxm_id or name>         take it away
operator list                            every operator, with role and source
```

Operators set in the console are marked `local`. The website team never changes or removes
them, even if the team lists the same account. To let the website manage a local operator,
run `operator remove` on it first.

A player who gets a role while online sees a notice and can use the commands right away.

## Where operators are stored

`operators.toml` in the data directory stores operators. It is written when operators change:

```toml
[[operator]]
id = "sxm_0123456789"
role = "moderator"
source = "website"          # or "local"
name = "Ana"                # the name last seen, for your reference
set_by = "api:dashboard"    # console:local, api:dashboard, ...
set_at = 1797270400
```

You can edit it while the server is stopped. On start the server checks each entry. A
malformed file stops the start with an error that names the entry. To keep the list somewhere
else, set `[operators] file = "path/operators.toml"`.

## What the server checks

- **Identity.** The server takes the player from their authenticated connection. A player
  cannot claim another account or a role.
- **Permission.** Each command needs its permission. Other attempts are refused with a message
  that says which permission is missing.
- **Rank.** Each role is also a server role (`sixm-owner`, `sixm-admin`, ...), so kick, ban,
  announce and resource restart run as the operator's own account. The usual rule applies:
  nobody kicks or bans someone who holds permissions they lack. For example, a moderator
  cannot kick an admin or a developer. Nobody bans themselves.
- **Logs.** Every attempt, allowed or refused, is written to the server output as an
  `operator_command` line with the account, name, role, command, target and outcome. It also
  goes to `logs/audit.log`, which the `audit` console command shows. Role changes are logged as
  `operator_changed` with who made them.
- **Bans.** In-game `/ban` and the dashboard's ban use the server's one ban list (`ban list`
  in the console). Either side can lift a ban made by the other.

## For panels and tools

The management API runs `operator set`, `operator remove` and `operator list` like any other
command. They need `sixm.operators.manage` and `sixm.operators.read`. A management API key
always works with source `website`, so a panel key cannot change local operators.
`operator list` returns JSON with every operator (`id`, `role`, `source`, `name`,
`permissions`) and the in-game commands (`name`, `permission`, `usage`).
