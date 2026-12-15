# Host your server

To develop resources you need a server you control. A community server is the SixM server program
plus a data folder. The [hosting guides](../hosting/README.md) cover installation in detail:
[Windows](../hosting/windows.md), [Linux](../hosting/linux.md) and
[Pterodactyl](../hosting/pterodactyl.md). This page is the developer's summary.

## Install

| Where | How |
|---|---|
| The PC you play on | The launcher's **Host a Server**, template "SixM Online freeroam" |
| Windows server | Extract `sixm-server-<version>-windows-x64.zip`, double-click `start.cmd` |
| Linux server | `curl -fsSL https://downloads.sixm.win/server/install.sh \| sudo bash`, or extract `sixm-server-<version>-linux-x64.tar.gz` and run `./start.sh` |
| Game panel | The SixM Pterodactyl egg, https://downloads.sixm.win/server/egg-sixm.json |

The first start creates the data folder from the freeroam preset: the same resources, grants and
world as the official SixM Online server, as a community realm with its own database.

## Choose the kind of server

One line at the top of `gameplay.toml`, `mode = "roleplay"` (or `freeroam`, `online`, or your own),
or the environment variable `SIXM_MODE`. The mode starts its resources and sets commands, interface,
spawn and world; `gameplay.toml` changes any of it. See [Server modes](server-modes.md).

## The data folder

```text
gameplay.toml        resources' grants, player commands, settings per resource, gameplay rules
server.toml          name, ports, operator roles, management API keys
resources/           one folder per resource, named after its id
modes/               your own server modes, <name>.toml (optional)
operators.toml       your team (written by the server)
state/               the database and logs (written by the server)
```

A resource is a folder under `resources/`. Copy it there, grant its permissions and start it.
Nothing else needs a restart except grant changes.

## Settings for resources (`gameplay.toml`)

```toml
[grants]                                  # what each resource may use: requested AND granted
"acme.taxi" = ["commands.register", "store", "ui.methods", "ui.events"]

[player_commands]                         # resource commands players may run (/acme-taxi-hello)
allowed = [..., "acme-taxi-hello"]
no_session = []                           # commands that do not get the player's session first

[resource_config."acme.taxi"]             # overrides keys of the resource's config.toml
greeting = "Welcome"

[resource_api.namespaces]                 # extra UI method and event names for a resource
"acme.taxi" = ["taxi.*"]
[resource_api.ui]                         # UI ids (page folders) a resource may address
"acme.taxi" = ["taxi"]

[development]                             # development servers only
watch_resources = true                    # resource watch on from the start
```

The [configuration reference](../hosting/configuration.md) lists every section.

## Console commands for resources

The console is the server's standard input (`--console 1`, the default of the start scripts and
the Pterodactyl egg). The management API runs the same commands.

| Command | Does | Permission |
|---|---|---|
| `resource list` | Every resource with version and state | `resources.list` |
| `resource info <id>` | State, version, folder, dependencies and dependents, permissions requested, granted and missing, counts, last error | `resources.list` |
| `resource refresh` | Rescans `resources/` and adds new folders (stopped) | `resources.manage` |
| `resource ensure <id>` | Starts a stopped resource, restarts a running one; finds a new folder by itself | `resources.manage` |
| `resource start <id>` / `stop <id>` / `restart <id>` | Lifecycle. Dependencies start first; dependents stop first and restart with it | `resources.manage` |
| `resource watch on` / `off` / `status` | Hot reload: a saved file restarts its resource | `resources.manage` |
| `script <command> [args]` | Runs a command a resource registered, as the console | `resources.commands` |

An official SixM Online server refuses `resource refresh`, `resource watch` and ensuring an unknown
resource while it runs: its isolation check runs at start.

## Your team

`operator set <account> <role>` in the console makes someone an operator: `owner`, `admin`,
`developer`, `moderator` or `viewer`. A `developer` may restart resources from the in-game chat
(`/resource restart <id>`). See [Operators](../hosting/operators.md) and
[In-game commands](../hosting/ingame-commands.md).

Custom roles and permissions go in `server.toml`:

```toml
[[roles]]
name = "taxi-dispatch"
permissions = ["acme.taxi.dispatch"]
```

A resource checks them with `msix.players.allowed{session = s, permission = "acme.taxi.dispatch"}`
(it needs the `sixm.players.permissions` grant).

## Logs

The server writes one JSON object per line on standard output. The ones a developer reads most:

| `event` | When |
|---|---|
| `resource_log` | A resource called `msix.log.*` or `print` (`resource`, `level`, `message`) |
| `resource_failed` | A resource did not start at server start (`error` names the file and line) |
| `resource_problem` | A folder under `resources/` has an invalid manifest |
| `resource_permissions_missing` | A resource requested permissions the server did not grant, with the fix |
| `resource_reload` | The watcher restarted a resource (`ok`, `message`) |
| `console` | The reply to a console command |

Script errors at run time (in an event, a timer or a command) are logged with the script location
and a stack trace. A resource that fails 20 times in 10 seconds is stopped.
