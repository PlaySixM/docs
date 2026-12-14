# Troubleshooting

**Browser sign-in does not return.** Start a fresh sign-in from the same open launcher. Verify connectivity to the official account service and allow the launcher to receive its loopback callback. Never share the callback URL or token files.

**The installer reports a damaged file.** Re-download the official installer, compare the SHA-256 with the official release page and rerun Setup. Use Installations → Repair for a prepared runtime. Keep original save files separate from the managed profile.

**An installation is missing.** Browse to the installed game and the supported compatibility host. Check the build and choose the intended save source. When the launcher rejects a hash or build, use a matching approved release.

**Chat or the player list does not open.** Press Y for chat and Page Up for the player list, or the keys you chose in F8 > Online > Controls. The keys work only while you are connected to a server.

**Nobody hears you.** Open F8 > Settings > Voice after joining. Check the voice mode and the microphone, and watch the level meter while you speak. With push to talk, hold N (or your chosen key). The player list shows "no voice chat" for a player whose client has no voice, and the server may run without voice. Other players must be within the voice range, 25 metres by default.

**Another player is missing.** Check admission, server identity and player count first. Then compare the two clients' world generation and connection diagnostics. A nameplate, a local NPC or a live single-player clock alone cannot establish successful two-way replication. Redact account details, machine paths and network addresses before sharing diagnostics.

**A server does not start or players time out.** See the troubleshooting tables in the [Windows](hosting/windows.md#troubleshooting), [Linux](hosting/linux.md#troubleshooting) and [Pterodactyl](hosting/pterodactyl.md#troubleshooting) guides.
