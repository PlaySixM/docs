# Troubleshooting

Find the message you see below. Setting up for the first time? Follow
[getting started for players](getting-started/players.md) step by step. Error codes such as
`SIXM-GAME-1002` are explained in the website's
[common issues and error codes](https://sixm.win/docs/common-issues/). Still stuck: ask on the
[SixM Discord](https://discord.gg/playsixm) with the exact message and a support bundle (launcher >
**Diagnostics** > **Generate support bundle**).

## Setting up the game

### "Choose the staged Larp folder containing bin/larp.exe"

You pressed **Play** or **Join**, but your installation is not prepared for online play yet. The
message names LarpCity, but VODKA players see it too. Later launchers say "Prepare this
installation first" instead.

1. Go to **Installations** and select your installation.
2. Check the **Host folder**. It must be the folder that contains your port's program: the
   LarpCity folder (the one with `bin\larp.exe` inside), or the VODKA folder (the one with
   `vodka.exe`). See [which folder do I pick](getting-started/players.md#which-folder-do-i-pick).
3. Select **Prepare** and wait until it finishes. The box is then called **Prepared host**.
4. Go to **Play** and join again.

Do not change the **Prepared host** folder by hand afterwards. If Prepare stops with an error, read
the message under the button: it says what is missing.

### "Choose the game directory containing the supported game executable"

The **Game folder** on **Installations** is not the game's folder. Select **Browse…** and choose
the folder that directly contains `game_scarlett_master.exe`.

### "No ... files found here" under the host folder

The **Host folder** is not the folder of the port chosen in the **Compatibility host** list. Choose
the folder that contains `larp.exe` in a `bin` folder (LarpCity) or `vodka.exe` (VODKA), or change
the list to match your folder.

### VODKA or LarpCity: which one do I have?

Open the folder in File Explorer. If it contains `vodka.exe` or `vodka-continued.exe`, it is VODKA: choose
**VODKA or Vodka Continued (NVIDIA RTX)**, or **VODKA RDNA (AMD Radeon)** if `play.ps1` is beside it. If it has a
`bin` folder with `larp.exe` inside, it is LarpCity: choose **LarpCity**.

### "Online content was removed or rolled back"

From 0.2.48 **Prepare** puts removed Online content back. Go to **Installations**, select your installation and select **Prepare**.

### A server page stays blank, or `SIXM-UI-1003`

1. Update SixM if the launcher offers it. 0.2.48 has a new way to show pages [untested on Windows 10].
2. Open **F8 > Online > Server Pages**, choose the last row, **Pages stay invisible? Show them another way**, and open the page again.
3. Leave the server, join again and open the page once more.

The game itself goes on. If the page still does not open, send a support bundle on the [SixM Discord](https://discord.gg/playsixm).

## Network and sign-in

### The launcher cannot reach SixM

Sign-in, the server list or updates do not work, and the launcher says something like "the account
service's host name was not found", "the account service is not reachable", "did not answer in
time" or "Server directory unavailable". Your PC cannot reach SixM's servers. From 0.2.48 the launcher waits
longer and tries once more by itself. Still no luck? Try these in order:

1. Open https://sixm.win in your browser on the same PC. If it does not load either, the problem is
   your network, not the launcher.
2. Turn off any VPN or proxy, then try again.
3. Allow SixM in your antivirus or firewall, then restart the launcher.
4. Clear Windows' saved address lookups: press **Start**, type `cmd`, open **Command Prompt**, type
   `ipconfig /flushdns` and press **Enter**. Restart the launcher.
5. Some internet providers and networks fail to look up or block website names (this is called
   **DNS**). Use a public DNS service instead: open Windows **Settings** > **Network & internet**,
   select **Wi-Fi** or **Ethernet**, then your connection (on Wi-Fi: **Hardware properties**). Next
   to **DNS server assignment** select **Edit**, choose **Manual**, turn on **IPv4**, enter
   `1.1.1.1` as **Preferred DNS** and `1.0.0.1` as **Alternate DNS**, and select **Save**. Restart
   the launcher.
6. Still nothing? Try another network, for example your phone's hotspot. If SixM works there, your
   usual network blocks it: ask whoever runs it (your internet provider, school or workplace).

## More problems

**Browser sign-in does not return.** After you choose **Sign in to the launcher**, the website hands your sign-in back to the launcher on your own PC (`127.0.0.1`). Start a fresh sign-in from the same open launcher. An antivirus, a browser extension or a firewall that blocks local connections can stop this step: allow SixM, then try again. Never share the callback URL or token files.

**The installer reports a damaged file.** Re-download the official installer, compare the SHA-256 with the official release page and rerun Setup. Use Installations → Repair for a prepared runtime. Keep original save files separate from the managed profile.

**An installation is missing.** Browse to the installed game and the supported compatibility host. Check the build. When the launcher rejects a hash or build, use a matching approved release.

**Prepare stops at "Isolated SixM profile".** The first Prepare copies your setup and can take a few minutes. If it fails, the launcher shows the reason (from v0.2.40; older launchers show only "Host setup did not finish"). The usual causes:

- No save yet. Load free roam once in the host on its own, save, close it, then Prepare again. A save copied by hand belongs in `data\7952987A` inside the host's folder, with `saves` and `storage` in it.
- The release ZIP is from another release than your host folder. Select the ZIP of the same release; the launcher names the release it needs. From v0.2.41 Prepare works from the host's installed folder and asks for the ZIP only when a file cannot be found or checked; the message names that file.
- On launchers before v0.2.40, Windows PowerShell's execution policy can block the setup script. Run `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` in PowerShell once, then Prepare again.

**The launcher says my host version is not supported.** Every release of a compatibility host changes files SixM works with, so SixM checks each release before the launcher accepts it. From v0.2.41 a newer build of a supported host that SixM has not tested yet is allowed with a warning ("SixM hasn't tested ... yet: it should work; tell us if something breaks"); a release SixM marks unsupported is still refused. Keep or install a supported release until a launcher update adds the new one. The [player guide on sixm.win](https://sixm.win/docs/player-alpha/) lists the supported releases.

**Do I need to forward a port?** Not to play. Joining a server needs no router changes; only a server's host opens a port.

**Linux or Mac.** The launcher and the game client are Windows only. Proton and Wine have not been tested. Servers run on Linux: see the [Linux guide](hosting/linux.md).

**Chat or the player list does not open.** Press Y for chat and Page Up for the player list, or the keys you chose in F8 > Online > Controls. The keys work only while you are connected to a server.

**Nobody hears you.** Open F8 > Settings > Voice after joining. Check the voice mode and the microphone, and watch the level meter while you speak. With push to talk, hold N (or your chosen key). The player list shows "no voice chat" for a player whose client has no voice, and the server may run without voice. Other players must be within the voice range, 25 metres by default.

**The game doesn't save while I'm online.** From v0.2.43 SixM holds the story's autosaves while you are connected to a server, because the game cannot save a SixM character and showed "Couldn't save" after a death. Saving works again a few seconds after you leave the server; your offline story is untouched.

**Another player is missing.** Check admission, server identity and player count first. Then compare the two clients' world generation and connection diagnostics. A nameplate, a local NPC or a live single-player clock alone cannot establish successful two-way replication. Redact account details, machine paths and network addresses before sharing diagnostics.

**A server does not start or players time out.** See the troubleshooting tables in the [Windows](hosting/windows.md#troubleshooting), [Linux](hosting/linux.md#troubleshooting) and [Pterodactyl](hosting/pterodactyl.md#troubleshooting) guides.
