# Host a SixM server on Linux

New to hosting? [Getting started for server hosts](../getting-started/server-hosts.md) is the short
path, and the website's [host your first server](https://sixm.win/docs/host-your-first-server/)
explains it in plain words.

## What you need

- A Linux machine with x64 Ubuntu 24.04 or newer (or Debian 13) and systemd. A rented VPS is the
  usual choice. ARM is not supported yet.
- A way to type commands on it, usually SSH (on Windows: open PowerShell and type `ssh root@`
  followed by the server's address).
- If your provider has its own firewall in its website: permission to allow TCP 30122 there.

## Set up in five steps

The whole install is this one line:

```sh
curl -fsSL https://downloads.sixm.win/server/install.sh | sudo bash
```

1. **Install.** Paste the line above into your SSH window and press **Enter**. It installs and
   starts the server.
2. **Name it.** `sudo sixm set name "Marina Friends"`. The server restarts with the new name.
3. **Open the port.** The installer opens TCP 30122 in ufw or firewalld. If your provider has a
   firewall of its own (a cloud security group), allow TCP 30122 there too.
4. **Check it.** `sixm status` says whether it is running. `sixm join` prints the address, port and
   TLS key.
5. **Join.** In the launcher, go to **Saved Servers > Direct connect**, enter the address, port and
   TLS key, and select **Save and connect**. Then [become the owner](#become-the-owner).

## One line

That one line is the whole setup. The installer:

- downloads the newest Linux server and checks its SHA-256 and every file in it;
- installs OpenSSL 3 if it is missing;
- creates the `sixm` user, `/srv/sixm/server` (the server, owned by root) and `/srv/sixm/sixm-data`
  (the world, owned by `sixm`);
- creates the TLS identity;
- installs and starts the `sixm` systemd service, which starts at boot;
- opens the port in ufw or firewalld when one of them is active;
- turns on hourly auto-update;
- prints what players enter in the launcher.

## Check it worked

At the end the installer prints:

```
================================================================================
  SixM server 0.2.40 is installed and running.

  Server   My SixM server
  Address  203.0.113.10
  Port     30122
  TLS key  sha256/...

  Players add it in the SixM launcher: Servers > Add server.
  ...
```

## Install options

Settings at install time are optional:

```sh
curl -fsSL https://downloads.sixm.win/server/install.sh | sudo bash -s -- \
    --name "Marina Friends" --max-players 32 --port 30122
```

| Option | Default |
|---|---|
| `--name`, `--description` | My SixM server, the freeroam description |
| `--max-players` | 16 (1 to 64) |
| `--port` | 30122 (TCP) |
| `--address` | 0.0.0.0 (every IPv4 address) |
| `--public-address` | detected from the route table; set it when the machine is behind NAT |
| `--no-firewall` | leave ufw/firewalld alone |
| `--no-auto-update` | no hourly update check |

`SIXM_VERSION=0.2.40` before `bash` installs one exact version. Running the installer again
updates the server and keeps the world.

To be listed in the launcher, create a registration at https://sixm.win/developers and pass it to
the installer, the key through the environment (never on the command line):

```sh
curl -fsSL https://downloads.sixm.win/server/install.sh | sudo SIXM_REGISTRATION_KEY=sm1_... bash -s -- --registration srv_...
```

Or run `sudo sixm register` after the install (it asks for the ID and the key).
[Registration](registration.md) explains the listing.

If your provider has a firewall of its own (a cloud security group), allow TCP 30122 there too.
The installer cannot reach it.

## Manage it: the sixm command

`sixm` asks for sudo itself when a command needs it.

| Command | Does |
|---|---|
| `sixm status` | Running or not, players, version |
| `sixm join` | The address, port and TLS key for players |
| `sixm logs -f` | The server log |
| `sudo sixm cmd <command>` | One console command and its reply: `sudo sixm cmd players` |
| `sudo sixm console` | Interactive console. Ctrl+D leaves; the server keeps running |
| `sudo sixm set name "Marina Friends"` | Changes `name`, `description`, `max-players`, `port` or `address`, then restarts. A new port is opened in the firewall and the old one closed |
| `sudo sixm restart`, `stop`, `start` | The service |
| `sudo sixm update` | Installs the newest server now. Players are disconnected |
| `sudo sixm register` | Saves the sixm.win registration ID and key, so the launcher lists the server ([Registration](registration.md)). `sudo sixm unregister` removes them |
| `sudo sixm doctor` | Checks the version, settings, TLS key, firewall, HTTPS and clock, the registration and whether the launcher lists the server, then prints numbered next steps |
| `sudo sixm auto-update on\|off` | The hourly update check |
| `sudo sixm uninstall [--purge]` | Removes the service and the server. The world stays unless `--purge` |

## Become the owner

Join your server, then:

```sh
sudo sixm cmd operator set YourName owner
```

From then on you have the [in-game commands](ingame-commands.md) (`/help` in the chat). Add
helpers with `sudo sixm cmd operator set <name or sxm_id> moderator`, or on the website.
[Operators](operators.md) explains the roles.

## Updates

The `sixm-update.timer` checks every hour. When a newer server is published and nobody is
playing, it stops the server, backs up `state/` to `sixm-data/backups/` (the newest three are
kept), installs the new server, keeps the previous one in `/srv/sixm/server.previous`, and starts
it again. While players are online it waits. `sudo sixm update` does the same at once.

A 0.2.48 server updates to 0.2.49 in the same way; there is nothing to add ([Upgrading to 0.2.49](../developers/upgrading.md#from-0248-to-0249)).

A 0.2.47 server updates to 0.2.48 by itself. After that [**players lose the mod menu**](../developers/upgrading.md#players-lose-the-mod-menu) unless your `gameplay.toml` gives it to them.
A 0.2.46 server does the same; it also needs [four lines](../developers/upgrading.md#four-lines-under-grants) under `[grants]`.
It also updates SixM's own resources in
`sixm-data` that you never edited ([Upgrading to 0.2.48](../developers/upgrading.md#from-0247-to-0248)).

A 0.2.42 server updates to 0.2.43 by itself; copy the new SixM Online resources into `sixm-data`
afterwards ([Upgrading to 0.2.43](../developers/upgrading.md#from-0242-to-0243)). A 0.2.41 server updates to 0.2.42 by itself. Hotfix versions after it may carry a fourth number
(`0.2.42.1`): 0.2.42 reads them, 0.2.41 does not. A server that stays on 0.2.41 (auto-update off, or
pinned with `SIXM_VERSION`) gets such a hotfix by running the one-line installer again, which keeps
the world, the settings and the TLS key.

`/etc/sixm/sixm.env` holds the service settings:

| Setting | Meaning |
|---|---|
| `SIXM_AUTO_UPDATE=0` | No automatic updates (`sudo sixm auto-update off` writes it) |
| `SIXM_VERSION=0.2.40` | Stay on one version (`latest` or empty: the newest) |
| `SIXM_PUBLIC_ADDRESS=203.0.113.10` | The address shown to players |

To roll back: `sudo sixm stop`, move `/srv/sixm/server.previous` back to `/srv/sixm/server`, set
`SIXM_VERSION` to the old version, extract the matching backup over `sixm-data/state` if the new
version changed the database, and `sudo sixm start`.

## Configuration

`/srv/sixm/sixm-data/server.toml` (each setting has a comment) and `gameplay.toml`, then
`sudo sixm restart`. The [configuration reference](configuration.md) explains every
setting. Resources are in `sixm-data/resources/`.

## Back up

`sudo sixm stop`, archive `/srv/sixm/sixm-data`, `sudo sixm start`. `state/gameplay.db` is the
world and `state/tls` is the identity: keep backups private.

## Without the installer

The server artifact runs on its own, for example in `tmux`, without systemd or root:

```sh
curl -fLO https://downloads.sixm.win/server/<version>/sixm-server-<version>-linux-x64.tar.gz
tar -xzf sixm-server-<version>-linux-x64.tar.gz
./sixm-server-<version>-linux-x64/start.sh --name "Marina Friends"
```

The first start writes `sixm-data/` next to the server folder, creates the TLS identity and
prints the join block. Every start checks for a newer server first and replaces the folder's
contents with it (the folder keeps its name; `VERSION` says what it holds). `--no-update` or
`SIXM_AUTO_UPDATE=0` turns that off. Type console commands into the window; Ctrl+C stops the
server. `./status.sh` reports whether it answers. `./start.sh --register --configure` saves a
sixm.win registration and `./doctor.sh` checks it ([Registration](registration.md)). `start.sh --help` lists every option.

## Troubleshooting

The server explains the common mistakes itself:

| Message | What to do |
|---|---|
| `TCP port 30122 is already in use on this machine by <program>` | Stop that program, or use another port (`sudo sixm set port 30123`) |
| `built for x64 (x86_64) Linux and this machine is aarch64` | Use an x64 machine. ARM is not supported yet |
| `needs glibc 2.39 or newer` | Use Ubuntu 24.04+ or Debian 13 |
| `OpenSSL 3 is missing` | Install the package it names |
| `the server did not start` with a `resource_failed` line | Undo the last edit to `gameplay.toml` or a resource |
| Players time out | Check the provider's firewall for TCP 30122. `sixm status` shows whether the server answers locally |
| Players see a pin mismatch | Send them the key from `sixm join` |
| The server is not in the launcher's list, or sixm.win says "unverified" | `sudo sixm doctor`, then [Registration](registration.md) |

## Stuck?

- [Troubleshooting](troubleshooting.md) covers start failures and players who cannot join.
  `sudo sixm doctor` checks the setup and prints the next steps.
- Ask on the [SixM Discord](https://discord.gg/playsixm) with the output of `sixm status` and the
  last lines of `sixm logs`. Never share `/srv/sixm/sixm-data/state/tls`.

More: [Windows](windows.md) · [Pterodactyl](pterodactyl.md) · [configuration reference](configuration.md)
