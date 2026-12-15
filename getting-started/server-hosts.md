# Getting started for server hosts

A SixM server runs on Linux, Windows or a Pterodactyl panel. It needs no game, GPU or launcher.
The same program serves freeroam, SixM Online and roleplay servers. This page takes you from
nothing to a running server with you as its owner.

## 1. Install

| Where | Do this |
|---|---|
| Linux VPS or home server (systemd) | `curl -fsSL https://downloads.sixm.win/server/install.sh \| sudo bash` ([Linux](../hosting/linux.md)) |
| Windows PC or server | Download `sixm-server-<version>-windows-x64.zip` from https://downloads.sixm.win/server/, extract it, double-click `start.cmd` ([Windows](../hosting/windows.md)) |
| Pterodactyl | Import the egg from https://downloads.sixm.win/server/egg-sixm.json, create a server, start ([Pterodactyl](../hosting/pterodactyl.md)) |
| The PC you play on | Launcher: **Host a Server**, template "SixM Online freeroam" |

Every path ends with a **join block**: the address, port and TLS key players enter in the launcher
under **Servers > Add server**. It is also saved in `sixm-data/JOIN.txt`. The server listens on
TCP port 30122 by default. At home, forward that port on your router.
Only the host forwards a port; players who join need no router changes.

To appear in the launcher's server list as well, register the server on sixm.win and save the ID
and key on the host (`sudo sixm register`, `register.cmd` or the egg's Registration variables):
see [Registration](../hosting/registration.md). Without it, players add the server by address,
port and TLS key.

An idle server process used about 15-20 MB of RAM and a few percent of one CPU core in our
measurements. Use grows with players and the Lua resources you add; once players join, upload
bandwidth matters most, because every player receives the others' movement from the server.

## 2. Make yourself the owner

Join your own server from the launcher. Then type this in the server console (the server window on
Windows, `sudo sixm cmd ...` on Linux, the **Console** tab in Pterodactyl):

```text
operator set YourName owner
```

You now have the [in-game commands](../hosting/ingame-commands.md): press **Y** in the game and
type `/help`. Add your team with `operator set <name> moderator` (or `admin`, `developer`,
`viewer`). [Operators](../hosting/operators.md) explains the roles.

## 3. Choose the kind of server

One line at the top of `sixm-data/gameplay.toml` decides what kind of server this is:

```toml
mode = "roleplay"      # or "freeroam" or "online"
```

Then restart the server. Two things to know first:

- The preset's `gameplay.toml` sets most sections itself, and `gameplay.toml` wins over the mode.
  Start from the resources repository's
  [`modes/gameplay.toml`](https://github.com/PlaySixM/resources/blob/main/modes/gameplay.toml)
  instead; the `mode` line in the server log lists any setting your file still overrides.
- A roleplay server needs a few resources from the
  [resources repository](https://github.com/PlaySixM/resources).
  [Server modes](../developers/server-modes.md) and [Roleplay](../developers/roleplay.md) say which.

## 4. Add resources

A resource is a folder in `sixm-data/resources/`. To add one:

1. Copy its folder into `resources/`.
2. Read the permissions its `resource.toml` asks for, and grant the ones you agree with in
   `gameplay.toml` under `[grants]`. Grant money permissions (`economy.admin`) only to resources
   you trust.
3. If it has player commands, add them to `[player_commands] allowed`.
4. Restart the server (grants are read at start), or, for a resource that needs no new grants,
   type `resource refresh` and `resource ensure <id>` in the console.

## 5. Keep it running

- **Updates** are automatic: see [Updating and backups](../hosting/updating.md).
- **Backups:** stop the server and copy `sixm-data`. `state/` holds the world database and the
  server's TLS identity: keep backups private.
- **Problems:** [Troubleshooting](../hosting/troubleshooting.md).

## Next

- [The server manual](../hosting/README.md): every platform, setting and command.
- [Configuration reference](../hosting/configuration.md): `server.toml` and `gameplay.toml`.
- Write your own resources: [Getting started for script developers](script-developers.md).
