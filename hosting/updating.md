# Updating and backups

A SixM server keeps itself current. Each update is checked against its SHA-256 checksums, keeps
the previous version next to the new one, and backs up the world first. An update replaces the
server program's folder. The data folder (`sixm-data`: world, configuration, operators,
resources and TLS identity) stays, so players keep the same join details. From 0.2.46 the server also
updates SixM's own resources in `sixm-data/resources` when you never edited them.

`https://downloads.sixm.win/server/latest.txt` names the newest version.

**From 0.2.48 to 0.2.49:** automatic, nothing to add ([what is different](../developers/upgrading.md#from-0248-to-0249)).

**From 0.2.47 to 0.2.48:** automatic, SixM's resources included. **Players lose the mod menu** (spawning cars, teleports, weapons)
until you add `mode = "everyone"` under `[menu]` in `gameplay.toml`: [who has what after the update](../developers/upgrading.md#players-lose-the-mod-menu).
Did you edit `vehicles.freeroam`? Set `target_slack_m = 60.0` in its `config.toml`.

**From 0.2.46 to 0.2.47:** automatic, SixM's resources included. Does your `[grants]` table have lines for
`online.races`, `online.street`, `online.jobs.taxi` or `online.missions`? Each needs one more permission, or it stays at its
old version: [the four lines to copy](../developers/upgrading.md#four-lines-under-grants).

**From 0.2.44 to 0.2.46:** automatic, like every update before it. SixM's resources update themselves from
now on, your `gameplay.toml` is never changed. Does your `[grants]` table have lines for `online.property`,
`online.races` or `online.street`? Add `"sixm.interact"` to each, best before the update, or those three stay at
their old version. A server without a `mode` line does not get the six new resources by itself. Read [Upgrading to 0.2.46](../developers/upgrading.md#from-0244-to-0246)
for what you may want to add.

**From 0.2.42 to 0.2.43:** automatic, like every update before it (Linux within the hour while
nobody plays; Windows and Pterodactyl at the next start). The update replaces the server program
only: copy the new and changed SixM Online resources and the settings you want into `sixm-data`,
and read the breaking changes (race joining, the game's wallet, PvP protection, the account check)
in [Upgrading to 0.2.43](../developers/upgrading.md#from-0242-to-0243). Players need the 0.2.43
launcher for the new features; older clients still join.

**From 0.2.41 to 0.2.42:** automatic, like every update before it: a 0.2.41 server reads `0.2.42`
and updates itself (Linux: within the hour while nobody plays; Windows and Pterodactyl: at the next
start). Players need the 0.2.42 launcher for the new pool prompt, the race start grid and NPC loot;
older clients still join. Pterodactyl hosts should import the new [egg](egg-sixm.json) once: hotfix
versions such as `0.2.42.1` carry a fourth number, which eggs imported before 0.2.42 refuse on a
reinstall. See [Upgrading to 0.2.42](../developers/upgrading.md#from-0241-to-0242).

## When each platform updates

| Platform | When | Turn it off | Stay on one version |
|---|---|---|---|
| [Linux installer](linux.md) | Hourly timer, only while nobody is playing. `sudo sixm update` updates now and disconnects players | `sudo sixm auto-update off` | `SIXM_VERSION=0.2.40` in `/etc/sixm/sixm.env` |
| [Windows](windows.md) and the plain Linux archive | Every start: a restart is an update | `-NoUpdate` / `--no-update`, or `SIXM_AUTO_UPDATE=0` | `SIXM_VERSION=0.2.40` |
| [Pterodactyl](pterodactyl.md) | Every start, with the Auto Update variable on: a **Restart** is an update. Off: **Reinstall** updates | Auto Update = 0 | The SixM Version variable (admin only) |
| [Docker](docker.md) (image not published yet) | Never by itself: the image tag decides | | Pin the tag, `ghcr.io/playsixm/sixm-server:0.2.40` |

A server installed with a custom Pterodactyl `DOWNLOAD_URL` never updates itself. A Pterodactyl
server installed before auto-update existed (SixM 0.2.37 and older) needs one **Reinstall** to get
a server that updates itself.

Any failure during an update (no network, a checksum mismatch, a locked file) keeps the current
version and starts it, with one line in the log that says why.

## What an update does

1. Reads `latest.txt` (10 seconds at most), or the version `SIXM_VERSION` names.
2. Downloads the archive and its `.sha256`, and checks both and every file in `SHA256SUMS`.
3. Archives `sixm-data/state` to `sixm-data/backups/`. The newest three backups are kept.
4. Moves the current server to `<folder>.previous` and puts the new one in its place. The folder
   keeps its name; its `VERSION` file says what it holds.
5. Starts the new server with the same options.

`SIXM_DOWNLOADS` points updates at a mirror with the same layout.

## The resource lines in the log

From 0.2.46 the server says at start what it did with SixM's own resources:

| Line | Meaning | What you do |
|---|---|---|
| `resource_updated` | A resource has its new version | Nothing |
| `resource_added` | A new resource was put in your folder | Nothing |
| `resource_held` | The new version needs a permission you have not given. The old version still runs. For a new resource: it was not added | Do what the line says, mostly a permission under `[grants]`, and restart |
| `resources_new` | Your `gameplay.toml` has no `mode` line, so this version's new resources were not added. The line names them. It comes once per server version | Nothing, or [add the ones you want](../developers/upgrading.md#a-server-without-a-mode-line) |
| `resource_outdated` | You edited this resource, so it was left alone | `resource update <id>` in the console updates the files you did not edit |
| `resource_put_back` | The new version did not start. The old one is back | Read the error in the line |

The old files of an updated resource are kept in `sixm-data/backups/resources`, the last five times. To
switch this off: `update_unedited = false` under `[resources]` in `gameplay.toml`.

## Before you update by hand

- Check that nobody is playing: `players` in the console, or `sixm status` on Linux. An update
  restarts the server and disconnects everyone.
- Announce a restart with warnings instead of pulling the plug: `restart schedule 10m Update`
  in the console, or from 0.2.41.7 `restart notice 10 Update` (it only warns; you restart at zero).
  On Linux `sudo sixm update --in 10` warns and then updates.

## Roll back

Linux installer:

1. `sudo sixm stop`.
2. Move `/srv/sixm/server.previous` back to `/srv/sixm/server`.
3. Set `SIXM_VERSION` to the old version in `/etc/sixm/sixm.env`, so the timer does not update again.
4. Going back from 0.2.46 or newer: copy the folders inside the newest folder of `sixm-data/backups/resources` back
   into `sixm-data/resources`.
5. If the new version changed the database, extract the matching backup from
   `sixm-data/backups/` over `sixm-data/state`.
6. `sudo sixm start`.

Windows and the plain archive: stop the server, move `<folder>.previous` back, and start with
`SIXM_VERSION` set to the old version (or `-NoUpdate`). Restore `state` from `backups` the same
way if needed.

## Back up

The automatic backups cover updates only. For your own backups:

1. Stop the server (`sudo sixm stop`, Ctrl+C in the window, or **Stop** in the panel). A stop saves
   every session first.
2. Copy the whole `sixm-data` folder.
3. Start the server again.

`gameplay backup` in the console writes a copy of the gameplay database to `state/backups` while
the server runs.

`state/gameplay.db` is the world: characters, money, items, properties and every resource's
store. `state/tls` is the server's identity: anyone who has it can pretend to be your server. Keep
backups private and never share `state/tls`.

## After an update

- `sixm status` (Linux) or `status.ps1` / `status.sh` prints the running version.
- The `mode` line and any `resource_failed` lines in the log show whether every resource started.
