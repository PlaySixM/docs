# Host a SixM server on Windows

This guide runs a community freeroam server from the Windows server artifact
(`sixm-server-<version>-windows-x64.zip`). The server needs no game, GPU or SixM launcher. To
run a world from the launcher on the computer you play on, use **Host a Server** in the
launcher instead. It runs the same preset.

> **Status.** The `sixm-server-<version>` server artifacts are not on downloads.sixm.win yet. Until they are, use **Host a Server** in the launcher, or the packages on the [downloads page](https://sixm.win/developers/downloads/).

## Requirements

- Windows 10 or 11, or Windows Server 2019 or later, x64.
- The [Microsoft Visual C++ x64 Redistributable](https://aka.ms/vs/17/release/vc_redist.x64.exe).
- One TCP port players can reach. The default is 30122.
- About 20 MB of disk for the server, plus the world database.

## Install

1. Download the zip and its `.sha256` file, and check the hash in PowerShell:
   ```powershell
   (Get-FileHash .\sixm-server-<version>-windows-x64.zip -Algorithm SHA256).Hash
   Get-Content .\sixm-server-<version>-windows-x64.zip.sha256
   ```
   The two hashes must match.
2. Extract the zip, for example to `C:\SixM\`. You get `C:\SixM\sixm-server-<version>-windows-x64\`.
3. Run setup from that folder:
   ```powershell
   cd C:\SixM\sixm-server-<version>-windows-x64
   .\setup.ps1 -Name "Marina Friends" -MaxPlayers 16 -Port 30122
   ```
   Or double-click `setup.cmd` for the defaults. Setup does three things:
   - writes the data directory `C:\SixM\sixm-data` (`-Data` chooses another one);
   - creates the server's TLS identity in `sixm-data\state\tls`;
   - prints the **TLS pin**.

   Setup never overwrites an existing data directory. Run it again at any time to see the pin.

## Start and stop

```powershell
.\start.ps1          # or double-click start.cmd
```

The server runs in that window and prints one JSON line per event. It is ready at the
`{"event":"listen",...}` line, which repeats the pin and the port. Type console commands into
the window: `help`, `status`, `players`, `resource list`, `announce <text>`. Press **Ctrl+C**
to stop. Every session is saved first.

`start.ps1` also accepts `-Name`, `-Description`, `-MaxPlayers`, `-Port` and `-Address`. They
are saved to `server.toml` before the start.

## Let players in

1. Allow the port in Windows Firewall (as administrator):
   ```powershell
   New-NetFirewallRule -DisplayName "SixM server" -Direction Inbound -Protocol TCP -LocalPort 30122 -Action Allow
   ```
2. At home, forward TCP 30122 on your router to this computer's LAN address. If your provider
   uses CGNAT (your router's WAN address is not your public address), port forwarding cannot
   work. Ask for a public IPv4 address or use a VPS.
3. Give players your public address (or a DNS name), the port and the TLS pin. They add the
   server in the launcher under **Servers > Add server**.

Check from another computer that has the server artifact:

```powershell
.\bin\sixm-client.exe --host <your address> --port 30122 --query 1 --tls-pin <pin>
```

A `{"event":"status",...,"secure":true,...}` line confirms the server is reachable and the pin
matches.

## Become the owner and add your team

Join your server, then type `operator set YourName owner` in the server console window. From then
on you have the [in-game commands](ingame-commands.md) (`/help` in the chat). Add helpers with
`operator set <name or sxm_id> moderator`, or add them to your server's team on the website.
[Operators](operators.md) explains the roles and the other ways to set an owner.

## Run as a service

To start the server with Windows, create a scheduled task that runs at startup under a
dedicated local account (not an administrator):

```powershell
$action = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\SixM\sixm-server-<version>-windows-x64\start.ps1" -NoConsole' -WorkingDirectory 'C:\SixM'
$trigger = New-ScheduledTaskTrigger -AtStartup
Register-ScheduledTask -TaskName 'SixM server' -Action $action -Trigger $trigger -User 'sixm-host' -Password (Read-Host 'Password for sixm-host')
```

A supervisor stops the server gracefully by creating a stop marker. Start it with
`-StopFile .sixm-stop-<32 lower-case hex>`, then create an empty file with that name in the
data directory.

## Update

1. Download and verify the new version, and extract it next to the old one.
2. Stop the server, and back up `C:\SixM\sixm-data` (see below).
3. Start the new version's `start.ps1`. It uses the same `..\sixm-data`.
4. Keep the previous version until the new one has run.

## Back up and restore

Stop the server, then copy the whole data directory. `state\gameplay.db` holds the world, and
`state\tls` holds the identity. To restore, stop the server and put the copy back in place.
Treat backups as secrets: they contain the TLS key.

## Troubleshooting

| What you see | What to do |
|---|---|
| `Install the Microsoft Visual C++ x64 Redistributable first` | Install it from the link above |
| Setup prints `The server did not start` with a `resource_failed` line | A resource could not start. Read the error. If you edited `gameplay.toml` or a resource, undo the change |
| `listen` never appears, or `bind` fails | Another program uses the port. Choose another with `-Port` |
| Players time out | Check the firewall rule, the router forward and CGNAT. Test with `sixm-client --query 1` from outside |
| Players see a pin mismatch | They saved an old pin, or the identity changed. Send them the pin from `sixm-data\tls-pin.txt` |

More: [server configuration reference](configuration.md) ·
[Linux](linux.md) · [Pterodactyl](pterodactyl.md)
