# Roleplay

`mode = "roleplay"` makes a roleplay server from the gameplay services (characters, money,
inventory, shops, properties) and three small resources you can read, change or replace:
`roleplay.core`, `roleplay.chat` and `roleplay.jobs` (in the [resources](https://github.com/PlaySixM/resources) repository). Races, activities and
car spawning are not part of it. SixM 0.2.44. To build your own framework on it, or to compare it
with ESX and QBCore, see [Frameworks](frameworks.md).

## Set it up

The server package has everything the mode needs from SixM 0.2.44. Stop the server and back up
`sixm-data` first, and keep the resource folders you already have.

1. Copy the five folders inside the server package's `optional/roleplay/` into
   `sixm-data/resources/`: `roleplay.core`, `roleplay.chat`, `roleplay.jobs`, `gameplay.shops` and
   `gameplay.apartments`. They are also in the [resources](https://github.com/PlaySixM/resources)
   repository. Each folder has its own `resource.toml`. If you edited one of them before, merge
   your changes first.
2. Put `mode = "roleplay"` at the very top of `sixm-data/gameplay.toml`, before `[gameplay]`.
   Replace a `mode` line that is already there. The `mode` under `[listing]` only changes the
   label in the server browser, and `SIXM_MODE` or `--server-mode` wins over the file.
3. Remove the freeroam settings that override the mode. The `gameplay.toml` that comes with the
   server is written for freeroam, and its values win over the mode:
   - under `[player_commands]`, delete the whole `allowed` and `no_session` lists, or `/pay`, `/me`
     and the other roleplay commands stay off
   - under `[ui]`, delete `resources` and `hud_modules`, or the character, inventory and bank pages
     stay off
4. Until you have tried the character page on your server, let players go straight in with their
   last character. Add this at the end of `gameplay.toml`:

   ```toml
   [resource_config."gameplay.characters"]
   auto_create = true
   auto_select = true
   ```

5. Start the server. The `mode` line names `roleplay`. A `resource_failed` line names a resource
   that is missing or broken ([Resources a mode needs](server-modes.md#resources-a-mode-needs)).

**Stuck on "Loading character"?** The first join works and later ones hang when the mode waits for
a character choice but the character page is off. Steps 3 and 4 fix it.

The shop items and the apartment locations are examples with placeholder positions: change them
for your server. The full roleplay setup has not been tested in game on 0.2.44 yet.

## What players get

| Command | Does | Resource |
|---|---|---|
| (at join) | New accounts get a character; players with characters choose one on the character page (up to 3) | `gameplay.characters` |
| `/money` | Cash and bank | `roleplay.core` |
| `/pay <player> <amount>` | A bank transfer, by character name or id (`/pay Bo Diddley 25`) | `roleplay.core` |
| `/deposit <amount>`, `/withdraw <amount>` | Between cash and bank | `roleplay.core` |
| `/id` | Your id, for others to `/pay` you | `roleplay.core` |
| `/use <item>` | Uses an item from your inventory (resources handle it) | `roleplay.core` |
| plain chat | In character, heard within 20 m: "Ada Lovelace says: ..." | `roleplay.chat` |
| `/me`, `/do` | Actions and descriptions, within 20 m | `roleplay.chat` |
| `/ooc`, `/looc` | Out of character: everyone, or within 20 m; shows the account name and staff role | `roleplay.chat` |
| `/whisper`, `/shout` | 3 m and 50 m | `roleplay.chat` |
| `/job`, `/jobs` | Your job and grade; every job, grade and salary | `roleplay.jobs` |
| `/duty` | On or off duty; salary to the bank every 10 minutes on duty | `roleplay.jobs` |
| `/hire <player> <job> [grade]`, `/promote <player> <grade>`, `/fire <player>` | For a job's bosses and server staff | `roleplay.jobs` |
| `/buy`, `/inventory`, `/wear` | The general store and your items | `gameplay.shops` |
| `/apartments`, `/apartment-buy`, ... | Properties | `gameplay.apartments` |
| `/players`, the Page Up list | Who is on the server | `online.chat` |

New characters start with $500.00 cash and $2,500.00 in the bank, once. The HUD shows vitals,
cash, bank and job, needs, voice and location; the bank, inventory and character pages are on.
The mode also asks every game to show name tags only to staff, within 15 m, and to turn off the
wanted level and police dispatch ([client options](server-modes.md#client-options-client): sent by
the server, applied as the game reads them).

## Roles and permissions

- **Staff** are server operators (`operator set <account> admin`, [operators](../hosting/operators.md)):
  owner, admin, developer, moderator, viewer, with the in-game commands `/kick`, `/ban`, `/mute`,
  `/announce` and the rest. Their role shows in OOC chat and the player list.
- **Job grades** come from `roleplay.jobs`: a grade with `boss = true` manages its job. Owners and
  admins (`staff_roles`) manage every job.
- **Custom permissions** go in `server.toml` roles. For example, a "hr" role that may hire for
  every job:

  ```toml
  [[roles]]
  name = "hr"
  permissions = ["roleplay.jobs.manage"]
  ```

  Resources check them with `msix.players.allowed{session, permission}`.

## Change it

In `gameplay.toml`:

```toml
mode = "roleplay"

[resource_config."roleplay.core"]
starting_cash = 100000           # cents: 1,000.00
starting_bank = 0

[resource_config."roleplay.chat".extra_channels.radio]   # /radio for everyone
range_m = 0
format = "[Radio] {name}: {text}"

[player_commands]
"allowed+" = ["radio"]

[resource_config."roleplay.jobs"]
pay_interval_s = 900
jobs = [
  {id = "police", label = "Police", grades = [{name = "Officer", salary = 45000}, {name = "Chief", salary = 70000, boss = true}]},
  {id = "news", label = "Weazel News", grades = [{name = "Reporter", salary = 30000, boss = true}]},
]
```

Where players join is fixed to the marina on 0.2.44. `[[vitals.spawn_points]]` does not change it.

`resource_config` replaces a resource's top-level keys: `jobs = [...]` replaces every job. To keep
the roleplay mode but swap a part, remove it and add yours:

```toml
[resources]
"start-" = ["roleplay.jobs"]
"start+" = ["acme.jobs"]
```

## Your own economy or inventory instead

The gameplay services are part of the server and always run; they are not resources you can
unload. To use your own systems, leave them unused: don't grant `economy.*`, `inventory.*`,
`shops.*` or `property.*` to any resource, leave `bank` and `inventory` out of `[ui] resources`,
and keep your data with `msix.characters.data.*` (per character) and `msix.store.*` (per
resource). The resources on top (`gameplay.characters`, `roleplay.*`, `online.*`) can be removed
or replaced. Without `gameplay.characters`, players join with no character until a resource of
yours creates or selects one (`msix.session.create_character`, `msix.session.select_character`).

## Build on it

| Hook | Use |
|---|---|
| Event `roleplay.item.use {session, character_id, item_id, def_id}` | `/use` raised it: handle the items you know, then `msix.resources.call("roleplay.core", "consume", character_id, item_id, 1)` |
| Event `roleplay.jobs.duty {character_id, session, job, on_duty}` | Someone went on or off duty (radios, dispatch, uniforms) |
| Event `roleplay.jobs.changed {character_id, job, grade}` | Hired, promoted or fired |
| Export `roleplay.core.find_player(query)` | `{session, character_id, name}` by name or id |
| Export `roleplay.core.money(character_id)` | `{cash, bank}` |
| Export `roleplay.core.format_money(cents)` | `"$1,234.50"` |
| Export `roleplay.jobs.job_of(character_id)` | `{job, label, grade, grade_name, boss, on_duty}` |
| Export `roleplay.jobs.on_duty(job)` | Who is on duty for a job (`nil`: every job) |

Declare the dependency (`[dependencies] "roleplay.core" = "^1.0"`) to call its exports. Each
roleplay resource has a `test.lua` with examples of driving it in tests.
