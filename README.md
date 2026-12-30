# SixM documentation

SixM is a multiplayer platform in public alpha. Players join servers with the Windows launcher.
Communities host the dedicated server on Linux, Windows or a game panel. Script developers write
server **resources** in Lua, the way FiveM servers run resources. These pages describe
**SixM 0.2.49**; pages say where an older server differs, and
[Upgrading to 0.2.49](developers/upgrading.md) lists what changed since 0.2.48 and in the versions before.
Parts marked **Experimental** pass their tests but have not been played in game yet; **Planned**
parts are designed, not built.

## Getting started

| I want to | Start here |
|---|---|
| Play on a SixM server | [Getting started for players](getting-started/players.md) |
| Host a server for my community | [Getting started for server hosts](getting-started/server-hosts.md) |
| Write Lua resources | [Quickstart: a resource on a local server in five minutes](developers/quickstart.md), then [Getting started for script developers](getting-started/script-developers.md) |
| Use Claude Code, Cursor, Copilot or Codex | [Using a coding agent](developers/coding-agents.md) and [llms-full.txt](llms-full.txt), the whole API in one file |
| Bring my FiveM experience or scripts | [Coming from FiveM](developers/from-fivem.md) |
| Find an ESX or QBCore, or build my own framework | [Frameworks: ESX, QBCore and SixM](developers/frameworks.md) |
| Contribute to these docs, the SDK or the examples | [Contributing](CONTRIBUTING.md) (and the [CLA](CLA.md)) |

## Server manual

For people who run a server. Start with the [server manual's overview](hosting/README.md).

- **Install:** [Linux in one line](hosting/linux.md) · [Windows](hosting/windows.md) ·
  [Pterodactyl](hosting/pterodactyl.md) · [Docker](hosting/docker.md) (image not published yet)
- **Configure:** [configuration reference](hosting/configuration.md) ·
  [server modes](developers/server-modes.md) (freeroam, SixM Online, roleplay)
- **Get listed:** [register on sixm.win](hosting/registration.md) so the launcher's server list shows your server
- **Run it:** [operators and roles](hosting/operators.md) · [in-game commands](hosting/ingame-commands.md) ·
  [updating and backups](hosting/updating.md) · [troubleshooting](hosting/troubleshooting.md)

## Scripting manual

For people who write resources. Start with the [scripting manual's overview](developers/README.md).

- **First steps:** [quickstart](developers/quickstart.md) · [create your first resource](developers/first-resource.md) ·
  [a server to develop on](developers/host-your-server.md)
- **Concepts:** [resources and resource.toml](developers/resources.md) · [events](developers/events.md) ·
  [exports](developers/exports.md) · [commands and permissions](developers/commands-and-permissions.md) ·
  [the store](developers/store.md) · [timers](developers/timers.md) ·
  [outbound HTTP to your own backend](developers/http.md)
- **Pages:** [UI pages that talk to your resource](developers/ui-pages.md) ·
  [server-sent pages](developers/client-content.md)
- **Players:** [press E](developers/press-e.md) · [texts, animations, routes and places on the map](developers/reach-players.md)
- **Whole servers:** [server modes](developers/server-modes.md) · [superhero server](developers/powers.md) · [hoverbike](developers/hoverbike.md) · [arcade](developers/arcade.md) · [the roleplay base](developers/roleplay.md) ·
  [SixM Online for resource developers](developers/sixm-online.md)
- **Workflow:** [testing with --test-resource](developers/testing.md) · [hot reload](developers/hot-reload.md) ·
  [package and share](developers/packaging.md) · [example resources](developers/examples.md)
- **Know the limits:** [performance and limits](developers/performance.md)
- **Coding agents:** [using a coding agent](developers/coding-agents.md) · [llms.txt](llms.txt) ·
  [llms-full.txt](llms-full.txt)

## Scripting reference

- [Every `msix.*` namespace](reference/README.md): signatures, permissions, errors and an example,
  one page per namespace, generated from the [SDK](https://github.com/PlaySixM/sdk)
- [Server events](reference/events.md) · [permissions](reference/permissions.md) ·
  [server page methods](reference/ui-methods.md) · [operator roles](reference/operator-roles.md)
- [The Lua API on one page](developers/api-reference.md), with the manifest and the test harness
- Editor support: the SDK's Lua annotations give VS Code completion and type checks
  ([set up](https://github.com/PlaySixM/sdk#editor-setup-vs-code))

## Cookbook

Short recipes, each a complete resource with tests in [cookbook/resources](cookbook/resources/).
See the [cookbook index](cookbook/README.md).

| Recipe | Shows |
|---|---|
| [A /command with a permission](cookbook/command-with-permission.md) | Player commands, custom roles, `msix.players.allowed` |
| [A job with pay](cookbook/job-with-pay.md) | Duty, salaries with `msix.economy.grant` and request keys |
| [A shop page](cookbook/shop-page.md) | A page, page methods, the shop service |
| [A race](cookbook/race.md) | Positions from the server, a countdown, best times |
| [Saving data per character](cookbook/data-per-character.md) | Store keys by character |
| [A timer loop done right](cookbook/timer-loop.md) | One timer for everyone, stopped when idle |
| [Talking between resources](cookbook/exports.md) | Exports, dependencies and events |
| [An admin command](cookbook/admin-command.md) | Operator roles, console use, an audit line |
| [A UI page calling Lua](cookbook/ui-page.md) | The smallest page with a method and an event |
| [A hot-reload workflow](cookbook/hot-reload.md) | Edit, save, see the result |
| [A spam limit](cookbook/rate-limit.md) | `msix.store.incr` with an expiry |
| [A welcome message](cookbook/welcome.md) | Session events, first visit with `if_absent` |

## New in 0.2.49

A 0.2.48 server updates to 0.2.49 by itself, and there is nothing to add ([Upgrading to 0.2.49](developers/upgrading.md#from-0248-to-0249)).
The new parts are tested with stand-in players. They have not been seen in the game yet.

- **For scripts:** [weapons, handcuffs, hands up and the engine](developers/weapons-and-control.md),
  [radio channels and calls](developers/voice-channels.md), [people who drive](developers/npc-drivers.md).
- **Roleplay:** work for the police, paramedics, mechanics and taxi drivers, a radio for every job, and character names in every
  alphabet ([Roleplay](developers/roleplay.md#work-for-the-jobs-0249)).
- **Superhero server:** Dr Doom, with six new powers ([Superpowers](developers/powers.md)).
- **Settings:** cars without keys, SixM's panel hidden, keys for commands, places without people
  ([client options](developers/server-modes.md#client-options-client)), and the router opens the port by itself ([UPnP](hosting/upnp.md)).
- **Ports:** many more, by name ([supported versions](getting-started/players.md#supported-versions)).

## New in 0.2.48

A 0.2.47 server updates to 0.2.48 by itself. **Players then have no mod menu** until you add `mode = "everyone"` under `[menu]`
([Upgrading to 0.2.48](developers/upgrading.md#from-0247-to-0248)).
Seen in the game: street cars that show with their tyres and keep their look. Not yet: the rest of this list.

- **Mod menu:** for staff only, unless the server gives it to everyone. `own_car = true` gives players only their own car
  ([F8 menu policy](developers/menu-policy.md)).
- **Empty cars:** a player goes straight to the driver's seat and stays in. Your own copy of `vehicles.freeroam` needs
  `target_slack_m = 60.0`.
- **People on the street** no longer appear out of nowhere, and a busy server has much less to do.
- **Hoverbike:** a model of our own without wheels ([Hoverbike](developers/hoverbike.md)).
- **Server pages** that stayed blank, most likely on Windows 10, have a second way to show. If a page still cannot open, the
  player reads `SIXM-UI-1003`.
- **SixM Arcade** (in development, never played in the game): `mode = "arcade"` makes a server with 30 minigames
  ([SixM Arcade](developers/arcade.md)).
- **Ports:** Vodka Continued, Larp More Better, LarpCity 1.4-rc.4 and "Another port"
  ([supported versions](getting-started/players.md#supported-versions)).

## New in 0.2.47

A 0.2.46 server updates to 0.2.47 by itself. Four lines under `[grants]` need one more permission
([Upgrading to 0.2.47](developers/upgrading.md#from-0246-to-0247)).
Seen in the game: the Online tab of the map, races, missions with E, the taxi and courier jobs, dealing, businesses, and
the powers and the hoverbike with one player. Not yet: powers and the hoverbike with a second player, and the hoverbike with a controller.

- **Map:** an Online tab in the game's own map, and an icon for every kind of place. Your resource can use the
  same icons ([Places on the map](developers/reach-players.md#places-on-the-map)).
- **Superhero server:** `mode = "heroes"`. Players fly, super-jump, throw cars and use heat vision, and choose a hero with
  a costume. Off unless you switch it on ([Superpowers](developers/powers.md)).
- **Hoverbike:** a flying bike with rockets and flares. Off unless you switch it on ([Hoverbike](developers/hoverbike.md)).
- **Money:** a payment that is cut off is finished later, once. Races have a limit on prize money.
- **Scripts:** the time limit of a call counts processor time, so a slow disk no longer ends a purchase halfway.

## New in 0.2.46

A 0.2.44 server updates to 0.2.46 by itself ([Upgrading to 0.2.46](developers/upgrading.md#from-0244-to-0246)).
Seen in the game: the snow, the E prompts, street dealing, buying a business and a home, and Server Pages. Not yet: a whole courier run, selling a stolen car, texts with replies, other languages, your own spawn point, and anything with a second player.

- **Press E:** prompts at people, players, places and objects from Lua ([Press E](developers/press-e.md)).
- **Reach a player:** texts with replies, animations, and SixM's words in Italian, Spanish, German, French,
  Portuguese or Dutch ([Texts, animations and routes](developers/reach-players.md)).
- **The street:** `msix.npcs.near`, `street_car` and `take_car` for the people and cars every player sees.
- **Winter:** snow on the ground, roofs and trees, and people in warm clothes, with a few lines in `gameplay.toml` ([Winter](hosting/configuration.md#winter)).
- **SixM Online:** a courier job, businesses, a City page with the bank, street dealing and stolen cars.
- **Servers:** SixM's resources update themselves, `mode = "roleplay"` works as one line, players can join at your
  own spawn point, `[client.world]` and `[client.hud]` work in the game, and `restart schedule` restarts the
  whole server.
- **Pages:** players open every page from **F8 > Online > Server Pages**. Give yours the key F3 or F4.

## New in 0.2.43

A 0.2.42 server updates to 0.2.43 by itself; copy the new and changed SixM Online resources into its
data folder to get their features ([Upgrading to 0.2.43](developers/upgrading.md#from-0242-to-0243)).

- **Homes, garages and money:** homes for sale (`/homes`), a garage of several cars, furniture,
  staff money (`/money-give`) and $100,000 of welcome money once for every character
  (`online.bank` `welcome_cash`), on in the `online` mode and one block away in any other
  ([Homes, garages and money](developers/property.md); Experimental).
- **Health and combat:** 200 health in every built-in mode (`[vitals] max_health`), damage to match,
  only punches and kicks between players, nobody knocked over, car damage through the server
  ([configuration](hosting/configuration.md#health-damage-and-contact-between-players-0243)).
  `[spawn] starter_weapons` gives every player weapons on joining (the SixM Online preset: a
  suppressed pistol).
- **The game's wallet:** `[economy] game_wallet = "sync"` keeps the game's pocket cash and SixM cash
  the same both ways, and `game_wallet_cap` lifts GTA VI's $20,000 pocket limit
  ([The game's wallet](developers/game-wallet.md); Experimental).
- **F8 menu policy:** who may open the menu and which features work, per server and per player from
  Lua ([Menu policy](developers/menu-policy.md)).
- **PvP protection:** each player's own switch in F8 > Online; `[combat] pvp_protection`.
- **Races:** joined on purpose (F8 > Online > Races, or stop in a start's circle), at least two
  racers in their own cars, a starting grid held until GO. Street races and a taxi job (Experimental).
- **Shared world (Experimental, off by default):** pedestrians, traffic, parked cars, police and NPC
  sites the same for every player (`[population]`, `msix.npcs`); weapons and car paint everyone
  sees; smooth movement and player states (ragdolls, deaths, swimming, climbing, carries) for every
  0.2.43 player; shared robberies with the game's own payouts, no daily cap and a cooldown per place
  ([Shared world](developers/shared-world.md),
  [Robberies](developers/sixm-online.md#robberies-onlinerobberies)).
- **Community servers:** a server that cannot reach the account service admits players on their
  verified sign-in instead of refusing everyone, and the doctor checks the account service.
- **Developers:** `msix.menu.*`, `msix.players.game_wallet`, `msix.combat.raise_wanted`,
  `msix.combat.claim_cash`, `msix.npcs.*`; the [Frameworks](developers/frameworks.md) guide and a framework skeleton in the
  [resource template](https://github.com/PlaySixM/resource-template);
  [for tool authors](developers/client-and-tools.md): key binding files, capabilities and
  log lines.

## New in 0.2.42

A 0.2.41 server updates to 0.2.42 by itself; copy the new SixM Online resources into its data folder
to get their new features ([Upgrading to 0.2.42](developers/upgrading.md#from-0241-to-0242)).

- **NPC loot:** cash a player picks up from an NPC they killed becomes SixM cash, within limits per
  pickup, hour and day (`[combat.loot]`); the HUD shows the server's cash.
- **Pool:** a prompt at every known table, auto-start when two free players stand at one table
  (`/pool no` to decline), and doors into pool halls players could not walk into (`/pool survey`).
- **Apartments:** the insides are the game's own safehouses. The Y Hotel suite is measured, so Rico
  Huxley and Banner can be entered; the other insides wait for `/home survey` (kept in the store:
  `online.homes` needs the `store` grant).
- **Races:** six routes run with the flow of traffic, a start gate and a starting grid
  (`start_grid`), and vehicle races on in the `online` mode and the preset.
- **Players at speed:** `--fast-motion-mps` (default 60): a player the game moves fast is followed
  smoothly instead of jumping every 3 s. The player count includes players who are respawning.
- **Slow game starts:** `--join-wait-ms` (default 2 minutes): a joined player whose game is still
  loading is no longer dropped after 5 s of silence.
- **Developers:** `online.activities` export `activity_of`, events `online.pool.near` and
  `online.race.grid`, SDK annotations for the SixM Online exports (`lua/sixm_online.lua`).

It also contains the 0.2.41 hotfixes (0.2.41.1 to 0.2.41.7):

- **Vehicles:** no speed refusals (jets and boosted cars sync at any speed); a jump is a relocation,
  in races and missions too; a spawned car stays when its spawner leaves and becomes the car of
  whoever drives it off; `metadata.air` in the vehicle catalogue; `msix.vehicles.spawn_driven{bound = false}`.
- **Players:** the server moves a player where their game put them after a teleport (0.2.41.4 clients
  and newer), so nobody stays behind on other screens.
- **Operators:** `restart notice` and `restart reason`, `[gameplay] min_client_version`,
  `--snapshot-hz` (nearby players and cars at 20 Hz), new log lines (`player_relocated`,
  `vehicle_relocated`, `vehicle_spawned`, `net_stats`).
- **Apartments:** an interior catalogue (`[[interiors]]`) and the surveyor commands `home-try` and
  `home-check`.

## New in 0.2.41

- **Player actions:** F8 > Online > Players > a player: Set Waypoint and Waypoint to Nearest Player
  at any distance, Teleport to Player, Spectate and Block Teleports (`online.chat`, on in the
  freeroam and online modes, off in roleplay). New Lua function `msix.players.spectate`
  (permission `sixm.players.spectate`). See [Player actions](developers/sixm-online.md#player-actions-onlinechat).
- **Grants:** `online.chat`, `online.social` (`instances.read`: the other players of your session on
  the map) and `online.homes` need more permissions. A `gameplay.toml` with its own `[grants]` must
  add them: [Upgrading](developers/upgrading.md#from-0240-to-0241).
- **Apartments:** a character starts at its apartment's door and comes back there after a death
  (`[combat] respawn_home_first`, not in races or missions); the inside of measured apartments with
  guests and a doorbell, and the player commands `home-inside`, `home-invite`, `home-knock`,
  `home-letin`, `home-leave`, `home-kick` and `home-measure`.
- **Races and missions:** `[abandon]` takes a player who stays far from the route out of the race or
  mission after a warning ([Leaving the route](developers/sixm-online.md#leaving-the-route-abandon)).
- **Chat and map:** chat history and scrolling, a chat log on the player's PC, wrapped notices; a
  name on hover for every SixM map blip and a Free Roam section in the map legend.
- **Vehicles:** passengers, [seat rules](developers/api-reference.md#vehicle-seats) and the car
  resyncing after refused samples. **Combat:** hits are lag compensated (`[combat] rewind_ms`).
- **Resources:** `sixm-server --new-resource <id> --ui` writes the page's `api.json` and the
  `[client] ui` line.
- **Compatibility hosts:** an untested build of a supported host is allowed with a warning, and
  Prepare no longer needs the release ZIP ([troubleshooting](troubleshooting.md)).

## New in 0.2.40

- **Server pages in the game:** pages a resource lists under `[client] ui` open over the game for
  every player, and their buttons call your Lua. Every page needs an `api.json` that lists each
  method it calls with the permission `app.call:<method>`, and its code in a `.js` file (inline
  `<script>` is blocked by `script-src 'self'`). `sixm-server --check-resources` warns about both.
  See [Send your pages to players](developers/client-content.md).
- **Outbound HTTP:** `msix.http` calls your own backend over HTTPS, only to the URLs the server
  owner allows in `gameplay.toml [http]`. See [Outbound HTTP](developers/http.md).
- **SixM Online:** co-op missions (`online.missions`), minigolf, pool, emotes and name tags
  (`online.social`) join the `online` mode, which now runs 15 resources; the character creator has
  outfits, body type, body parts and face shape. `online.activities` `finish` takes each player's
  share, and a new `start` export starts a ready lobby. See
  [SixM Online for resource developers](developers/sixm-online.md).
- **Combat:** the server decides damage between players and shares the wanted level
  (`gameplay.toml [combat]`); resource events `sixm.combat.hit` and `sixm.wanted.changed`.
- **Hosting:** servers register on sixm.win themselves to appear in the launcher
  ([Registration](hosting/registration.md)); `sixm doctor` checks every step. The Pterodactyl egg has
  Registration ID and Key fields.
- **Lua:** `msix.looks.people`, `msix.looks.expect` and `voice` in `msix.players.status`. The
  [SDK](https://github.com/PlaySixM/sdk) and the [scripting reference](reference/README.md) cover all
  of it.

0.2.39 was never published; its changes (the personal vehicle `online.garage`, the character
creator `online.creator`, `msix.online`, the quickstart and coding-agent files) ship in 0.2.40.

## Other pages

- [Install and join](install.md) · [Play SixM Online: controls, chat, voice and the F8 menu](play.md) ·
  [troubleshoot the launcher and sessions](troubleshooting.md)
- [A private development server](server.md) · [Develop a resource: the short version](develop.md)
- [Lua API specification](developers/lua-api-spec.md): the resource contract and the compatibility policy

The website versions are at [sixm.win/docs](https://sixm.win/docs/). Check these pages with
`node --test test/*.test.mjs` (Node.js 20 or later): it checks every relative link and anchor, that the
cookbook pages show the code that is tested, and, when an SDK checkout is next to this one, that
the scripting reference, `llms.txt` and `llms-full.txt` match it.

## Licence

Published under the [SixM Community License](LICENSE): free to use, change and share for SixM, not for other platforms. The SixM name and logo are for the official project ([TRADEMARK.md](TRADEMARK.md)); contributions follow [CONTRIBUTING.md](CONTRIBUTING.md) and the [CLA](CLA.md).
