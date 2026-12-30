# Host a SixM server on Pterodactyl

**Pterodactyl** is a web panel that many game hosting companies use to run game servers. An **egg**
is a file that tells the panel how to install and start one kind of server. This page is for you if
you run your own panel or your host lets you import eggs. Renting from a company that already
offers SixM? The egg is usually imported already, so start at step 3.

## What you need

- A Pterodactyl 1.x panel where you can use the admin area (to import an egg).
- A node with one free port allocation, for example 30122, reachable from the internet over TCP.
- 1024 MB of memory and 1024 MB of disk for the server.

## Set up

1. Download the egg: https://downloads.sixm.win/server/egg-sixm.json (the same egg is
   [egg-sixm.json](egg-sixm.json) in this folder).
2. Admin area: **Nests** > create a nest (for example "SixM") > **Import Egg** > select the file.
3. Create a server with the "SixM Freeroam" egg: one port allocation (for example 30122), 1024 MB
   memory, 1024 MB disk, the Ubuntu 24.04 image.
4. When the install has finished, start it.
5. To change the name players see, open the server's **Startup** tab, set **Server Name** and select
   **Restart**.

## Check it worked

When the server is up, the console prints what players enter in the launcher:

```
================================================================================
  SixM server "My SixM server" is up (version 0.2.40, up to 16 players)

  Players join in the SixM launcher: Servers > Add server
    Address   the address your panel shows for this server
    Port      30122
    TLS key   sha256/...
  ...
```

The panel shows the address and port in the server's header. The block is also saved in
`sixm-data/JOIN.txt`.

Join it: in the launcher, go to **Saved Servers > Direct connect**, enter the address, port and TLS
key, and select **Save and connect**.

Become the owner: join, then type `operator set YourName owner` in the **Console** tab. From then
on you have the [in-game commands](ingame-commands.md). [Operators](operators.md) explains the
roles.

## Variables

| Variable | Default | Notes |
|---|---|---|
| Server Name (`SERVER_NAME`) | My SixM server | 1 to 64 characters; no `"`, `\`, `$` or backtick |
| Server Description (`SERVER_DESCRIPTION`) | the freeroam description | Up to 240 characters |
| Max Players (`MAX_PLAYERS`) | 16 | 1 to 64 |
| Auto Update (`SIXM_AUTO_UPDATE`) | 1 | 1: every start installs the newest server first. 0: off |
| SixM Version (`SIXM_VERSION`) | latest | Admin only. An exact version stays on it |
| Download URL (`DOWNLOAD_URL`) | empty | Admin only. A custom build to install; it is never auto-updated |
| Registration ID (`SIXM_REGISTRATION_ID`) | empty | Lists the server in the launcher: the ID of a registration created at https://sixm.win/developers (`srv_` and 24 characters). Empty: not registered; players add the server by address, port and TLS key |
| Registration Key (`SIXM_REGISTRATION_KEY`) | empty | The key sixm.win showed once with the registration (`sm1_` and 43 characters). Keep it private |

They are written to `sixm-data/server.toml` at every start. The port is the primary allocation.
SixM uses TCP only. Leave both Registration variables empty if you do not want the server listed;
fill them and **Restart** to list it ([Registration](registration.md)). An egg imported before 0.2.40
has no Registration variables: import the new egg again to get them.

## Updates

With Auto Update on, every start checks for a newer server. When there is one it downloads it,
checks its SHA-256 and every file, backs up `sixm-data/state` to `sixm-data/backups` (the newest
three are kept), replaces `sixm-server/` (the previous one stays in `sixm-server.previous`) and
starts it. A **Restart** is an update. With Auto Update off, **Reinstall** updates.
`sixm-data/` keeps the world, configuration and TLS identity either way, so the pin stays.

A server installed before auto-update existed (SixM 0.2.37 and older) needs one **Reinstall** to
get a server that updates itself.

A 0.2.48 server updates to 0.2.49 in the same way; there is nothing to add ([Upgrading to 0.2.49](../developers/upgrading.md#from-0248-to-0249)).

A 0.2.47 server updates to 0.2.48 at its next **Restart** with Auto Update on. After that [**players lose the mod menu**](../developers/upgrading.md#players-lose-the-mod-menu) unless your `gameplay.toml` gives it to them.
A 0.2.46 server does the same; it also needs [four lines](../developers/upgrading.md#four-lines-under-grants) under `[grants]`.
It also updates SixM's own resources in
`sixm-data` that you never edited ([Upgrading to 0.2.48](../developers/upgrading.md#from-0247-to-0248)).

A 0.2.42 server updates to 0.2.43 at its next **Restart** with Auto Update on; the 0.2.42 egg is
enough. Copy the new SixM Online resources into `sixm-data` with the file manager afterwards
([Upgrading to 0.2.43](../developers/upgrading.md#from-0242-to-0243)).

A 0.2.41 server updates to 0.2.42 at its next **Restart** with Auto Update on, with the egg you
already have. Import the new [egg-sixm.json](egg-sixm.json) over the old egg anyway (Nests > Import
Egg, or update the existing egg): hotfix versions after 0.2.42 may carry a fourth number
(`0.2.42.1`), and an older egg's installer stops on them with `SIXM_VERSION must be latest or look
like 0.2.37` on an install or **Reinstall**. Servers need no reinstall for it; the world and its pin
stay.

## Editing the world

File manager, `sixm-data/`:

- `server.toml`: every setting has a comment. The panel variables above overwrite their lines at
  every start.
- `gameplay.toml`: resources, grants, commands, UI and vehicles ([reference](configuration.md)).
- `resources/`: add a resource folder, then `resource refresh` and `resource ensure <id>` in the
  console. New grants in `gameplay.toml` need a restart.

Never share `sixm-data/state/tls`: anyone with it can impersonate your server.

## What the egg runs

| Part | Value |
|---|---|
| Runtime image | `ghcr.io/pelican-eggs/yolks:ubuntu` (Ubuntu 24.04 with OpenSSL 3), or the `ghcr.io/parkervcp/yolks:ubuntu` mirror |
| Install image | `ghcr.io/parkervcp/installers:debian` |
| Install | Downloads the Linux artifact and its `.sha256`, checks both and every file, replaces `sixm-server/` only |
| Startup | `./sixm-server/start.sh --data /home/container/sixm-data --address 0.0.0.0 --port {{SERVER_PORT}} --name ... --max-players {{MAX_PLAYERS}}` |
| Ready line | `"event":"listen"` |
| Stop | `^C` (SIGINT): every session is saved |

The egg (PTDL_v2) is tested in Pterodactyl's real install and runtime images as uid 988. A full
panel and Wings install has not been tested yet. Pelican imports PTDL_v2 eggs too, but is not
tested yet.

## Troubleshooting

| What you see | What to do |
|---|---|
| `TCP port ... is already in use` | Another server on the node uses the allocation. Choose another |
| `OpenSSL 3 is missing` or `needs glibc 2.39` | Select the Ubuntu 24.04 image |
| `Auto-update ... failed` | The download was unreachable or damaged: the server started with its current version. It retries at the next start |
| Install fails with `Checksum mismatch` | Retry; if it persists, check `SIXM_VERSION` and `DOWNLOAD_URL` |
| The server stays "starting" | A `resource_failed` line in the console names the resource |
| Players time out | Check the allocation's port and the node's firewall |
| The server is not in the launcher's list | Type `registration` in the console, then see [Registration](registration.md) |

## Stuck?

- [Troubleshooting](troubleshooting.md) covers start failures and players who cannot join.
- Ask on the [SixM Discord](https://discord.gg/playsixm) with the last lines of the **Console** tab.
  Never share `sixm-data/state/tls`.

More: [Linux](linux.md) · [Docker](docker.md) · [Windows](windows.md)
