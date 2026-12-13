# Troubleshooting

**Browser sign-in does not return.** Start a fresh sign-in from the same open launcher. Verify connectivity to the official account service and allow the launcher to receive its loopback callback. Never share the callback URL or token files.

**The installer reports a damaged file.** Re-download the official signed installer, compare the SHA-256 with the official release page and rerun Setup. Use Installations → Repair for a prepared runtime. Keep original save files separate from the managed profile.

**An installation is missing.** Browse to the installed game and the supported compatibility host. Check the build and choose the intended save source. When the launcher rejects a hash or build, use a matching approved release.

**Another player is missing.** Check admission, server identity and player count first. Then compare the two clients' world generation and connection diagnostics. A nameplate, a local NPC or a live single-player clock alone cannot establish successful two-way replication. Redact account details, machine paths and network addresses before sharing diagnostics.
