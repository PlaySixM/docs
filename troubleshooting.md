# Troubleshooting

**Browser sign-in does not return.** Start a fresh sign-in from the same open launcher. Verify connectivity to the official account service and allow the launcher to receive its loopback callback. Never share the callback URL or token files.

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
