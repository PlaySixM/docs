# Host a SixM server on Pterodactyl

The SixM egg ([egg-sixm-freeroam.json](egg-sixm-freeroam.json)) installs the Linux server artifact
on a Pterodactyl panel (1.x, PTDL_v2 eggs). Pelican panels can import PTDL_v2 eggs too, but
this egg is not tested there yet.
It runs the freeroam preset as a community realm. The data directory, and with
it the world and its TLS identity, lives in the server volume.

> **Status.** The `sixm-server-<version>` server artifacts are not on downloads.sixm.win yet. Until they are, the egg's install step cannot download a server. See the [downloads page](https://sixm.win/developers/downloads/).

## What the egg does

| Part | Value |
|---|---|
| Runtime image | `ghcr.io/pelican-eggs/yolks:ubuntu` (Ubuntu 24.04 with OpenSSL 3), or the `ghcr.io/parkervcp/yolks:ubuntu` mirror |
| Install image | `ghcr.io/parkervcp/installers:debian` |
| Install | Downloads `sixm-server-<version>-linux-x64.tar.gz` and its `.sha256`, checks both and every file in the archive, then replaces `sixm-server/` only. `sixm-data/` is never touched |
| Startup | `./sixm-server/start.sh --data /home/container/sixm-data --address 0.0.0.0 --port {{SERVER_PORT}} --name "{{SERVER_NAME}}" --description "{{SERVER_DESCRIPTION}}" --max-players {{MAX_PLAYERS}}` |
| First start | `start.sh` runs setup: it writes `sixm-data/`, creates the TLS identity in `sixm-data/state/tls` and prints the pin |
| Ready line | `"event":"listen"` |
| Stop | `^C` (SIGINT). The server saves every session and exits |
| Console | Panel console input goes to the server console (`help`, `players`, `resource list`, ...) |

Variables:

| Variable | Default | Notes |
|---|---|---|
| `SERVER_NAME` | My SixM server | 1 to 64 characters; no `"`, `\`, `$` or backtick |
| `SERVER_DESCRIPTION` | SixM community freeroam... | Up to 240 characters, same characters refused |
| `MAX_PLAYERS` | 16 | 1 to 64 |
| `SIXM_VERSION` | the egg's tested version (`0.2.31-hosting.1`) | Admin only. Change it, then reinstall, to update |
| `DOWNLOAD_URL` | empty | Admin only. An `https://` address of a Linux artifact to install instead. Its `.sha256` must be next to it |

The port is the server's primary allocation (`SERVER_PORT`). SixM uses TCP only.

## Import the egg

1. In the admin area, open **Nests**, create a nest (for example "SixM"), and choose **Import Egg**.
2. Select `egg-sixm-freeroam.json` and the nest, then **Import**.
3. Create a server with the "SixM Freeroam" egg:
   - **Allocation**: one port, for example 30122;
   - **Memory**: 1024 MB;
   - **Disk**: 1024 MB;
   - **Docker image**: Ubuntu 24.04.
4. Wait for the install to finish, then start the server. The first start prints:
   ```
   TLS pin   sha256/...
   Port      30122 (TCP)
   ```
   and then the `{"event":"listen",...}` line. The pin is also in `sixm-data/tls-pin.txt` in the
   file manager.

Players add the server in the launcher with the node's public address, the allocation port and
the TLS pin.

## Updates and reinstalls

Set `SIXM_VERSION` to the new version and choose **Reinstall** in the server settings. The
install replaces `sixm-server/` only. The world, resources, configuration and TLS identity in
`sixm-data/` stay, and so does the pin. Back up `sixm-data/` first: panel backups include it.

## Editing the world

Use the file manager on `sixm-data/`:

- `server.toml`: the name, description, player limit and port come from the panel variables
  and are rewritten at every start. Everything else in it is yours.
- `gameplay.toml`: resources, grants, commands, UI and vehicles
  ([reference](configuration.md)).
- `resources/`: add a resource folder, then run `resource refresh` and
  `resource ensure <id>` in the console. You don't need a restart, unless the resource needs
  new grants in `gameplay.toml`, which are read at start.

Never share `sixm-data/state/tls`. Anyone with it can impersonate your server.

## Become the owner and add your team

Join your server, then type `operator set YourName owner` in the server console (the panel's **Console** tab). From then
on you have the [in-game commands](ingame-commands.md) (`/help` in the chat). Add helpers with
`operator set <name or sxm_id> moderator`, or add them to your server's team on the website.
[Operators](operators.md) explains the roles and the other ways to set an owner.

## Troubleshooting

| What you see | What to do |
|---|---|
| Install fails with `Checksum mismatch` | The download was damaged or replaced. Retry; if it persists, check `SIXM_VERSION` and `DOWNLOAD_URL` |
| `libssl.so.3: cannot open shared object file` | The server uses another image. Select the Ubuntu 24.04 image |
| The server stays "starting" | Open the console. A `resource_failed` line names the resource and the error |
| Players time out | Check the allocation's port and the node's firewall |

More: [Linux](linux.md) · [Windows](windows.md)
