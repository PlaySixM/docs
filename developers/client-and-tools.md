# For tool authors: key bindings, capabilities and log lines

**SixM 0.2.43.** This page is for people who write tools around SixM rather than resources: server
panels and log readers, launcher add-ons and key binding editors. Resource authors do not need it:
the server and the game client handle everything here.

## Key binding files

The player's SixM keys live in three plain text files on the player's PC. The launcher's
**Controls** page (0.2.43) and the in-game F8 menu read and write the same files, so they are the
only record: a tool that edits them while the game is closed changes the keys the next time it
starts. Write only the lines you change and keep the others.

| File | Where | Lines |
|---|---|---|
| `keys.cfg` | `%LOCALAPPDATA%\SixM\` | `chat=<VK>` and `players=<VK>`: decimal Windows virtual-key codes. Only Y (89) or Page Up (33), and the two must differ (the game passes only those and F2-F12 to SixM's pages). Defaults: chat Y, players Page Up |
| `voice.cfg` | `%LOCALAPPDATA%\SixM\` | `ptt_key=<VK 1-254>` (push to talk, default N, 78) and `ptt_pad=<XInput button bits>` (a controller button, 0 for none), decimal. 0.2.43: `ptt_ps_mic=1` makes a DualSense's mic button talk too (read from HID, never written to the pad) |
| `settings.ini` | `SixMMenu\` beside the game's mod folder, in each copy of the game the launcher prepared | The F8 menu's hotkeys by name: `menu_key=F8`, `menu_pad=RB+Left`, `noclip_key=F11`, `first_person_key=F12`, `spooner_key=Home`, and `waypoint_key`, `undo_teleport_key`, `auto_drive_key`, `vehicle_jump_key`, `restore_character_key`, `clean_key`, `ghost_key` with their `_pad` lines. A value is a key name (`F8`, `Page Up`, `Num 5`, `A`), `auto` (the menu's own default) or `none` (only for optional hotkeys; the menu key is required) |

Key names in `settings.ini` are the menu's own: `F1`-`F12`, `A`-`Z`, `0`-`9`, `Num 0`-`Num 9`,
`Mouse 3`-`Mouse 5`, `Backspace`, `Tab`, `Enter`, `Shift`, `Ctrl`, `Alt`, `Space`, `Page Up`,
`Page Down`, `End`, `Home`, the arrows (`Left`, `Up`, `Right`, `Down`), `Insert`, `Delete` and the
punctuation keys (`;`, `=`, `,`, `-`, `.`, `/`, `` ` ``, `[`, `\`, `]`, `'`); `0x77` (hex) also
works. Controller bindings are button names joined with `+` (`RB+Left`).

A server cannot change a player's keys. It can suggest defaults to SixM's own interface with
`[client] keybinds` ([server modes](server-modes.md#client-options-client)).

## Client capabilities

Each 0.2.43 feature that needs the player's game is a capability the player's client asks for when
it joins. The server logs what it granted in the `admit` line (`"caps": "gameplay,spatial,..."`),
and `--require-caps <names>` refuses clients without them (`missing=<names>` in the refusal). New in
0.2.43:

| Name in `caps` | What it means |
|---|---|
| `vehicle-look` | The client shows SixM cars in the paint the server keeps for them |
| `weapons` | The client sends and shows weapon state (held, aimed, fired, reloaded) |
| `population` | The client shows the server's pedestrians, police and site NPCs, and runs some of them |

Shared traffic and parked cars come with `population` for a 0.2.43 client and have no name of
their own in the log. A client without a capability is never sent that part and keeps the 0.2.42
behaviour (its own pedestrians and traffic, no weapon or paint sync); older servers never grant
them. This page does not document the network protocol. It is in the
[source code](https://github.com/PlaySixM/SixM/tree/main/protocol).

## Log lines

New `sixm-server` log events in 0.2.43, for panels and log readers:

| Event | Fields |
|---|---|
| `account_check` | `ok`, `detail`: whether the server can reach the SixM account service (at start, and when it fails or recovers). Also kept in `sixm-data/state/account-status.json` with the counts of refused and unchecked logins |
| `login_refused` | Why a login was refused at the account check (the client shows the same reason) |
| `login_unchecked` | A login admitted on its verified join token while the account service could not be reached (`[auth] online_status_unavailable = "admit"`) |
| `pvp_protection` | `session`, `enabled`, `why` (`player` or `menu-policy`) |
| `menu_override` | `session`, `resource`, `cleared`: a resource changed a player's menu policy |
| `game_wallet_spend` | `session`, `character_id`, `spent`, `charged_cents`, `short` |
| `weapon_check`, `weapon_denied`, `weapon_fire_rate` | Weapon sync: a hit checked against the shooter's weapon, a denied weapon shown holstered, shots over `max_shots_per_second` |

The doctor (`sixm doctor`, `doctor.ps1`, `doctor.sh`) checks the account service from the server's
machine and reads the running server's `account-status.json` ([troubleshooting](../hosting/troubleshooting.md#players-cannot-join)).
