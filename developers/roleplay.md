# Roleplay

`mode = "roleplay"` makes a roleplay server from the gameplay services (characters, money,
inventory, shops, properties) and three small resources you can read, change or replace:
`roleplay.core`, `roleplay.chat` and `roleplay.jobs` (in the [resources](https://github.com/PlaySixM/resources) repository). Races, activities and
car spawning are not part of it. SixM 0.2.49. To build your own framework on it, or to compare it
with ESX and QBCore, see [Frameworks](frameworks.md).

## Set it up

1. Stop the server and make a copy of `sixm-data`.
2. Put `mode = "roleplay"` at the very top of `sixm-data/gameplay.toml`, before `[gameplay]`. Replace a
   `mode` line that is already there. The `mode` under `[listing]` only changes the label in the server
   browser, and `SIXM_MODE` or `--server-mode` wins over the file.
3. Start the server. From 0.2.46 it copies the five roleplay folders into `sixm-data/resources/` by itself
   when you have none of them. The `mode` line in the log names `roleplay`. A `resource_failed` line names a
   resource that is missing or broken ([Resources a mode needs](server-modes.md#resources-a-mode-needs)).

If your `gameplay.toml` was written for freeroam, its own values win over the mode. Delete the whole
`allowed` and `no_session` lists under `[player_commands]`, or `/pay`, `/me` and the other roleplay commands
stay off, and `resources` and `hud_modules` under `[ui]`, or the character, inventory and bank pages stay off.

**On a 0.2.44 server,** copy the folders yourself first: `roleplay.core`, `roleplay.chat`, `roleplay.jobs`,
`gameplay.shops` and `gameplay.apartments`, from `optional/roleplay/` in the server package or from the
[resources](https://github.com/PlaySixM/resources) repository.

**Stuck on "Loading character"?** The mode waits for a character choice but the character page is off.
Remove `resources` under `[ui]` as above, or let players go straight in with their last character:

```toml
[resource_config."gameplay.characters"]
auto_create = true
auto_select = true
```

The shop items and the apartment locations are examples with placeholder positions: change them
for your server. The full roleplay setup has not been tested in game yet.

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
The game's wanted level and police are on. If your players are the police, switch them off with
[client options](server-modes.md#client-options-client) (0.2.46):

```toml
[client.world]
wanted_level = false
police_dispatch = false
```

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
color = "green"                  # 0.2.46: white, grey, yellow, blue, red, green, orange, pink, purple, cyan

[player_commands]
"allowed+" = ["radio"]

[resource_config."roleplay.jobs"]
pay_interval_s = 900
jobs = [
  {id = "police", label = "Police", grades = [{name = "Officer", salary = 45000}, {name = "Chief", salary = 70000, boss = true}]},
  {id = "news", label = "Weazel News", grades = [{name = "Reporter", salary = 30000, boss = true}]},
]
```

Players without a home join at the marina. From 0.2.46 a spawn point with `join = true` changes that:

```toml
[[vitals.spawn_points]]
name = "spawn.city"
x = 120.0
y = -340.0
z = 12.0
heading = 90.0
join = true
```

`resource_config` replaces a resource's top-level keys: `jobs = [...]` replaces every job. To keep
the roleplay mode but swap a part, remove it and add yours:

```toml
[resources]
"start-" = ["roleplay.jobs"]
"start+" = ["acme.jobs"]
```

Good to know (0.2.46):

- Salaries are new money: nobody pays them, so high salaries mean prices rise. From 0.2.49 `salaries_from_account = true` takes
  them from the job's own account instead ([Work for the jobs](#work-for-the-jobs-0249)). Grades count from 1.
- A shift survives a server restart: a player who returns within `duty_resume_s` (30 minutes) is still on
  duty. Leaving the server ends the shift.
- Characters from a server that ran another mode before get the starting money once, on top of what they
  have. `[resource_config."roleplay.core"] starting_money_with_balance = false` leaves out characters that
  already have money.

## Character names

From 0.2.49 a character may have a name in the player's own alphabet: Latin with any accents, Greek, Cyrillic, Armenian,
Hebrew, Arabic, Hindi, Thai, Georgian, Korean, Chinese or Japanese. A new name has 2 to 24 letters (16 in Chinese or Japanese),
spaces, `-`, `'` and `.`, all of **one** alphabet, and nothing invisible. A name that looks like one in use is taken: `Атом` in
Cyrillic and `Atom`, `José` and `Jose`, `Ian` and `lan`. Characters that exist keep their names.

```toml
[gameplay]
character_names = "latin"   # "any" without it: this server's players read one alphabet
```

A resource that makes characters itself (`msix.session.create_character`) asks first:
`msix.characters.check_name{name}` returns `{ok, code?, message?}`, `code` being `invalid_name` or `name_taken`.

## Work for the jobs (0.2.49)

`roleplay.work` gives the four stock jobs something to do. **Not yet seen in the game.** It is not on by itself: add these
lines and restart. The server package has [roleplay.work](https://github.com/PlaySixM/resources/tree/main/resources/roleplay.work) and puts it into your data folder. Its
permissions are in the roleplay mode already.

```toml
[resources]
"start+" = ["roleplay.work"]

[player_commands]
"allowed+" = ["handsup", "cuff", "uncuff", "arrest", "release", "fine", "bill", "paybill", "refuse", "job-account",
              "revive", "fix", "meter"]
```

| Who, on duty | Command | Does |
|---|---|---|
| Police | `/cuff <player>`, `/uncuff <player>` | Handcuffs: no weapons, no driving. They open by themselves after `max_cuff_min` (15) minutes |
| Police | `/fine <player> <amount> [reason]` | From the player's bank to the police's account, at most `max_fine` ($1,000), one a minute per player |
| Police | `/arrest <player> <minutes>`, `/release <player>` | To the cells, for up to `max_jail_min` (10) minutes of being on the server. Needs a place for the cells, below |
| Paramedics | `/revive [player]` | Helps an injured player beside them up. Needs downed players (`on_death = "downed"`, above) |
| Mechanics | `/fix` | Repairs the car beside them |
| Taxi | `/meter <player>`, then `/meter` | The meter runs while the player sits in the taxi; the second one sends the bill (`fare_base`, `fare_per_km`) |
| Paramedics, mechanics, taxi | `/bill <player> <amount> [reason]` | The player pays with `/paybill` or not (`/refuse`) |
| A job's boss | `/job-account`, `/job-account pay <player> <amount>` | The job's money: see it, pay somebody from it |
| Everybody | `/handsup` | Hands up, and down again |

The server checks job, duty, distance (`reach_m`, 4 m) and instance. No money is made: it comes from the other player or from
the job's account. Handcuffs, hands up and weapons need SixM 0.2.49 ([Weapons and control](weapons-and-control.md)).

```toml
[resource_config."roleplay.work"]
jail = {x = 100.0, y = 200.0, z = 12.0, heading = 0.0, radius_m = 20}   # your cells
release = {x = 130.0, y = 200.0, z = 12.0, heading = 90.0}              # and the way out
police = ["police", "sheriff"]                                          # job ids of roleplay.jobs; also medics, mechanics, drivers

[resource_config."roleplay.jobs"]
salaries_from_account = true    # salaries come from the job's account, not from nowhere; an empty one pays nothing
```

With downed players, run `roleplay.work` instead of `roleplay.downed`: paramedics on duty are told who is injured and see them on
the map. Without help the player goes to the hospital (`hospital`, a spawn point's name) after `bleedout_s` (300), and after
`alone_s` (10) when no paramedic is on duty. Keep `[combat] respawn_fallback_s` above `bleedout_s`.

A job's account belongs to the economy as owner `{kind = "job", id = "police"}`: other resources can pay into it with
`msix.economy.transfer{from_character, to_owner = {kind = "job", id = "police"}, ...}`.

## A radio for the jobs (0.2.49)

`roleplay.radio` gives every job a radio channel: on duty, a player hears colleagues wherever they are and talks to them with the
radio key (comma, F8 > Settings > Voice). It is not on by itself: add the line and restart. The server package has
[roleplay.radio](https://github.com/PlaySixM/resources/tree/main/resources/roleplay.radio) and puts it into your data folder; its permissions are in the roleplay mode already. The server's voice chat must be
on (`--voice 1`). A player with a game up to 0.2.48 has no radio. **[untested]** Not yet heard in the game.

```toml
[resources]
"start+" = ["roleplay.radio"]     # with roleplay.work: ["roleplay.work", "roleplay.radio"]

[resource_config."roleplay.radio"]
silent = ["taxi"]                                  # jobs without a radio
channels = {police = "emergency", ems = "emergency"}   # jobs that share one; every other job has its own
```

Your own channels and calls: [Radio channels and calls](voice-channels.md).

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
