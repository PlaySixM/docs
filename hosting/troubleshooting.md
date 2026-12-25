# Server troubleshooting

The server explains most problems itself, in one sentence in its log. Find the line, then the row
below. Platform details are in the [Linux](linux.md#troubleshooting),
[Windows](windows.md#troubleshooting) and [Pterodactyl](pterodactyl.md#troubleshooting) guides.

Where the log is:

| Platform | Log |
|---|---|
| Linux installer | `sixm logs -f` |
| Windows | The server window, and `sixm-data\logs` |
| Pterodactyl | The **Console** tab |
| Plain archive | The terminal, and `sixm-data/logs` |

The server writes one JSON object per line. The `event` field says what happened.

## The server does not start

| Message | What to do |
|---|---|
| `TCP port 30122 is already in use ... by <program>` | Stop that program, or use another port (`sudo sixm set port 30123`, `-Port 30123`, or another allocation in the panel) |
| `built for x64 (x86_64) Linux and this machine is aarch64` | Use an x64 machine. ARM is not supported yet |
| `needs glibc 2.39 or newer` | Use Ubuntu 24.04 or newer, or Debian 13. In Pterodactyl, select the Ubuntu 24.04 image |
| `OpenSSL 3 is missing` | Install the package the message names |
| `Install the Microsoft Visual C++ x64 Redistributable first` | Answer Y to the offer, or install it from Microsoft |
| An error that names `gameplay.toml` or `server.toml` and a key | Fix that line. The server refuses unknown keys and bad values instead of guessing, for example in `[client]` |
| A malformed `operators.toml` | The error names the entry. Fix it while the server is stopped |

## Players cannot join

| Symptom | What to do |
|---|---|
| Players time out | The port is not reachable. Check the provider's firewall (a cloud security group), the router's port forward at home, and the panel allocation. `sixm status`, `status.ps1` or `status.sh` shows whether the server answers locally |
| Your router's WAN address is not your public address | Your provider uses CGNAT: forwarding cannot work. Ask for a public IPv4 address or use a VPS |
| Players see a pin mismatch | They have an old TLS key. Send them the key from `sixm join` or `sixm-data/JOIN.txt`. The key changes only if `state/tls` was deleted or replaced |
| Players are refused because the server is full | Raise `max_players` (1 to 64 in the scripts): `sudo sixm set max-players 32`, `-MaxPlayers 32` or the panel variable |
| Only staff can join | `maintenance on` is set. `maintenance off` in the console |
| The server is not in the launcher's server list, or sixm.win shows it "unverified" or "never connected" | It needs a registration and a heartbeat: `sudo sixm doctor` (`doctor.cmd` on Windows, the `registration` console command in a panel) names the missing step. See [Registration](registration.md) |
| A player is refused | They may be banned (`ban list`) or missing from the allowlist when `[access] allowlist = true` (`allowlist add sixm:<id>`) |
| Players get "This server could not check your SixM account" (`SIXM-AUTH-1006`), or on 0.2.42 "The server refused the account login" while the log shows only `admit`, `join` and `movement_refused` | The server cannot reach the account service. The doctor (`sudo sixm doctor`, `doctor.ps1` or `doctor.sh`) names the failing account check; `sixm logs \| grep -E 'account_check\|login_refused'` shows why. Allow outgoing HTTPS (TCP 443) to `auth.sixm.win` over IPv4 and check DNS (and, on Windows, a proxy or an antivirus's HTTPS filtering). 0.2.43 admits players on their verified sign-in meanwhile (`[auth] online_status_unavailable`, [configuration](configuration.md#auth)) and logs `login_unchecked` |
| Players get "Sign-in refused as expired" (`SIXM-AUTH-1007`) | A clock is wrong by more than a few minutes. On Linux: `sudo timedatectl set-ntp true`; on Windows, turn on automatic time. Players fix their own PC's clock the same way |

## A resource fails

| Log line | What to do |
|---|---|
| `resource_failed` | The resource did not start. `error` names the file and line, or a missing dependency. Undo the last change, or fix it and `resource ensure <id>` |
| `resource_failed` for a resource your mode starts | The mode starts a resource that is not installed. Copy it into `resources/` ([Server modes](../developers/server-modes.md#resources-a-mode-needs)) |
| `resource_permissions_missing` | The resource asks for permissions you did not grant. The line shows the `[grants]` entry to add. Grant only what you agree with, then restart |
| `resource_problem` | A folder under `resources/` has an invalid `resource.toml`. The message says what is wrong |
| `time limit exceeded` in a resource's error | The resource does too much in one call ([Performance and limits](../developers/performance.md)). `[gameplay] script_time_per_call_ms` in `gameplay.toml` gives it more (default 250, at most 1000). With `(real time: ...)` behind it, the disk or the machine is too slow. Up to 0.2.46 a slow disk alone could cause it |
| `instruction limit exceeded` or `not enough memory` | The resource ran into its budget. Report it to the resource's author |
| A resource stops after many errors | 20 errors in 10 seconds stop a resource. `resource info <id>` shows the last error; `resource ensure <id>` starts it again |

`resource info <id>` shows a resource's state, version, dependencies, permissions requested,
granted and missing, and its last error. `resource list` shows every resource.

## Vehicles and players

| Log line | Means |
|---|---|
| `vehicle_relocated` | A car was moved where its driver's game had it after a jump no driving explains (a teleport, a respawn). `by` is `client` or `server`, `activity` is `true` in a race or mission. Normal; from 0.2.41.7 a car is never refused for speed |
| `vehicle_spawned`, `vehicle_despawned` | Every spawn and despawn with the model, the reason and the position (0.2.41.7). A missing `vehicle_spawned` after a player's spawn request means the server refused it (see the resource's log line); one that is there means the player's game did not show it |
| `player_relocated` | The server moved a player where their game put them (a teleport, an apartment door), 0.2.41.7 with a 0.2.41.4 or newer client |
| `player_relocation_refused` | It did not: `reason` says why (dead, seated in a vehicle, wrong frame) |
| `net_stats` | Network load after each `server_stats` line (0.2.41.7). A high `loop_max_ms` or `tick_late_max_ms` means the host is too slow or overloaded |
| `npc_loot` | 0.2.42: one wallet rise and what the server did with it: `outcome` is `credited`, `partly` or `capped` (the hour or day limit), `too-large` (above `max_per_pickup`), `no-kill` (no NPC kill within `kill_window_s`), `no-kill-data` (a client older than 0.2.42), `from-zero`, `duplicate`, `totals-unknown` or `refused` |
| `npc_loot_reset` | 0.2.42: a new wallet baseline (`why`: death, respawn, body, model, runtime, appearance, creator, client). Normal |
| `pvp_protection` | 0.2.43: a player switched PvP protection on or off (`why`: `player`, or `menu-policy` when the F8 menu policy took it away) |
| `game_wallet_spend` | 0.2.43, `[economy] game_wallet = "sync"`: what a player's game spent of its own (a repair, a shop) and what was charged (`charged_cents`; `short` when the cash did not cover it) |
| `weapon_check`, `weapon_denied`, `weapon_fire_rate` | 0.2.43 weapon sync: a hit compared with the shooter's weapon state (logged only), a weapon `[weapons]` shows holstered, shots over `max_shots_per_second` |
| `homes:` (at start) | 0.2.42: one line per apartment, its door and inside and whether it is `OFFERED`. An apartment whose interior is not measured offers the street door only |

## Commands do not work

| Symptom | What to do |
|---|---|
| `/help` lists nothing useful for you | You have no role. `operator set YourName owner` in the console ([Operators](operators.md)) |
| A player command from a resource is unknown | Add its name to `[player_commands] allowed` in `gameplay.toml` and restart |
| `/time` or `/resource restart` is refused | Your role lacks the configure permission: moderators cannot use them |
| `resource refresh` or `resource watch` is refused | On an official realm the server refuses them while it runs. Community servers allow them |

## Still stuck

Collect the log lines around the problem and the output of `resource info <id>` when a resource
is involved. Remove account ids, addresses and keys before you share them.
