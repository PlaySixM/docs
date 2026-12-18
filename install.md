# Install and join

New to SixM? [Getting started for players](getting-started/players.md) walks through every step
below, with what to click and what you should see.

## Install the launcher

Download **SixM Setup.exe** from the official [SixM download page](https://sixm.win/download/) or
from the [launcher releases](https://github.com/PlaySixM/launcher/releases). Setup targets x64
Windows 10 and 11 and installs into a per-user folder by default. Use a separate folder when moving
from a portable installation.

To check the download is the real one, open PowerShell in the folder where you saved it and type:

```powershell
Get-FileHash -Algorithm SHA256 -LiteralPath '.\SixM Setup.exe'
```

Compare the result with the published `.sha256` file. If they differ, delete the file and download
it again. From v0.2.37 the launcher updates itself from downloads.sixm.win and accepts only updates
signed with SixM's release key.

## Sign in

Open SixM and select **Sign in with your browser**. Sign in on the SixM website (register and verify
your email first if you have no account) and choose **Sign in to the launcher**. The browser returns
to the launcher. Enter your password only on the official sign-in site.

## Set up the game

1. Load free roam once in LarpCity or VODKA on its own, save, and close it.
2. On **Installations**, select **Add installation** and choose your port in the
   **Compatibility host** list.
3. **Host folder:** the folder of your port, the one with `bin\larp.exe` inside (LarpCity) or with
   `vodka.exe` (VODKA). **Detect** searches the usual places.
4. **Game folder:** the folder with `game_scarlett_master.exe`.
5. Select **Prepare**. The launcher finds your newest save and copies it into a separate Online
   profile; your own saves stay untouched. The first Prepare can take a few minutes. The launcher
   asks for the port's release ZIP only when it cannot check a file without it.

The game and the port are separate prerequisites. SixM provides neither. You can find them from
https://portwatch-vi.xyz.

## Join

Select **Play** to join SixM Online, or pick a server from **Servers**. For a server you were given,
use **Saved Servers > Direct connect** and enter its address, port and TLS key. Join when the
launcher reports that your installation is compatible. An account, a prepared installation, a
compatible server and an accepted spawn in the game are separate steps: a loaded single-player
world alone does not prove a multiplayer session was admitted.

Joining needs no port forwarding: only a server's host opens a port.

Once you are in, see [Play SixM Online](play.md) for the controls. Problems:
[troubleshooting](troubleshooting.md).
