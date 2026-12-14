# Community server hosting

SixM community servers run the same freeroam world as the official SixM Online server: the same resources, grants, vehicles, world and interface. They run as `realm = "community"` with their own database.

> **Status.** The `sixm-server-<version>` server artifacts are not on downloads.sixm.win yet. Until they are, use **Host a Server** in the launcher, or the packages on the [downloads page](https://sixm.win/developers/downloads/).

| Guide | For |
|---|---|
| [Windows](windows.md) | A Windows PC or server |
| [Linux](linux.md) | A VPS or home server, with systemd |
| [Pterodactyl](pterodactyl.md) | A game panel, with the SixM egg |
| [Configuration reference](configuration.md) | Every setting and console command |
| [Operators](operators.md) | Make yourself the owner and add your team (console or website) |
| [In-game commands](ingame-commands.md) | `/kick`, `/ban`, `/time` and the other commands operators type in the chat |
| Launcher: **Host a Server**, template "SixM Online freeroam" | Hosting from the PC you play on |

## Server artifacts

Each release has one archive per platform:

| File | Contents |
|---|---|
| `sixm-server-<version>-windows-x64.zip` | `bin/` (server, MSix libraries, status client), `presets/freeroam/`, `setup.ps1`/`.cmd`, `start.ps1`/`.cmd`, `lib/`, `notices/`, `README.md`, `BUILDINFO`, `SHA256SUMS` |
| `sixm-server-<version>-linux-x64.tar.gz` | The same, with `setup.sh` and `start.sh` |
| `SHA256SUMS`, `artifacts.json`, `*.sha256` | Checksums and a machine-readable index |

The **freeroam preset** is the official server's configuration with four changes: the community realm, a new server id, its own database, and the listing mode and tags. Its resources are the character resource, the `online.*` resources and `vehicles.freeroam`. The launch flags in `presets/freeroam/launch.args` are the official server's, including proximity voice (`--voice 1`).

No artifact carries a private key or server state. Setup creates each server's TLS identity on the operator's machine. Keep `sixm-data/state/tls` private: anyone with it can impersonate your server.

The example resources are in the [SixM resources](https://github.com/PlaySixM/resources) repository.
