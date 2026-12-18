# Server manual

How to install, configure, run and update a SixM community server. Community servers run the same
freeroam world as the official SixM Online server: the same resources, grants, vehicles, world and
interface, as `realm = "community"` with their own database. These guides describe SixM 0.2.40.
New here? [Getting started for server hosts](../getting-started/server-hosts.md) is the short path,
step by step.

| Install | Configure | Run |
|---|---|---|
| [Linux in one line](linux.md) | [Configuration reference](configuration.md): `server.toml`, `gameplay.toml`, start options, console commands | [Operators and roles](operators.md) |
| [Windows](windows.md) | [Server modes](../developers/server-modes.md): freeroam, SixM Online, roleplay or your own | [In-game commands](ingame-commands.md) |
| [Pterodactyl](pterodactyl.md) | [Roleplay base](../developers/roleplay.md) | [Updating and backups](updating.md) |
| [Docker](docker.md) (not published yet) | [Adding resources](../developers/host-your-server.md#settings-for-resources-gameplaytoml) | [Troubleshooting](troubleshooting.md) |

## Quick start

| Where | Do this | Guide |
|---|---|---|
| Linux VPS or home server (systemd) | `curl -fsSL https://downloads.sixm.win/server/install.sh \| sudo bash` | [Linux](linux.md) |
| Pterodactyl | Import [egg-sixm.json](https://downloads.sixm.win/server/egg-sixm.json), create a server, start | [Pterodactyl](pterodactyl.md) |
| Windows | Extract the zip, double-click `start.cmd` | [Windows](windows.md) |
| Docker | Not published yet | [Docker](docker.md) |
| The PC you play on | The Windows zip, next to the game | [Windows](windows.md) |

To be listed in the launcher, register the server on sixm.win and save its ID and key on the host
(`sudo sixm register`, `register.cmd`, the egg's Registration variables): see
[Registration](registration.md). `sudo sixm doctor` / `doctor.cmd` checks every step.

Every path ends the same way. Once the server is up it prints what players enter in the
launcher (**Servers > Add server**): the address, the port and the TLS key. The same is saved in
`sixm-data/JOIN.txt`. Then join it and make yourself the owner with
`operator set YourName owner` in the server console ([Operators](operators.md)).

## What a server needs

- **One open TCP port** (30122 by default) that players can reach. At home, forward it on your
  router; behind carrier-grade NAT, use a VPS. Only the host forwards a port: players joining a
  server need no port forwarding.
- **Little memory and CPU.** An idle server process used about 15-20 MB of RAM and a few percent
  of one core in our measurements. Use grows with the number of players and the Lua resources
  you add.
- **Upload bandwidth** matters most once players join: every player receives the others'
  movement from the server.
- Linux x64 (glibc) or Windows x64. No GPU and no copy of the game are needed on the server.

The server keeps itself current. The Linux service checks every hour and updates while nobody
is playing. Pterodactyl, Windows and the plain archive update at every start. Each update keeps
the previous version and a backup of the world. The common mistakes stop the start with one
sentence that says what to do:

- the port is already in use, naming the program;
- the wrong CPU architecture;
- an old glibc;
- OpenSSL or the Visual C++ runtime is missing.

| Reference | For |
|---|---|
| [Registration](registration.md) | Listed in the launcher: register on sixm.win, the heartbeat, the doctor, "unverified" and "not listed" |
| [Configuration reference](configuration.md) | Every setting, start option, environment variable and console command |
| [Operators](operators.md) | Make yourself the owner and add your team (console or website) |
| [In-game commands](ingame-commands.md) | `/kick`, `/ban`, `/time` and the other commands operators type in the chat |
| [Updating and backups](updating.md) | Automatic updates on every platform, pinning a version, rolling back |
| [Troubleshooting](troubleshooting.md) | Start failures, players who cannot join, resources that fail |
| [Operator roles](../reference/operator-roles.md) | Each role's permissions and in-game commands, generated from the SDK |
| [Scripting manual](../developers/README.md) | Server modes, your own resources, hot reload and the offline test tools |

## Server artifacts

Like FiveM's server artifacts, each release has one archive per platform, published at
`https://downloads.sixm.win/server/<version>/` and attached to the
[server releases](https://github.com/PlaySixM/server/releases):

| File | Contents |
|---|---|
| `sixm-server-<version>-windows-x64.zip` | `bin/` (server, MSix libraries, status client), `presets/freeroam/`, `setup.ps1`/`.cmd`, `start.ps1`/`.cmd`, `status.ps1`, `lib/`, `notices/`, `README.md`, `VERSION`, `BUILDINFO`, `SHA256SUMS` |
| `sixm-server-<version>-linux-x64.tar.gz` | The same, with `setup.sh`, `start.sh`, `status.sh` and `linux/` (the `sixm` command and the systemd units that `install.sh` installs) |
| `install.sh` | The one-line Linux installer, published as `https://downloads.sixm.win/server/install.sh` |
| `SHA256SUMS`, `*.sha256` | Checksums |

`https://downloads.sixm.win/server/latest.txt` names the newest version. The 0.2.43 files:

| Download | Address |
|---|---|
| Linux, one line | `curl -fsSL https://downloads.sixm.win/server/install.sh \| sudo bash` |
| Linux archive | https://downloads.sixm.win/server/0.2.43/sixm-server-0.2.43-linux-x64.tar.gz (and `.sha256`) |
| Windows | https://downloads.sixm.win/server/0.2.43/sixm-server-0.2.43-windows-x64.zip (and `.sha256`) |
| Pterodactyl egg | https://downloads.sixm.win/server/egg-sixm.json |
| SDK, resource template, examples | [PlaySixM/sdk](https://github.com/PlaySixM/sdk), [PlaySixM/resource-template](https://github.com/PlaySixM/resource-template), [PlaySixM/resources](https://github.com/PlaySixM/resources) |

The **freeroam preset** is the official server's configuration with four changes: the community
realm, a new server id, its own database, and the listing mode and tags. Its resources are the
character resource, the `online.*` resources and `vehicles.freeroam` (21 resources in 0.2.43: `online.property`, `online.furniture`, `online.bank`, `online.street`, `online.jobs.taxi` and `online.robberies` are new since 0.2.42). Its `gameplay.toml` admits players on their verified sign-in when the account service cannot be reached (`[auth] online_status_unavailable = "admit"`). The launch flags in
`presets/freeroam/launch.args` are the official server's, including proximity voice (`--voice 1`).

No artifact carries a private key or server state. Setup creates every server's TLS identity on
the operator's machine. Keep `sixm-data/state/tls` private: anyone with it can impersonate your
server.

The example resources are in the [SixM resources](https://github.com/PlaySixM/resources) repository.
