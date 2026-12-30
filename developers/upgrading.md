# Upgrading to SixM 0.2.49

What changes for server owners and resource developers in SixM 0.2.49, and in the versions before it back to
0.2.40. Coming from an older server? Read the parts in between too. A server set up by mode (`mode = "online"`, `"freeroam"` or `"roleplay"`) gets the new
grants, player commands and settings from the mode; read on if your `gameplay.toml` lists its own.

## From 0.2.48 to 0.2.49

The server updates itself and SixM's resources, as before. It never changes your `gameplay.toml`, and it does not touch files you edited.

**Short version:** nothing to add. Restart, and read the log for lines that start with `resource_`. The new parts are tested with
stand-in players, not yet in the game.

### What is different on your server

| What | Before | Now |
|---|---|---|
| A connection that sends nothing | Stayed open | The server closes it after 30 seconds. Players who are signing in or playing are not affected |
| `mode = "heroes"` | One game showed up to 32 people and 32 cars of the server's street | 16 and 16, which is much lighter on a player's PC. Set `viewer_peds` and `viewer_cars` under `[population]` for other numbers |
| `mode = "heroes"` | Four powers | Six more are allowed, and the new hero Dr Doom has them ([Superpowers](powers.md#bolt-ward-cage-gate-storm-banish)). To leave them out, write your own `allow` list under `[powers]` |
| Players who lost their connection | Another try could be refused as a second sign-in | They come back in |
| Character names | Latin letters | Every alphabet, one at a time. `character_names = "latin"` under `[gameplay]` keeps it as it was |
| Unknown lines under `[network]` in `gameplay.toml` | Were ignored without a word | Are named in the log |
| The server window on Windows | Showed other alphabets as signs nobody can read | Shows them |

### New settings, all off until you use them

| Setting | What it does |
|---|---|
| `[client.world] vehicle_keys = false` | Street cars open without a key and start ([Server modes](server-modes.md#client-options-client)) |
| `[client.hud] hide = ["status"]` | Hides SixM's panel at the bottom left |
| `[client.command_keys]` | A key runs one of your player commands |
| `[population] keep_out` | Places without people and cars |
| `[population] drivers` | Cars with a driver that follow a script's orders ([guide](npc-drivers.md)) |
| `[network] upnp = true` | Asks your home router to open the server's port ([guide](../hosting/upnp.md)) |
| `[resource_config."roleplay.jobs"] salaries_from_account = true` | Salaries come from the job's account |

`roleplay.work` (police, paramedics, mechanics, taxi) and `roleplay.radio` are new for roleplay servers and start only when you ask for them:
[Work for the jobs](roleplay.md#work-for-the-jobs-0249).

### For people who write scripts

New: [weapons, handcuffs, hands up and the engine](weapons-and-control.md), [radio channels and calls](voice-channels.md),
[people who drive](npc-drivers.md), six powers, `msix.players.identity` and `msix.characters.check_name`. A server page without a free key gets
**End** or **Delete**, and `online.page.open` works on joining. Coloured areas on the map: `kind = "area_red"` (also `area_yellow`,
`area_green`, `area_blue`) with a `radius` in `online.blips`.

Old scripts keep working. No function was removed.

### Players with an older launcher

They can still join a 0.2.49 server. They do not have the new parts. Want only players who have them? Write `min_client_version = "0.2.49"`
under `[gameplay]`. Do not write `"0.2.48"` on a 0.2.48 server: that version refuses everybody then.

### Known issues

- On a roleplay server with `on_death = "downed"`, the game's own Wasted screen still shows after a fall.
- A car the game parked itself can't be seen by other players when someone drives it.
- After a long fall the character may keep a parachute pack on their back.

### How to go back to 0.2.48

As [described for 0.2.46](#how-to-go-back), with `SIXM_VERSION=0.2.48`. Take the new settings above out first: 0.2.48 does not know them and may not start with them.

## From 0.2.47 to 0.2.48

The server updates itself and SixM's resources, as before. It never changes your `gameplay.toml`, and it does not touch files you edited.

**Short version:** make a backup, decide [who gets the mod menu](#players-lose-the-mod-menu), restart, read the log for lines that start with `resource_`.

### Players lose the mod menu

This is the change your players notice first. The mod menu is the part of **F8** that spawns cars, teleports, heals, gives weapons and more. Until now every player had it. From 0.2.48 only staff have it (`admin`, `moderator` and `owner`), unless your `gameplay.toml` says something else.

Do you want it back for everyone? Add this to `sixm-data/gameplay.toml` and restart:

```toml
[menu]
mode = "everyone"
```

You already have a `[menu]` table? Then put the `mode` line into it. A table may appear only once in the file. If it already has a `mode`, nothing changes for you.

| Your `gameplay.toml` | What players have after the update |
|---|---|
| `mode = "..."` under `[menu]` | The same as before |
| No `[menu]` table and no server mode at the top | No mod menu, and no cars from F8 |
| `mode = "freeroam"` or `mode = "heroes"` at the top | They can still spawn, lock and repair their own car. The rest is for staff |
| `mode = "online"` or `mode = "roleplay"` at the top | No mod menu, and no cars from F8 |
| Only `[menu.features]`, without a `mode` | What you named there. The rest is for staff |

Only cars, and nothing else from the mod menu? That is one line:

```toml
[menu]
own_car = true
```

F8 still works for everyone. It opens the Online page: character, homes, races, voice, the player list and leaving the server. The player list, the character creator and PvP protection stay for everyone. A player on an older SixM still sees the other rows, marked **LOCKED**.

At start the log says what your players get, in a line with `menu_default`. All settings: [F8 menu policy](menu-policy.md).

### Your own copy of `vehicles.freeroam`

Players were put on the passenger side of empty cars, or thrown out of them. From 0.2.48 they go straight to the driver's seat and stay in [untested in the game]. The fix is in the new SixM, in the server and in the resource `vehicles.freeroam`.

Did you never edit that resource? Then it updates itself. Did you edit it? Then the log says `resource_outdated`. Do two things:

1. In `sixm-data/resources/vehicles.freeroam/config.toml`, set:

```toml
target_slack_m = 60.0
```

2. Type `resource update vehicles.freeroam` in the server console. It updates the files you did not edit.

### What is different on your server

| What | Before | Now |
|---|---|---|
| People on the street | Appeared out of nowhere, and a crowd grew around busy places | They are made where nobody looks, and a crowd no longer grows for hours [untested in the game] |
| Cars on the street | Appeared without tyres, or changed their look in front of you | They show when their parts and paint are on. Seen in the game |
| A busy server | Every person on the street looked at a large part of the map | They look only at what is near them, so the server has much less to do |
| `mode = "heroes"` | You had to add `hero` and `heroes` to your `allowed` list | The server adds them if the list is the one setup wrote. The log says so. `"allowed-" = ["hero"]` leaves one out |
| Hoverbike | Stood on wheels | A new model without wheels that always hovers. **X** sinks to the ground [untested] |

You do not have to add any permission this time. Coming from 0.2.46? Then the [four lines for 0.2.47](#from-0246-to-0247) are still needed.

### A line in the log about `arcade.core`

Your `gameplay.toml` has no server mode at the top? Then the log says once that this version has a new resource, `arcade.core` (`resources_new`). It is [SixM Arcade](arcade.md), which is still in development. You do not have to do anything.

### For people who write scripts

New, and in development: [`msix.arena`](arcade.md#for-people-who-write-scripts), for minigames.

Old scripts keep working. No function was removed. One thing to check: `msix.menu.get_policy` now says `false` for most features of a normal player on a server without `[menu] mode`.

### Players with an older launcher

They can still join a 0.2.48 server. They do not have the new way into empty cars, the new hoverbike and the fixes for street cars.

### Known issues

- On a roleplay server with `on_death = "downed"`, the game's own Wasted screen still shows after a fall.
- A car the game parked itself can't be seen by other players when someone drives it.

### How to go back to 0.2.47

As [described for 0.2.46](#how-to-go-back), with `SIXM_VERSION=0.2.47`. Take a `[menu]` table with `own_car` out first: 0.2.47 does not know that line and does not start with it.

## From 0.2.46 to 0.2.47

The server updates itself and SixM's resources, as before. It never changes your `gameplay.toml`, and it does not touch files you edited.

**Short version:** make a backup, [add one permission to four lines](#four-lines-under-grants), restart, read the log for lines that start with `resource_`.

### Four lines under `[grants]`

Is there a line for `online.races`, `online.street`, `online.jobs.taxi` or `online.missions` under `[grants]` in your `gameplay.toml`? Then make it look like this:

```toml
"online.races" = ["instances.read", "vehicles.read", "world.read", "sessions.read", "sixm.ui.send", "commands.register", "timers", "sixm.interact", "sixm.npcs"]
"online.street" = ["sessions.read", "instances.read", "world.read", "vehicles.read", "store", "sixm.ui.send", "commands.register", "timers", "sixm.interact", "sixm.npcs"]
"online.jobs.taxi" = ["sessions.read", "instances.read", "world.read", "vehicles.read", "store", "sixm.ui.send", "commands.register", "timers", "sixm.npcs"]
"online.missions" = ["instances.read", "vehicles.read", "world.read", "sessions.read", "store", "sixm.ui.send", "commands.register", "timers", "sixm.interact"]
```

New are `"sixm.npcs"` in the first three and `"sixm.interact"` in the last one. Without them these four stay at their old version, and the log says `resource_held`. The City page (`online.city`) then waits for the taxi job.

Already updated? Add them and restart. The server then updates the rest. You have a `mode` line and no such lines? Then there is nothing to add: the mode brings the permissions.

SixM's own lines for `online.dealer` and `online.furniture` now name `"timers"` too. You do not have to add it: every resource may use timers.

### What is different on your server

| What | Before | Now |
|---|---|---|
| Taxi | A dollar for every 24 m | A dollar for every 8 m (`per_m` in the resource's `config.toml`) |
| Taxi and courier stops | Within 15 m | Within 25 m (`stop_radius_m`) |
| Races | No limit on prize money | At most $10,000 an hour and $50,000 a day for each account, and less for the same small group again and again (`[limits.types.race]` of `online.activities`) |
| Races | Only your own car | A car taken from the street counts too |
| Missions | `/mission` or walk in | Press **E** at the start to open a lobby, get ready or leave |
| People on the street | Everyone could be asked to buy | Only after the player chose **Sell to people**, and about a third of them buy (`buyers` of `online.underworld`) |
| Map | Places showed when near | Races, missions, businesses, dealers, suppliers, pawn shops, yards, banks and homes are on the whole map |

To set another taxi price, for example:

```toml
[resource_config."online.jobs.taxi"]
per_m = 12
```

Do not leave `online.activities` behind. Version 1.5 belongs together with the new `online.missions`, `online.pool` and `online.minigolf`. If you edited one of them, the log says `resource_outdated`.

### The time limit of scripts

`script_time_per_call_ms` under `[gameplay]` now counts the time the processor works for a script, not the time on the clock. Waiting for a slow disk or for other programs hardly counts. The default is still 250.

- `time limit exceeded`: the script works too long in one go. Fix the script, or raise the number.
- `time limit exceeded (real time: ...)`: the script waited more than about 5 seconds. The disk or the machine is too slow.

Did you raise the number because of a slow disk? You can take that line out again.

### What you may want to add

- **[A superhero server](powers.md):** players fly, throw cars and use heat vision. One line in `gameplay.toml`. Off unless you switch it on.
- **[The hoverbike](hoverbike.md):** a flying bike with rockets. Off unless you switch it on.
- **Discord status.** Players' Discord profiles can show the server they play on. To keep your server off them:

```toml
[presence]
enabled = false
```

- **No Online tab on the map.** The game's own map has a new tab with the places of SixM. To hide it:

```toml
[client.hud]
hide = ["online_map"]
```

You already have a `hide` list? Add `"online_map"` to it.

### For people who write scripts

| New | What it does |
|---|---|
| [Places on the map](reach-players.md#places-on-the-map) | New kinds of icons for `online.blips`, and `as` for players with an older SixM |
| [`msix.powers.*`](../reference/msix.powers.md) | Gives a player [superpowers](powers.md) |
| [`msix.hoverbike.*`](../reference/msix.hoverbike.md) | Spawns and refills a [hoverbike](hoverbike.md) |
| `finish_all` of `online.activities` | Finishes an activity for everybody at once. It writes down first what everyone gets, then pays one player at a time |
| `s:cut(name, nth)` in tests | Ends a call at its time limit at the place you choose |

A call that runs into its time limit stops where it is, and `pcall` does not catch that. So pay one player in one call, and write down what you still owe before you pay it.

Old scripts keep working. Nothing was removed.

### Players with an older launcher

They can still join a 0.2.47 server. They have no Online tab on the map, no powers and no hoverbike rockets.

### How to go back to 0.2.46

As [described below](#how-to-go-back), with `SIXM_VERSION=0.2.46`.

## From 0.2.44 to 0.2.46

The server updates itself, as before. The new part: from 0.2.46 it also updates the SixM resources in your `resources` folder. It does not touch files you edited, and it never changes your `gameplay.toml`.

**Short version:** make a backup, [add three permissions](#first-three-permissions), restart, read the log for lines that start with `resource_`.

### First: three permissions

Is there a line for `online.property`, `online.races` or `online.street` under `[grants]` in your `gameplay.toml`? Then add `"sixm.interact"` to the end of each, best before the first start of 0.2.46:

```toml
"online.property" = ["economy.read", "economy.admin", "sessions.read", "store", "sixm.ui.send", "ui.methods", "ui.events", "commands.register", "timers", "sixm.interact"]
"online.races" = ["instances.read", "vehicles.read", "world.read", "sessions.read", "sixm.ui.send", "commands.register", "timers", "sixm.interact"]
"online.street" = ["sessions.read", "instances.read", "world.read", "vehicles.read", "store", "sixm.ui.send", "commands.register", "timers", "sixm.interact"]
```

Without it these three stay at their old version, and the log says `resource_held`. With `mode = "online"` you also get no City page: `online.city` needs the new `online.property`.

Already updated? Add the permission and restart. The server then updates them. You have a `mode` line and no such lines? Then there is nothing to add: the mode brings the permission.

### What happens by itself

| What | Your server needs |
|---|---|
| SixM's own resources get their new version, if you never edited them | Nothing |
| New SixM resources that your `mode` starts are added, with their permissions and commands | A `mode` line in `gameplay.toml` |
| `mode = "roleplay"` works as one line. The server copies the roleplay folders if you have none of them yet | Nothing |
| `restart schedule 10m` restarts the whole server and reads `gameplay.toml` again | On Windows: the server was started with `start.cmd` or `start.ps1` |

The old files of an updated resource are kept in `sixm-data/backups/resources`, the last five times.

To keep your resources as they are, add this to `gameplay.toml`:

```toml
[resources]
update_unedited = false
```

### The new lines in the log

| Line | Meaning | What you do |
|---|---|---|
| `resource_updated` | A resource has its new version | Nothing |
| `resource_added` | A new resource was put in your folder | Nothing |
| `resource_held` | The new version needs a permission you have not given. The old version still runs. For a new resource: it was not added | Do what the line says, mostly a permission under `[grants]`, and restart |
| `resources_new` | Your `gameplay.toml` has no `mode` line, so this version's new resources were not added. The line names them. It comes once per server version | Nothing, or [add the ones you want](#a-server-without-a-mode-line) |
| `resource_outdated` | You edited this resource, so it was left alone | `resource update <id>` in the console updates the files you did not edit |
| `resource_put_back` | The new version did not start. The old one is back | Read the error in the line |

More: [Updating and backups](../hosting/updating.md#the-resource-lines-in-the-log).

### What you may want to add

#### A server without a `mode` line

It gets new versions of the resources it has, but not the six new ones in the table below. To add one, copy its folder from `presets/freeroam/resources` in the server package to `sixm-data/resources`. Then add its grant and its command:

```toml
# under [grants]
"online.messages" = ["sessions.read", "store", "sixm.ui.send", "ui.methods", "ui.events", "commands.register"]
"online.texts" = ["sixm.ui.send"]
"online.jobs.courier" = ["sessions.read", "instances.read", "world.read", "vehicles.read", "store", "sixm.ui.send", "commands.register", "timers", "sixm.npcs", "sixm.interact"]
"online.business" = ["economy.read", "economy.admin", "sessions.read", "world.read", "vehicles.read", "store", "sixm.ui.send", "timers", "commands.register", "sixm.npcs", "sixm.interact"]
"online.city" = ["economy.read", "economy.transfer", "economy.admin", "sessions.read", "store", "sixm.ui.send", "ui.methods", "commands.register", "timers", "sixm.interact"]
"online.underworld" = ["economy.read", "economy.admin", "sessions.read", "instances.read", "world.read", "vehicles.read", "vitals.read", "store", "sixm.ui.send", "sixm.npcs", "sixm.wanted", "ui.methods", "ui.events", "commands.register", "timers", "sixm.interact"]
```

On a roleplay server with its own grants, add `"instances.read"` to the line of `roleplay.chat`. It stops neighbours in two flats with the same inside from hearing each other.

| Resource | What players get | Command |
|---|---|---|
| `online.messages` | [Texts with replies](reach-players.md#a-text-with-replies) from your scripts | `texts` |
| `online.texts` | SixM's words in [another language](reach-players.md#your-players-language) | |
| `online.jobs.courier` | A delivery job | `courier` |
| `online.business` | Businesses to buy, which earn while the owner plays | |
| `online.city` | A page with the bank, sending money, jobs and the goals of the day | `city` |
| `online.underworld` | Street dealing, a fence for stolen goods and stolen cars | `deal` |

They need other resources too: the courier job needs `online.activities`, the city page needs the taxi and courier jobs, `online.business`, `online.property` and `online.progression`, and street dealing needs `online.activities` and `online.robberies` (it may stay switched off). `sixm-server --check-resources` names what is missing. Street dealing also needs people on the street: [`[population]`](shared-world.md). To leave any of them out on a server with `mode = "online"`:

```toml
[resources]
"start-" = ["online.underworld"]
```

#### The people at the shops and corners

In 0.2.46 a dealer, a supplier or a shop clerk stands at most places, and players press E there. Each person needs a `[[population.sites]]` block.

- **Your `gameplay.toml` has `mode = "online"`:** the mode brings them. You have nothing to copy.
- **It has no `mode` line, or another mode, and you start `online.business` or `online.underworld`:** copy them once. Open `presets/freeroam/gameplay.toml.in` in the server package (a text file) and copy every block whose name starts with `uw_` (street dealing) or `biz_` (businesses). One looks like this:

```toml
[[population.sites]]
name = "biz_washed-ashore"
x = -213.62
y = -68.58
z = 4.21
radius_m = 80
```

**Do you have people of your own on a server with `mode = "online"`?** Then change `[[population.sites]]` to `[[population."sites+"]]`, and `[[population.sites.npcs]]` to `[[population."sites+".npcs]]`. That adds yours to the mode's. Without the plus, yours replace all of them, and nobody stands at the shops and corners. In every other mode, and without a mode, both mean the same.

Where nobody stands, the deal still works: the prompt is at the place itself. Down Time Cafe has no block because the game has its own clerk there.

To put a person on another spot, stand there in the game, facing the way they should look, and type this in the server console:

```text
script uw-spot <session> <place>
script business-spot <session> <place>
```

`players` in the console lists the sessions. The server remembers the spot; `clear` instead of the session forgets it. The answer is the same spot as a line for the resource's `config.toml`, if you want to keep it there.

#### Winter

Snow for everyone, with a few lines in `gameplay.toml`: [Winter](../hosting/configuration.md#winter).

**Already have snow on your server?** From 0.2.46 people on the street and drivers dress for it by themselves. While it snows, SixM's winter people take the place of your own `[population] models`. To keep yours, write `enabled = false` under `[population.winter]`. More: [winter clothes](../hosting/configuration.md#winter-clothes).

#### Where new players join

Until now everyone without a home joined at the marina. Give one of your spawn points `join = true` and they join there:

```toml
[[vitals.spawn_points]]
name = "spawn.city"
x = 120.0
y = -340.0
z = 12.0
heading = 90.0
join = true
```

Your list replaces the mode's list. Players come back at these points after they die too. A player with a home still joins at home.

#### Switch parts of the game off

`[client.world]` and `[client.hud]` now work in the game: no stars, no police, no story people or cars, no money on the HUD. See [Client options](server-modes.md#client-options-client).

### The keys of your pages

In 0.2.46 F8 is the SixM Menu, F11 is Noclip and F12 is First Person. The game ports use some of F5 to F10. So a page gets only F2 to F6. Ask for **F3** or **F4** in its `manifest.json`. A page that still asks for F7 to F12 gets a free key from F2 to F6.

Two pages with the same key are fine: the second one gets another free key. Players can always open every page from **F8 > Online > Server Pages**, also with a controller. So do not write "press F3" in your texts. Write where the page is in that list, or ask for the key this player has with [`msix.interact.page_key`](press-e.md#the-key-of-a-page).

### For people who write scripts

| New | What it does |
|---|---|
| [`msix.interact.show`](press-e.md), [`react`](press-e.md#make-a-person-react) | An E prompt at a person, a player or a place, and a person who answers |
| [`msix.npcs.near`](../reference/msix.npcs.md) | The people on the street close to a player |
| [`msix.npcs.street_car`](../reference/msix.npcs.md), [`take_car`](../reference/msix.npcs.md) | The street car a player drives, and taking it from them |
| [`msix.players.set_client_options`](../reference/msix.players.md) | The client options for one player, like no stars for police on duty |
| `online.messages.send` | [A text with up to three replies](reach-players.md#a-text-with-replies) |
| `online.social.play` | [An animation](reach-players.md#an-animation) |

Whole example scripts: https://sixm.win/docs/recipes/.

Old scripts keep working. Nothing was removed.

### Players with an older launcher

They can still join a 0.2.46 server. They do not see the things that need the new launcher: E prompts (the chat commands do the same), client options, SixM's words in another language, and the look of the chat.

### How to go back

1. Stop the server.
2. Set `SIXM_VERSION=0.2.44` where you set the other options ([Windows](../hosting/windows.md), [Linux](../hosting/linux.md), [Pterodactyl](../hosting/pterodactyl.md)). The next start or update fetches that version.
3. Copy the folders inside the newest folder of `sixm-data/backups/resources` back into `sixm-data/resources`.
4. Start the server.

Take the `SIXM_VERSION` line out again when you want updates.

## From 0.2.42 to 0.2.43

0.2.43 is a big update: homes for sale, a garage of cars, furniture, staff money and $100,000 of
welcome money; the game's pocket cash kept in step with SixM cash, without GTA VI's $20,000 pocket
limit; 200 health with GTA Online's contact rules between players (punches and kicks only, nobody
pushed over, car damage through the server); a starter pistol option; PvP protection; races you join on purpose with at least two
cars and a starting grid; street races and a taxi job; the F8 menu's policy for each server; weapons
and car paint everyone sees; and, off by default, the first parts of a shared world (pedestrians,
traffic, parked cars, police, NPC sites) and shared robberies. Community servers that cannot reach
the account service no longer refuse every login.

**Labels.** Implemented: tested and on. Experimental: tested offline and headless, not yet played
in game; they are marked below and on their pages.

### Updating a 0.2.42 server

Automatic. 0.2.43 has three numbers: the Linux installer's hourly timer updates it while nobody is
playing, Windows and Pterodactyl at the next start. The world (`sixm-data`: database, configuration,
resources and TLS identity) is kept and backed up first.

| Platform | Update | Once, recommended |
|---|---|---|
| [Linux installer](../hosting/linux.md) | Automatic, or `sudo sixm update` (disconnects players) | Nothing |
| [Pterodactyl](../hosting/pterodactyl.md) | **Restart** with Auto Update on, or **Reinstall** | Nothing (the 0.2.42 egg takes four-number versions) |
| [Windows](../hosting/windows.md) | Restart `start.cmd` | Nothing |
| [Docker](../hosting/docker.md) | The image is not published yet | |

**Your data folder's resources and `gameplay.toml`.** An update replaces the server program, not
`sixm-data`. A server set up from the preset keeps its 0.2.42 resources and settings until you copy
the new ones. The account-check fix, PvP protection, weapon sync, car paint, smooth movement, player states,
the contact rules and (on servers set up by mode) 200 health work at once; for the rest:

1. Back up `sixm-data/gameplay.toml` and `sixm-data/resources/`.
2. From the new server's `presets/freeroam/resources/`, copy into `sixm-data/resources/`:
   - the changed ones, replacing yours: `online.activities` (1.4.0), `online.chat` (1.4.0),
     `online.garage` (2.1.0), `online.homes` (1.6.0), `online.pool`, `online.progression` and
     `online.races`;
   - the new ones: `online.property`, `online.furniture`, `online.bank`, `online.street`,
     `online.jobs.taxi` and `online.robberies`.

   Copy back any `config.toml` edits of your own.
3. Compare `sixm-data/gameplay.toml` with the new `presets/freeroam/gameplay.toml.in` and add what
   you want: the start list, the [grants](#grants), the [player commands](#player-commands) and
   the [settings](#settings) below. The quickest way to everything is a new data folder.
4. Restart the server. `resource list` shows the new resources started; `resource info online.homes`
   shows `1.6.0`.

### Breaking changes

| What | Before | 0.2.43 | Keep the old way |
|---|---|---|---|
| **Joining a race** | Walking or driving into a start area joined its lobby; one racer could race alone | Only on purpose: `/race join <id>`, F8 > Online > Races, or stopping in a start's circle for 5 s. A race needs 2 racers, each driving their own car in a vehicle race; a lone or shared-car racer is taken out at the countdown | `min_racers` and `separate_cars` in `[resource_config."online.races"]` (below 2 only with a test resource); `[auto_join] enabled = false` turns the circle off. `start_join` is gone |
| **The game's pocket cash** (`online` mode and preset) | The game's own wallet; the HUD panel showed server cash | `[economy] game_wallet = "sync"`: the pocket shows the character's SixM cash, and the game's own spends (a repair, a shop, an NPC) are charged to it. Experimental | `[economy] game_wallet = "off"` in `gameplay.toml` |
| **PvP protection** | Not there | On wherever `[combat]` is on (`pvp_protection = true` by default): each player may switch it on in F8 | `[combat] pvp_protection = false` |
| **Account check on community servers** | A server that could not reach the account service refused every SixM login | It admits a login on its verified join token (signature, this server's key, expiry, one use) and logs `login_unchecked` | `[auth] online_status_unavailable = "refuse"` |
| **`[population]` models** | (new) | `[population] enabled = true` needs `[population] models` (or `[online] ambient_ped_models`); without either the server stops with the reason | Leave `[population]` off |
| **`online.activities` grant** | | 1.4.0 needs `store` (it keeps the escrow decisions of bets and rides) | Add `"store"` to its grant |
| **Health and damage** | 100 health; a punch 10, a firearm hit 20, regen 2 a second | `[vitals] max_health = 200` in every built-in mode and the preset; a punch 20 (ten from full), a firearm hit 25 (eight), `victim_damage_per_second` 200, regen 4, snack 50, medkit 200 | `[vitals] max_health = 100` and the old `[combat]` numbers in `gameplay.toml`. A `gameplay.toml` that already sets its own `[combat]` damage keeps it: change it with `max_health`, or a fist fight takes twenty punches |
| **Contact between players** | The game's full melee on players; bumping knocked players over | Only punches and kicks between players; nobody is knocked over by running, jumping or a punch (`[combat] players_takedowns = false`, `players_push = false`). NPCs keep the full melee | `players_takedowns = true`, `players_push = true` |
| **Car damage between players** | Each game's own | Through the server, as any other hit (`[combat] vehicle_hits = true`) | `vehicle_hits = false` |
| **Robbery pay** (`online.robberies`, off by default) | A daily cap per account | No daily limit: the take is exactly what the game's pickups give, each place has a cooldown for everyone (10 min stores, 30 jewellery, 40 banks) and each account `player_cooldown_s` (5 min); `max_take` per kind is an anti-cheat ceiling. Stars are the game's own | `wanted_level` per kind makes the server raise stars too |

### Players

Players need the 0.2.43 launcher for the shared world, weapon and paint sync, PvP protection, the
races menu and start circles, the homes and furniture pages and the wallet sync. Older clients still
join and play: they keep their own pedestrians and traffic, see others' weapons holstered and cars in
their own paint, move at the old 10 Hz, get no starter weapons, and miss the new menus.

Every new feature is negotiated at login as a capability bit, so there is no protocol break: a
0.2.43 server never sends a 0.2.42 client what it did not ask for, and a 0.2.43 client never sends
a 0.2.42 server what it did not grant. The bits, for tool authors: 8192 player samples, 16384 pose
batches, 1048576 per-viewer rates (smooth movement; `--smooth-sync 0` grants none), 32768 car paint,
131072 weapons, 262144 pedestrians, 524288 traffic and parked cars, 2097152 spawn spots, `1<<22`
player states, `1<<23` the server's police, `1<<44` starter weapons. `min_client_version = "0.2.43"` (or
`--min-client-version 0.2.43`) refuses them with "Update required" once the launcher is out.

### Grants

| Resource | Grant | For |
|---|---|---|
| `online.activities` | add `store` | Bets' and rides' escrow decisions |
| `online.property` | `economy.read`, `economy.admin`, `sessions.read`, `store`, `sixm.ui.send`, `ui.methods`, `ui.events`, `commands.register`, `timers` | Homes for sale |
| `online.furniture` | `economy.read`, `economy.admin`, `sessions.read`, `store`, `sixm.ui.send`, `ui.methods`, `ui.events`, `commands.register` | Furniture |
| `online.bank` | `economy.read`, `economy.admin`, `sessions.read`, `sixm.players.status`, `sixm.players.permissions`, `store`, `sixm.ui.send`, `commands.register`, `ui.methods` | Staff money |
| `online.street`, `online.jobs.taxi` | `sessions.read`, `instances.read`, `world.read`, `vehicles.read`, `store`, `sixm.ui.send`, `commands.register`, `timers` | Street races, the taxi job |
| `online.robberies` | `economy.read`, `economy.admin`, `sessions.read`, `instances.read`, `world.read`, `vehicles.read`, `store`, `sixm.ui.send`, `commands.register`, `timers`, `sixm.npcs`, `sixm.wanted`, `sixm.players.status`, `sixm.cash.claim`, `sixm.players.wallet` | Shared robberies (off in its config). `sixm.cash.claim` routes a crew member's pickups to the robbery, `sixm.players.wallet` keeps an ATM withdrawal inside out of the take |

New permissions for your own resources: `sixm.menu.read`, `sixm.menu.manage`, `sixm.players.wallet`,
`sixm.wanted`, `sixm.cash.claim`, `sixm.npcs` ([permissions](../reference/permissions.md)). On an official realm,
`online.progression`'s `currency_resources` must list every resource that holds `economy.admin`
(its 0.2.43 config lists `online.property`, `online.furniture`, `online.bank` and
`online.robberies`); `grant_sources` adds `online.robberies`.

### Settings

| Where | What changed |
|---|---|
| `[economy]` | New: `game_wallet` (`off`, `read`, `mirror`, `sync`; `sync` in the `online` mode and preset), `game_wallet_cap` (20000, up to 1000000000; above 20000 the game's own $20,000 pocket limit is raised; 1000000000 in the `online` mode and preset), `game_bank` (`off`, `read`). [The game's wallet](game-wallet.md) |
| `[vitals]` | New: `max_health` (100; 200 in every built-in mode and the preset) |
| `[spawn]` | New: `starter_weapons`, weapons every player gets on joining and after losing them (none by default; the Online preset gives a suppressed pistol with 120 rounds). [Configuration](../hosting/configuration.md#spawn-sixm-0243) |
| `[menu]`, `[menu.features]` | New: who may open the F8 menu and which features work. Absent: everyone, everything. [Menu policy](menu-policy.md) |
| `[combat]` | New: `pvp_protection` (true), `pvp_protection_default` (false), `pvp_protection_cooldown_s` (30), `pvp_protection_combat_s` (15); `weapon_checks` (`log`), `aim_cone_deg` (45); `players_takedowns` (false), `players_push` (false); `vehicle_hits` (true), `vehicle_reach_m` (12), `vehicle_min_speed_mps` (2). Changed in the modes and preset: `firearm_damage` 25, `melee_damage` 20, `victim_damage_per_second` 200, `regen_per_tick` 4, snack 50, medkit 200. [Configuration](../hosting/configuration.md#health-damage-and-contact-between-players-0243) |
| `[weapons]` | New: `enabled` (true), `allowed` (`"any"`), `deny`, `max_shots_per_second` (20), `[weapons.pellets]`. Experimental. [Shared world](shared-world.md#weapons) |
| `[population]`, `[population.police]`, `[[population.sites]]` | New, off: shared pedestrians, traffic and parked cars, police, NPC sites. Experimental. [Shared world](shared-world.md) |
| `[world] open_places` | New: every player's game opens the same places (shops, apartments, offices) while on your server. `true` in the Online preset, `false` by default |
| `[auth] online_status_unavailable` | New: `admit` (community default) or `refuse` (the official realm's) when the account service cannot be reached |
| `[presence]` | New: `enabled = false` keeps your server off players' Discord status (on by default) |
| `online.races` | `start_join` is gone; new `start_hint`, `min_racers` (2), `separate_cars` (true), `grid_lead_s` (5), `start_timeout_s` (45), `lobby_ms` 30000, `[auto_join]` (`enabled`, `radius_m` 10, `leave_m` 15, `stop_mps` 2, `hold_s` 5), `[idle]` (`idle_s` 90). Every race's `min_players` is 2 |
| `online.activities` | New: `max_stake`, `stake_resources`, `[limits] created_daily`, `received_daily` (0 = off) |
| `online.robberies` | New, `enabled = false`: one line turns it on, places are learned from the game and their kind from the game's interiors. Per kind `max_take`, `cooldown_s`, `rp`; `player_cooldown_s` (300); no daily cap. Experimental |
| `online.bank` | New: `welcome_cash` (100000) once per `welcome_round` (`"0.2.43"`) for every character; staff money (`staff_roles`, `permission`, `max_amount`) |
| `online.pool` | `unsurveyed_doors` is `false` by default: only surveyed pool hall doors, no blip for a table nobody can reach |
| `online.property`, `online.garage`, `online.bank`, `online.furniture` | New and changed keys: [Homes, garages and money](property.md#config) |

### Player commands

New in the `online` mode: `homes`, `furnish`, `money-give`, `money-take`, `money`, `pv-list`,
`pv-select`, `streetrace`, `taxi`, `rob`, `rob-site` (the game's robbery report). Add them to your own
`[player_commands] allowed` list if you keep one. `race` has new subcommands (`ui-list`, `ui-join`,
`ui-leave`, `ui-route`) for the F8 Races menu.

### Hosting

- **The doctor checks the account service.** `sixm doctor` (Linux), `doctor.ps1` / `doctor.cmd`
  (Windows) and `doctor.sh` test HTTPS to `auth.sixm.win` from the server's machine and read the
  running server's `sixm-data/state/account-status.json`. Players see why a login was refused
  (`SIXM-AUTH-1006`, `SIXM-AUTH-1007`) instead of "The server refused the account login"
  ([troubleshooting](../hosting/troubleshooting.md#players-cannot-join)).
- Nothing changes in the installer or the egg.

### For resource developers

- **New Lua functions** (all in the SDK and the [reference](../reference/README.md)):
  `msix.menu.get_policy`, `msix.menu.set_policy` ([Menu policy](menu-policy.md)),
  `msix.players.game_wallet` ([The game's wallet](game-wallet.md)), `msix.combat.raise_wanted`,
  `msix.combat.claim_cash` (a player's game-wallet rises go to your resource as `sixm.wallet.rise`
  with outcome `claimed`, never NPC loot: a robbery's take), and,
  experimental, `msix.npcs.sites`, `list`, `set_state`, `spawn`, `remove` ([Shared world](shared-world.md#npc-sites)).
- **New events:** `sixm.menu.blocked {session, character_id?, feature, method, source}`,
  `sixm.wallet.rise {session, character_id, rise, outcome}`; from `online.robberies`:
  `online.robbery.started`, `online.robbery.ended`; from `online.homes`: `online.home.moved`,
  `online.home.entered`, `online.home.left`; `online.garage.parked`.
- **New page methods:** `online.freeroam.pvp_protection {enabled}`; `online.races.list`, `join`,
  `leave`, `route`; `online.property.*`, `online.furniture.*`, `online.garage.list`, `select`.
- **`online.activities` 1.4.0:** escrow exports (`stake`, `settle_pot`, `settle_split`, `refund`,
  `forfeit_stake`) for `stake_resources` only, and daily limits per account. A type resource that
  pays rewards keeps working unchanged.
- **`online.homes` 1.6.0:** ownership exports for `property_resources` (`catalogue`, `holdings`,
  `grant`, `revoke`, `pin`, `route`, `settings`, `enter_from_garage`) and `room_of` for
  `furniture_resources`. `home_of` is unchanged.
- **Races:** a resource or test that started a race with one player needs two now, in separate cars.
- **Health:** a character's `health` is bounded by `[vitals] max_health` (200 in every built-in
  mode), not 100. Read it instead of assuming 100.
- **To the player's game:** `player.struck {kind, entity}` after an accepted punch (the victim's
  game flinches), `player.starter_weapons {serial, reason, weapons}`, and `player.combat` carries
  `players_takedowns` and `players_push`.
- **Money in the game's wallet:** with `game_wallet = "sync"` a cash change you make with
  `msix.economy` shows in the game's pocket by itself. Never pay out from `msix.players.game_wallet`
  or `sixm.wallet.rise`: the player's game reports them.
- **Test kit:** `s:menu{...}`, `s:menu_policy(session)`, `s:menu_set(session, t)` and
  `s:player{roles, game_wallet}`. Stub `msix.npcs.*` and `msix.combat.raise_wanted` with `s:stub`.
- **Chat:** `online.chat` and `roleplay.chat` cut long messages by characters, never inside one
  (Japanese, Russian or Arabic lines keep their last character).
- **Frameworks:** the new [Frameworks](frameworks.md) guide maps ESX and QBCore to SixM, and the
  [resource template](https://github.com/PlaySixM/resource-template) has a framework skeleton.

### Log lines

| `event` | Says |
|---|---|
| `account_check` | Whether the account service answers (`ok`, `detail`) |
| `login_refused`, `login_unchecked` | A login refused at the account check, with the reason; a login admitted on its join token while the service could not be reached |
| `pvp_protection` | A player's PvP protection changed (`why`: `player` or `menu-policy`) |
| `menu_override` | A resource changed a player's F8 menu policy |
| `game_wallet_spend` | The game's own spend charged to a character (`spent`, `charged_cents`, `short`) |
| `weapon_check`, `weapon_denied`, `weapon_fire_rate` | Weapon sync's hit check (logged only), a denied weapon, shots over the limit |
| `robbery take:` (an `online.robberies` log line, not an event) | Each pickup counted into a robbery's take, or why not |

## From 0.2.41 to 0.2.42

0.2.42 brings cash from NPCs, a pool prompt with auto-start and pool hall doors, apartments in the
current game build's own safehouses, six races with a start gate and grid (vehicle races on), and
smoother players at speed. It also contains every 0.2.41 hotfix (0.2.41.1 to 0.2.41.7, below).

### Updating a 0.2.41 server

Automatic. 0.2.42 has three numbers, which a 0.2.41 server reads: the Linux installer's hourly timer
updates it while nobody is playing, Windows and Pterodactyl at the next start. The world
(`sixm-data`: database, configuration, resources and TLS identity) is kept and backed up first, so
players join with the same address and key.

| Platform | Update | Once, recommended |
|---|---|---|
| [Linux installer](../hosting/linux.md) | Automatic, or `sudo sixm update` (disconnects players) | Nothing |
| [Pterodactyl](../hosting/pterodactyl.md) | **Restart** with Auto Update on, or **Reinstall** | Import the new [egg](../hosting/egg-sixm.json) over the old one: hotfix versions after 0.2.42 (`0.2.42.1`) have a fourth number, which an older egg's installer refuses |
| [Windows](../hosting/windows.md) | Restart `start.cmd` | Nothing |
| [Docker](../hosting/docker.md) | The image is not published yet | |

**Your data folder's resources.** An update replaces the server program, not `sixm-data`. A server
set up from the preset runs the resources copied into `sixm-data/resources` at setup, so it keeps
the 0.2.41 versions until you copy the new ones. NPC loot and the smoother movement work at once;
for the rest:

1. Back up `sixm-data/gameplay.toml` and the four folders below.
2. Replace `online.activities`, `online.homes`, `online.pool` and `online.races` in
   `sixm-data/resources/` with the folders of the same name from the new server's
   `presets/freeroam/resources/`. Copy back any `config.toml` edits of your own.
3. In `sixm-data/gameplay.toml` add `"store"` to the `"online.homes"` grant, and set
   `vehicles_enabled = true` under `[resource_config."online.races"]` for vehicle races.
4. Restart the server. `resource info online.homes` shows `1.4.0` and `store` granted.

The new creator (more people, clothing pieces and tattoos) needs the new `online.creator`, its
`config.toml`, the appearance catalogue file next to `gameplay.toml` and the creator model list in
`gameplay.toml` together: a new data folder has them. A new install gets everything.

### Players

Players need the 0.2.42 launcher for the pool prompt, the race start gate and grid, NPC loot and the
server's cash on the HUD. Older clients still join and play: they miss those, are never credited for
loot, and keep the old 10 m/s movement bound. `min_client_version = "0.2.42"` (or
`--min-client-version 0.2.42`) refuses them with "Update required" once the launcher is out. A
0.2.42 client on a 0.2.41 server sees the 0.2.41 features.

### Grants

| Resource | Add | For |
|---|---|---|
| `online.homes` | `store` | Points a surveyor records with `/home survey` are kept across restarts. Without it they last until the next restart |

### Settings

| Where | What changed |
|---|---|
| `gameplay.toml [combat.loot]` | New: cash a player picks up from an NPC they killed becomes SixM cash, within `max_per_pickup` (2000), `max_per_hour` (10000) and `max_per_day` (50000). On with these defaults wherever `[combat]` is on, even without the table, so an updated server credits loot at once; `[combat.loot] enabled = false` turns it off. See [configuration](../hosting/configuration.md#combatloot-cash-from-npcs-0242) |
| `--join-wait-ms <1000-600000>` | New, default 120000: a client that joined may stay silent this long before its first message (a slow game start no longer drops the player). Connections that never say hello still close after 5 s |
| `--fast-motion-mps <10-60>` | New, default 60: a 0.2.42 player the game moves faster than 10 m/s (a car the server did not spawn, a long fall) is followed smoothly instead of jumping every 3 s. `10` keeps the old bound |
| `online.races` `vehicles_enabled` | `true` in the `online` mode and the preset (was `false`). A `gameplay.toml` with `[resource_config."online.races"] vehicles_enabled = false` keeps only the foot race |
| `online.races` `start_grid` | New, `true`: racers near the start are placed on a grid behind the start line at the countdown |
| `online.races` races | Six races built from positions driven in game, each run with the flow of traffic: `marina-dash` (foot), `marina-loop`, `north-sprint`, `west-straight`, `marina-northside`, `southern-highway`. Per race `start.heading` and `description` are new |
| `online.pool` | New: `auto_start`, `auto_start_radius_m`, `auto_start_countdown_s`, `auto_start_cooldown_s`, `auto_start_max_speed_mps`; `doors`, `door_radius_m`, `unsurveyed_doors`, `door_label` and per table `entrance`, `inside`, `interior`, `door_surveyed`; `surveyors` |
| `online.homes` `[[interiors]]` | Replaced (`online.homes` 1.4.0): the insides are now the game's own safehouses (`y-hotel-suite`, `vc-heights-apartment`, `starlet-motel-room`, `key-lento-house` and others). The Y Hotel suite is measured, so Rico Huxley and Banner can be entered; the other insides wait for `/home survey` (their apartments offer the street door until then). `hotel-room` and `sky-flat` are gone. An interior may give its game name hash as `hash` instead of `name`, and `source` / `entrance_source` say where a point came from |

### Player commands

| Command | Who | Does |
|---|---|---|
| `pool no` | Everyone | No to the auto-start countdown, and no auto-start for `auto_start_cooldown_s` |
| `pool survey [<table> entrance\|inside\|clear\|go]` | `online.pool` surveyors | Where you stand against the nearest table and its door; record its entrance or inside where you stand (kept in the store); forget them; go in through its door |
| `home survey [list \| <id> entrance\|inside\|wardrobe\|parking\|clear\|go]` | `online.homes` surveyors | Where you stand; the status of every apartment and interior; record a point where you stand (at once for everyone, kept in the store); forget; go into an interior |

Both are subcommands of `pool` and `home`, which the `online` mode already allows. `home-measure`,
`home-try` and `home-check` remain.

### Console

- `pool-table doors` lists the pool hall doors; `pool-table door <id> entrance|inside <session>`
  records one where that player stands, `pool-table door <id> clear` forgets it.
- `home-survey list | <id> entrance|inside|wardrobe|parking <session> | <id> clear` does what
  `/home survey` does, for operators.

### For resource developers

- **`online.activities` 1.3.0** has the export `activity_of(character_id)`: the instance id of the
  activity the character is in, or `nil`. A type resource asks it before it offers its own activity
  (`online.pool`'s auto-start never pairs a player who is in a race or mission). Like the other
  exports it answers resources listed in `type_resources` only. The SDK's `lua/sixm_online.lua`
  annotates the SixM Online exports.
- **Events to the game** (from the online resources, for page and client authors):
  `online.pool.near {table, name, state, waiting?, auto?}` to every player near a known table;
  `online.pool_door` with the nearest pool hall door; `online.race.grid {race_id, slot, x, y, z,
  heading}` at the first countdown; `online.race.lobby` also carries `start`, `start_aim`, `first`,
  `description` and `length_m`; `online.race.checkpoint` carries `from` and `finish`. The page
  method `online.pool.decline` is the F8 "Not Now".
- **NPC loot** is credited by the server itself, as an economy grant with the actor
  `server:npc-loot` and the reason "cash picked up from an NPC", so it shows in the character's
  ledger like any other grant. Resources need no change. `player.combat` tells the game `loot: true`
  where it is on.
- The player count a status query and the launcher show includes players who are dead or
  respawning (0.2.41 counted them out for a moment).

### Log lines

| `event` | Says |
|---|---|
| `npc_loot` | A wallet rise and what the server did with it (`outcome`: `credited`, `partly`, `capped`, `too-large`, `no-kill`, `no-kill-data`, `from-zero`, `duplicate`, `totals-unknown`, `refused`) |
| `npc_loot_reset` | A new wallet baseline (`why`) |

The start-up log has one `homes:` line per apartment: its door, its inside, and whether it is
`OFFERED`.

## The 0.2.41 hotfixes in 0.2.42 (0.2.41.1 to 0.2.41.7)

These fixes reached the official SixM Online server as 0.2.41.1 to 0.2.41.7 hotfixes. A community
server gets them with 0.2.42. Grants are unchanged.

### Settings

| Where | What changed |
|---|---|
| `gameplay.toml [gameplay] min_client_version`, `--min-client-version` | New: the oldest SixM release that may join, e.g. `"0.2.41.7"`. Older clients, and 0.2.41 and earlier (they name no release), are refused with "Update required ... Restart SixM to update."; the launcher shows it before starting the game. Off by default |
| `--snapshot-hz <10-120>` | New: how often the 16 nearest players and the vehicles within 150 m of each player are sent, default the simulation rate (20). Everything else in view stays at 10 Hz. `10` restores the 0.2.41 behaviour |
| Vehicle catalogue `metadata.air` | New: `"metadata": {"air": true}` streams a model as an aircraft (within `[vehicles] air_stream_radius_m`, sent every tick it moves) whatever its `category`. The package's catalogue sets it on `lazer` |
| Vehicle catalogue `max_speed_mps` | No longer refuses a driver. See Vehicles below |
| `vehicles.freeroam` `target_slack_m` | New, 20: extra reach for `getin` when the game names the car the player already sits in |
| `online.homes` `[[interiors]]` | New (`online.homes` 1.3.0): a catalogue of apartment insides that an apartment names with `interior = "<id>"` (its own `[homes.interior]` still works). Its candidates were replaced in 0.2.42 (above) |
| Character creator | `ag_beu_player01_m_00`, `ag_beu_player03_m_00` and `ag_beu_player02_f_00` are no longer offered (they cannot run). A character saved with one of them is asked to make a new look |

### Player commands

The `online` mode also allows `home-try` and `home-check` (`online.homes` surveyor tools; they check
`surveyors` themselves). Add them to your own `[player_commands] allowed` list if you keep one.

### Console

- `restart notice <minutes, or 90s> [reason]` tells every player the server restarts: now, 1 minute
  and 10 seconds before, and at zero. It restarts nothing; you restart the server at zero (`sudo sixm
  restart --in 5` does both). `restart notice cancel|status`, `restart reason <text>`.
- When the server stops, every connected player is told why (the notice, the reason, or "The server
  is restarting. Reconnect in a minute.").
- A server without a console reads commands from `operator-commands.txt` in the data folder, one per
  line, within a second, and deletes it ([configuration](../hosting/configuration.md#console-commands)).
- `sixm announce`, `sixm restart --in N [--reason ...]` and `sixm update --in N` on the Linux installer.

### Vehicles

- **No speed refusals.** A driver's samples are never refused for speed, in the open world or in a
  race or mission. A jump no driving explains (a teleport, a respawn, a stall) moves the car there
  as a relocation instead of freezing it. The 0.2.41 rule that refused a car's jump of more than
  300 m in a race or mission is gone: a race resource that relied on it must check positions itself.
- **Smoother at speed.** A vehicle over 30 m/s goes out every tick it moved, and the players riding a
  vehicle you see stay in your view at any distance.
- **Cars outlive their spawner.** `msix.vehicles.spawn_driven{..., bound = false}` keeps a car when
  its character stops playing (another player may drive on); it still goes once it stood empty for
  `idle_despawn_s`. `vehicles.freeroam` uses it: a car another player drives off with is marked
  `metadata.taken_by` and is no longer its spawner's, so their next `spawncar` or `dv` leaves it.
  `online.freeroam`'s `lock-car`, `unlock-car` and `repair-car` act only on your own car.
- **Clearer answers.** The `spawncar` cooldown says how many seconds are left; `getin` naming a car
  that moved off says how far it is.
- **Planes and helicopters** can be spawned from F8 > Vehicle Spawner (0.2.41.7 launcher).

### Players

A player whose game puts them more than 30 m from where the server has them (a teleport, F8 Teleport
to Player, an apartment door) is moved there by the server, so others see them at the destination
and they see the players there. It needs a 0.2.41.4 or newer client; it is refused while the player
is dead or seated in a server vehicle, for a gap under 20 m, or within 3 s of the last one.

### Log lines

| `event` | Says |
|---|---|
| `player_relocated` | The server moved a player where their game put them (`jump_m`, `instance`) |
| `player_relocation_refused` | It did not (`reason`) |
| `vehicle_relocated` | A car was moved where its driver's game had it (`jump_m`, `by` = `client` or `server`, `activity` = in a race or mission, `refused`) |
| `vehicle_spawned`, `vehicle_despawned` | Every spawn and despawn (`vehicle_id`, `model`, `reason`, position) |
| `net_stats` | After each `server_stats`: snapshot rate, messages, bytes and socket writes per second, status queries per second, `tick_late_max_ms`, `loop_max_ms` |

## From 0.2.40 to 0.2.41

### Grants

The built-in modes and the online preset grant more to three resources. A `gameplay.toml` with its
own `[grants]` for them must add these, or the new features answer that they cannot:

| Resource | Add | For |
|---|---|---|
| `online.chat` | `world.read`, `instances.read`, `vehicles.read`, `sixm.players.spectate`, `timers`, `characters.data` | The [player actions](sixm-online.md#player-actions-onlinechat): waypoint at any distance, nearest player, teleport, spectate, Block Teleports |
| `online.social` | `instances.read` | The other players of your session on your map (never players of another session) |
| `online.homes` | `ui.methods`, `instances.read`, `instances.manage` | The apartment's inside, guests and the doorbell (F8 methods and the owner's private instance) |

`online.chat`'s grant in full:

```toml
[grants]
"online.chat" = ["sessions.read", "sixm.ui.send", "sixm.players.status", "commands.register", "world.read", "instances.read",
                 "vehicles.read", "sixm.players.spectate", "timers", "characters.data"]
```

### Player commands

The `online` mode allows `home-inside`, `home-invite`, `home-knock`, `home-letin`, `home-leave`,
`home-kick` and `home-measure` (`online.homes`). Add them to your own `[player_commands] allowed`
list if you keep one. The player actions are F8 methods and need no entry there.

### Settings

| Where | What changed |
|---|---|
| `[combat] respawn_home_first` | New, `false` by default and `true` in the `online` mode and preset: a dead character comes back at its home's door (not in a race or mission). Needs `respawn_at_home` on |
| `[combat] rewind_ms` | New, 500: hits are judged against where the victim was up to this long ago (lag compensation; 0 turns it off) |
| `online.homes` `home_spawn_default` | New, `true`: characters start at their apartment's door unless their player turned Start at Home off. A choice made before 0.2.41 is kept |
| `online.chat` `locate_players`, `teleport_to_players`, `spectate_players` | New, `true`; the `roleplay` mode sets all three to `false`. A roleplay-style mode of your own should do the same |
| `online.races` and `online.missions` `[abandon]` | New, on: a player far from the route is warned and then leaves ([Leaving the route](sixm-online.md#leaving-the-route-abandon)) |
| `online.social` `player_blips` | New, on: the other players of your session on the map |
| Vehicle catalogue `seats` | Not new, now documented: the capacity, driver included, 1 to 16 ([Vehicle seats](api-reference.md#vehicle-seats)) |

### For resource developers

- **`msix.players.spectate{session, target?}`** (permission `sixm.players.spectate`): what one
  player's game streams follows another player of the same instance. See the
  [scripting reference](../reference/msix.players.md).
- **`online.players.list`** rows carry each player's `session` (what the player actions name) and
  `blocked`; the `online.chat` page event carries `earlier` for the recent lines a joining player is
  sent.
- **`sixm-server --new-resource <id> --ui`** writes `ui/<page>/api.json` and `[client] ui` in
  `resource.toml`, so the generated page is sent to players and can call its method as generated.
- **Events the game understands:** `online.player.waypoint`, `online.player.teleport` and
  `online.player.spectate` ([Player actions](sixm-online.md#player-actions-onlinechat)). Every SixM
  map blip shows a name on hover, taken from its `kind`.
- **Vehicles:** players ride together as passengers in every game that shows the car. A driver's
  game puts its car back in step after the server refused its samples, and a driver whose game
  stops sending them loses the seat after 15 s (60 s while the car may still be loading). In a race
  or mission the server refuses a car's jump of more than 300 m.

### For players (the 0.2.41 launcher)

- **Chat:** Y shows the chat history (the last 100 lines and your last 30 messages, Up recalls
  them); Page Up and Page Down scroll it; a new player sees the last 20 lobby lines; long lines and
  notifications wrap. The chat is logged on your PC under `%LOCALAPPDATA%\SixM\logs`
  (`chat-YYYY-MM-DD.log`, the newest 14 days).
- **Map:** other players of your session are on the map; every SixM blip has a name on hover; the
  legend has a Free Roam section.
- **Compatibility hosts:** a build of a supported compatibility host that SixM has not tested yet
  is allowed with a warning, and Prepare works from the host's installed folder: the launcher asks
  for the release ZIP only when a file cannot be found or checked, and names the file.
