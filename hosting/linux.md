# Host a SixM server on Linux

This guide runs a community freeroam server from the Linux server artifact
(`sixm-server-<version>-linux-x64.tar.gz`) on a VPS or a home server. For a panel, see
[Pterodactyl](pterodactyl.md).

> **Status.** The `sixm-server-<version>` server artifacts are not on downloads.sixm.win yet. Until they are, use **Host a Server** in the launcher, or the packages on the [downloads page](https://sixm.win/developers/downloads/).

## Requirements

- x64 Linux with glibc 2.39 or later and OpenSSL 3 (`libssl.so.3`). Tested on Ubuntu 24.04.
  Debian 13 has both but is not tested yet.
- `bash`, `awk`, coreutils. No Python is needed.
- One TCP port players can reach. The default is 30122.
- About 20 MB of disk for the server, plus the world database.

```sh
sudo apt install libssl3t64 ca-certificates   # usually already installed on Ubuntu 24.04
```

## Install

Run the server as its own unprivileged user, never as root:

```sh
sudo useradd --system --create-home --home-dir /srv/sixm --shell /usr/sbin/nologin sixm
sudo -u sixm -s /bin/bash
cd /srv/sixm
curl -fLO https://downloads.sixm.win/server/<version>/sixm-server-<version>-linux-x64.tar.gz
curl -fLO https://downloads.sixm.win/server/<version>/sixm-server-<version>-linux-x64.tar.gz.sha256
sha256sum -c sixm-server-<version>-linux-x64.tar.gz.sha256
tar -xzf sixm-server-<version>-linux-x64.tar.gz
ln -sfn sixm-server-<version>-linux-x64 current
current/setup.sh --data /srv/sixm/sixm-data --name "Marina Friends" --max-players 16 --port 30122
```

Setup does three things:

- writes the data directory;
- creates the TLS identity in `sixm-data/state/tls`;
- prints the **TLS pin**.

It never overwrites an existing data directory. Run it again to see the pin.

## Start and stop

```sh
current/start.sh --data /srv/sixm/sixm-data
```

The server runs in the foreground and prints one JSON line per event. It is ready at the
`{"event":"listen",...}` line. Type console commands on standard input: `help`, `status`,
`players`, `resource list`, `announce <text>`. Ctrl+C (SIGINT) or SIGTERM stops it after
saving every session.

`start.sh` also accepts `--name`, `--description`, `--max-players`, `--port` and `--address`.
They are saved to `server.toml` before the start. Arguments after `--` go to `sixm-server`.

## Become the owner and add your team

Join your server, then type `operator set YourName owner` in the server console. From then
on you have the [in-game commands](ingame-commands.md) (`/help` in the chat). Add helpers with
`operator set <name or sxm_id> moderator`, or add them to your server's team on the website.
[Operators](operators.md) explains the roles and the other ways to set an owner.

## Run at boot with systemd

`/etc/systemd/system/sixm.service`:

```ini
[Unit]
Description=SixM community server
After=network-online.target
Wants=network-online.target

[Service]
User=sixm
Group=sixm
WorkingDirectory=/srv/sixm
ExecStart=/srv/sixm/current/start.sh --data /srv/sixm/sixm-data --no-console
KillSignal=SIGINT
TimeoutStopSec=30
Restart=on-failure
RestartSec=5
UMask=0077
NoNewPrivileges=yes
ProtectSystem=strict
ReadWritePaths=/srv/sixm/sixm-data
PrivateTmp=yes
PrivateDevices=yes
ProtectKernelTunables=yes
ProtectKernelModules=yes
ProtectControlGroups=yes
RestrictAddressFamilies=AF_INET AF_INET6 AF_UNIX
LimitNOFILE=4096

[Install]
WantedBy=multi-user.target
```

```sh
sudo systemctl daemon-reload
sudo systemctl enable --now sixm
journalctl -u sixm -f
```

Under systemd the console is off (`--no-console`). For console commands, use the management
API ([configuration reference](configuration.md#management_api)) or run `start.sh`
in `tmux`/`screen` instead.

## Firewall

```sh
sudo ufw allow 30122/tcp
```

Open only the game port. Players are protected by SixM account sign-in and the TLS pin, not by
address lists, so the port stays open to everyone.

## Let players in

Give players your server's public address (or a DNS name), the port and the TLS pin from
`sixm-data/tls-pin.txt`. They add the server in the launcher. To check from another machine
that has the artifact:

```sh
./bin/sixm-client --host <address> --port 30122 --query 1 --tls-pin <pin>
```

## Update

```sh
cd /srv/sixm
curl -fLO .../sixm-server-<new>-linux-x64.tar.gz && curl -fLO .../sixm-server-<new>-linux-x64.tar.gz.sha256
sha256sum -c sixm-server-<new>-linux-x64.tar.gz.sha256 && tar -xzf sixm-server-<new>-linux-x64.tar.gz
sudo systemctl stop sixm
tar -czf sixm-data-backup-$(date +%F).tar.gz sixm-data     # keep it private: it holds the TLS key
ln -sfn sixm-server-<new>-linux-x64 current
sudo systemctl start sixm
```

To roll back, point `current` at the previous version and restore the backup if the new
version changed the data.

## Back up

Stop the server and archive the whole `sixm-data` directory. `state/gameplay.db` is the world
and `state/tls` is the identity. Restore by stopping the server and extracting the archive in
place. Keep backups private.

## Troubleshooting

| What you see | What to do |
|---|---|
| `error while loading shared libraries: libssl.so.3` | Install OpenSSL 3 (`libssl3t64`) |
| `GLIBC_2.39 not found` | The distribution is too old. Use Ubuntu 24.04 or newer |
| `the server did not start` from setup | Read the `resource_failed` line. Undo any edit to `gameplay.toml` or a resource |
| Players time out | Check the firewall and your provider's firewall. Test with `sixm-client --query 1` from outside |
| Players see a pin mismatch | Send them the pin from `sixm-data/tls-pin.txt` |

More: [server configuration reference](configuration.md) ·
[Windows](windows.md) · [Pterodactyl](pterodactyl.md)
