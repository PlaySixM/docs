# Getting started for server hosts

A SixM server runs on Windows, Linux or a Pterodactyl panel. It needs no game, graphics card or
launcher. The same program serves freeroam, SixM Online and roleplay servers. This page takes you
from nothing to a running server with you as its owner. The simplest paths come first; the
advanced parts are at the end. The website's
[host your first server](https://sixm.win/docs/host-your-first-server/) explains the same in even
plainer words, with port forwarding at home.

## What you need

- A computer to run the server on: the Windows PC you play on, a spare Windows PC, or a rented
  Linux server (a VPS) with x64 Ubuntu 24.04 or newer.
- An internet connection. Upload speed matters most once players join.
- At home: access to your router's settings, so players outside your home can reach the server.

## Words used here

| Word | What it means |
|---|---|
| **Host** | To run a server for others. (In the launcher's **Installations** page, "host" means something else: the game port, such as LarpCity or VODKA) |
| **Port** | Here: a number that tells the internet which program on a computer a connection is for. SixM servers use TCP port `30122` |
| **Address** | Where your server can be found, such as `192.168.1.20` or `203.0.113.10` |
| **TLS key** | Your server's fingerprint, starting with `sha256/`. The launcher uses it to check that players reach your real server. It is fine to share |
| **Console** | Where you type commands to your server: the server window on Windows, `sudo sixm cmd ...` on Linux, the **Console** tab in Pterodactyl |

## 1. Install and start

### On Windows

1. Download `sixm-server-<version>-windows-x64.zip` from https://downloads.sixm.win/server/
   (`latest.txt` names the newest version).
2. Right-click the zip, choose **Extract All** and extract it, for example to `C:\SixM`.
3. Open the extracted folder and double-click `start.cmd`. A window opens: this is your server.
4. Answer `Y` when it offers the Microsoft Visual C++ runtime and the Windows Firewall rule, and
   select **Yes** when Windows asks. The firewall rule opens the port on this PC.
5. To name it: press **Ctrl+C** in the window to stop the server, open
   `C:\SixM\sixm-data\server.toml` in Notepad, change `name = "My SixM server"`, save, and
   double-click `start.cmd` again.

More: [Windows](../hosting/windows.md).

### On a Linux server

1. Connect with SSH (on Windows: open PowerShell and type `ssh root@` followed by the address).
2. Paste this line and press **Enter**. It installs, opens the port in ufw or firewalld and starts
   the server:

   ```sh
   curl -fsSL https://downloads.sixm.win/server/install.sh | sudo bash
   ```

3. To name it: `sudo sixm set name "Friday Night Crew"`.
4. If your provider has a firewall of its own in its website, allow TCP 30122 there too.

More: [Linux](../hosting/linux.md).

### On Pterodactyl

Import the egg from https://downloads.sixm.win/server/egg-sixm.json, create a server with one port
allocation, and start it. More: [Pterodactyl](../hosting/pterodactyl.md).

## 2. Check it worked and join

Every path ends with a **join block**: the address, port and TLS key players enter in the launcher.
It is also saved in `sixm-data/JOIN.txt` (`sixm join` on Linux prints it again).

To join, open the launcher, go to **Saved Servers > Direct connect**, enter the address, port and
TLS key, and select **Save and connect**. **Servers > Add server** does the same without joining
right away.

At home, players on your own network can join with the address in the block. Everyone else needs
your public IP address and TCP port 30122 forwarded on your router to the server PC. Only the host
forwards a port; players who join need no router changes.

To appear in the launcher's server list as well, register the server on sixm.win and save the ID
and key on the host (`sudo sixm register`, `register.cmd` or the egg's Registration variables):
see [Registration](../hosting/registration.md). Without it, players add the server by address,
port and TLS key.

An idle server process used about 15-20 MB of RAM and a few percent of one CPU core in our
measurements. Use grows with players and the Lua resources you add; once players join, upload
bandwidth matters most, because every player receives the others' movement from the server.

## 3. Make yourself the owner

Join your own server from the launcher. Then type this in the server console (the server window on
Windows, `sudo sixm cmd ...` on Linux, the **Console** tab in Pterodactyl):

```text
operator set YourName owner
```

You now have the [in-game commands](../hosting/ingame-commands.md): press **Y** in the game and
type `/help`. Add your team with `operator set <name> moderator` (or `admin`, `developer`,
`viewer`). [Operators](../hosting/operators.md) explains the roles.

## 4. Choose the kind of server (advanced)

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

## 5. Add resources (advanced)

A resource is a folder in `sixm-data/resources/`. To add one:

1. Copy its folder into `resources/`.
2. Read the permissions its `resource.toml` asks for, and grant the ones you agree with in
   `gameplay.toml` under `[grants]`. Grant money permissions (`economy.admin`) only to resources
   you trust.
3. If it has player commands, add them to `[player_commands] allowed`.
4. Restart the server (grants are read at start), or, for a resource that needs no new grants,
   type `resource refresh` and `resource ensure <id>` in the console.

## 6. Keep it running

- **Updates** are automatic: see [Updating and backups](../hosting/updating.md).
- **Backups:** stop the server and copy `sixm-data`. `state/` holds the world database and the
  server's TLS identity: keep backups private.
- **Problems:** [Troubleshooting](../hosting/troubleshooting.md).

## Stuck?

- [Troubleshooting](../hosting/troubleshooting.md) for start failures and players who cannot join.
- Ask on the [SixM Discord](https://discord.gg/playsixm) with the last lines of the server window or
  `sixm logs`. Never share `sixm-data/state/tls`.

## Next

- [The server manual](../hosting/README.md): every platform, setting and command.
- [Configuration reference](../hosting/configuration.md): `server.toml` and `gameplay.toml`.
- Write your own resources: [Getting started for script developers](script-developers.md).
