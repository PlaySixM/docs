# Host a SixM server on Windows

This guide is for a Windows PC or server, including the PC you play on. New to hosting?
[Getting started for server hosts](../getting-started/server-hosts.md) is the short path, and the
website's [host your first server](https://sixm.win/docs/host-your-first-server/) explains it in
plain words.

## What you need

- A Windows x64 PC or server. It needs no game, graphics card or launcher.
- Permission to answer two administrator prompts on the first start (the runtime and the firewall
  rule).
- For players outside your home: access to your router's settings, to forward TCP port 30122.

## Set up in five steps

1. **Download** `sixm-server-<version>-windows-x64.zip` from https://downloads.sixm.win/server/
   (`latest.txt` names the newest version).
2. **Extract.** Right-click the zip, choose **Extract All** and extract it, for example to
   `C:\SixM\`.
3. **Start.** Open the extracted folder and double-click `start.cmd`. Answer `Y` when it offers the
   Microsoft Visual C++ runtime and the Windows Firewall rule.
4. **Name it.** Press **Ctrl+C** in the server window to stop it, open
   `C:\SixM\sixm-data\server.toml` in Notepad, change `name = "My SixM server"`, save, and
   double-click `start.cmd` again.
5. **Join.** In the launcher, go to **Saved Servers > Direct connect**, enter the address, port and
   TLS key the server window shows, and select **Save and connect**.

The first start:

- offers to install the Microsoft Visual C++ runtime when it is missing (downloaded from
  Microsoft, signature checked, one administrator prompt);
- writes the world to `C:\SixM\sixm-data`;
- creates the TLS identity;
- offers once to open the port in Windows Firewall (one administrator prompt).

## Check it worked

When the server is up it prints what players enter in the launcher:

```
================================================================================
  SixM server "My SixM server" is up (version 0.2.40, up to 16 players)

  Players join in the SixM launcher: Servers > Add server
    Address   192.168.1.20
    Port      30122
    TLS key   sha256/...

  192.168.1.20 is a local network address. Players outside your network need your public IP
  address, with TCP port 30122 forwarded to this computer.
  ...
```

It is also saved in `sixm-data\JOIN.txt`. Type console commands into the window (`help`,
`players`, `announce <text>`); **Ctrl+C** stops the server after saving every session.

## Options

Settings for the start, all optional, in PowerShell:

```powershell
.\start.ps1 -Name "Marina Friends" -MaxPlayers 32 -Port 30122
```

They are saved to `sixm-data\server.toml`, where every setting has a comment.
`Get-Help .\start.ps1` lists every option.

## At home: the router

Players on your home network can join right away. For everyone else, forward TCP 30122 on your
router to the address the join block shows, and give players your public address. If your provider uses CGNAT (the router's WAN address is not your public
address), forwarding cannot work: ask for a public IPv4 address or use a VPS.

From 0.2.49 the server can [ask the router itself](upnp.md): `upnp = true` under `[network]` in `gameplay.toml`.

## Keep a full log

`sixm-data\logs\server.log` holds only the start; everything after it goes to the server's window. To keep it in a file, start
the server from PowerShell with `.\start.ps1 >> server-full.log`. The file grows until you delete it.

## Become the owner

Join your server, then type `operator set YourName owner` in the server window. From then on you
have the [in-game commands](ingame-commands.md). [Operators](operators.md) explains the roles.

## Updates

Every start checks for a newer server. When there is one it downloads it, checks its SHA-256 and
every file, backs up `sixm-data\state` to `sixm-data\backups` (the newest three are kept), swaps
it into the same folder (the previous version goes to `<folder>.previous`) and starts it. A
restart is an update. The folder keeps its name; `VERSION` says what it holds.

- `-NoUpdate`, or the environment variable `SIXM_AUTO_UPDATE=0`: no update.
- `SIXM_VERSION=0.2.40`: stay on one version.

A 0.2.48 server updates to 0.2.49 at its next start; there is nothing to add ([Upgrading to 0.2.49](../developers/upgrading.md#from-0248-to-0249)).

A 0.2.47 server updates to 0.2.48 at its next start. After that [**players lose the mod menu**](../developers/upgrading.md#players-lose-the-mod-menu) unless your `gameplay.toml` gives it to them.
A 0.2.46 server does the same; it also needs [four lines](../developers/upgrading.md#four-lines-under-grants) under `[grants]`.
It also updates SixM's own resources in
`sixm-data` that you never edited ([Upgrading to 0.2.48](../developers/upgrading.md#from-0247-to-0248)).

A 0.2.42 server updates to 0.2.43 at its next start; copy the new SixM Online resources into
`sixm-data` afterwards ([Upgrading to 0.2.43](../developers/upgrading.md#from-0242-to-0243)). A 0.2.41 server updates to 0.2.42 at its next start. Hotfix versions after it may carry a fourth
number (`0.2.42.1`), which 0.2.42 reads and 0.2.41 does not: a server held on 0.2.41 gets one by
extracting the new zip next to the old server folder (the same parent folder, so it finds the same
`sixm-data`) and starting the new folder's `start.cmd`.

## Is it up?

```powershell
.\status.ps1
```

prints `up: My SixM server, 3/16 players, version 0.2.40, TCP port 30122` (a pinned status query)
or `down: ...`, with exit code 0 or 1.

## Listed in the launcher

Create a registration at https://sixm.win/developers, then double-click `register.cmd` and enter
its ID and key. `doctor.cmd` checks the settings, firewall, registration and listing and prints
the next steps. [Registration](registration.md) explains the listing.

## Run at startup

A scheduled task under a local account that is not an administrator:

```powershell
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\SixM\sixm-server-<version>-windows-x64\start.ps1" -NoConsole' -WorkingDirectory 'C:\SixM'
$trigger = New-ScheduledTaskTrigger -AtStartup
Register-ScheduledTask -TaskName 'SixM server' -Action $action -Trigger $trigger -User 'sixm-host' -Password (Read-Host 'Password for sixm-host')
```

Open the firewall port once yourself for it (as administrator):
`New-NetFirewallRule -DisplayName "SixM server (TCP 30122)" -Direction Inbound -Protocol TCP -LocalPort 30122 -Action Allow`.
A supervisor stops the server gracefully with `-StopFile .sixm-stop-<32 lower-case hex>` and an
empty file of that name in the data directory.

## Back up and restore

Stop the server and copy `sixm-data`. `state\gameplay.db` is the world and `state\tls` the
identity: keep backups private.

## Troubleshooting

The scripts explain the common mistakes:

| Message | What to do |
|---|---|
| `TCP port 30122 is already in use on this computer by <program>` | Stop that program, or start with `-Port 30123` |
| `Install the Microsoft Visual C++ x64 Redistributable first` | Answer Y to the offer, or install it from https://aka.ms/vs/17/release/vc_redist.x64.exe |
| `The server did not start` with a `resource_failed` line | Undo the last edit to `gameplay.toml` or a resource |
| Players time out | Check the router forward and CGNAT. `.\status.ps1` shows whether the server answers locally |
| Players see a pin mismatch | Send them the key from `sixm-data\JOIN.txt` |

## Stuck?

- [Troubleshooting](troubleshooting.md) covers start failures and players who cannot join.
- Ask on the [SixM Discord](https://discord.gg/playsixm) with the last lines of the server window.
  Never share `sixm-data\state\tls`.

More: [Linux](linux.md) · [Docker](docker.md) · [Pterodactyl](pterodactyl.md) ·
[configuration reference](configuration.md)
