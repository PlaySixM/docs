# Scripting manual

SixM servers run **resources**: folders of Lua scripts with a manifest, the way FiveM servers run
resources. Server owners pick the resources they want and grant each one the permissions it may
use. Script authors write resources, test them offline and share them. These pages describe
SixM 0.2.49 ([what changed since 0.2.48](upgrading.md)). New here? The [quickstart](quickstart.md) runs a
resource on a local server in about five minutes; [Getting started for script developers](../getting-started/script-developers.md) is the
short tour.

The [SixM SDK](https://github.com/PlaySixM/sdk) has the API catalogues, Lua editor annotations and
the offline test kit (`lua/sixm_test.lua`). The [SixM resources](https://github.com/PlaySixM/resources)
repository has the examples on these pages, with tests. Every function is in the
[scripting reference](../reference/README.md).

## First steps

| Page | For |
|---|---|
| [Quickstart](quickstart.md) | A local server with test logins and your resource running, in about five minutes (Windows and Linux) |
| [Create your first resource](first-resource.md) | Scaffold, test, run and hot reload a resource in about ten minutes |
| [Host your server](host-your-server.md) | A server to develop on: install, data folder, grants, console |

## Concepts

| Page | For |
|---|---|
| [Resources and resource.toml](resources.md) | What a resource is, the manifest, configuration, files, logging and the sandbox |
| [Events](events.md) | `msix.on` and `msix.emit`, the server's session and gameplay events |
| [Exports](exports.md) | Functions other resources call, and dependencies |
| [Commands and permissions](commands-and-permissions.md) | Console and player commands, resource grants, player roles |
| [The store](store.md) | Data kept across restarts: keys, values, limits, atomic counters |
| [Timers](timers.md) | Work later or on a schedule, instead of loops that wait |

## Pages, modes and the roleplay base

| Page | For |
|---|---|
| [UI pages that talk to your resource](ui-pages.md) | An HTML page that calls Lua methods and receives events |
| [Send your pages to players](client-content.md) | `[client] ui`: the server sends your pages to everyone who joins, verified by hash |
| [Press E](press-e.md) | A prompt at a person, a player, a place or an object (0.2.46, Experimental) |
| [Texts, animations and routes](reach-players.md) | Make one player see or do something: a text with replies, a GPS route, a task, icons on the map, an animation, your page |
| [Superpowers](powers.md) | Players fly, super-jump, throw cars and use heat vision; the superhero server in one line (0.2.47, Experimental) |
| [Hoverbike](hoverbike.md) | A flying bike with rockets and flares (0.2.47, Experimental) |
| [SixM Arcade](arcade.md) | A minigame server, and `msix.arena` for minigames of your own (0.2.48, in development, never played in the game) |
| [Weapons, handcuffs and the engine](weapons-and-control.md) | Decide what a player carries, hold them, start their car (0.2.49, not yet seen in the game) |
| [Radio channels and calls](voice-channels.md) | A radio for a job or a group, a call between two players (0.2.49, not yet heard in the game) |
| [People who drive](npc-drivers.md) | Cars with a driver that follow your script (0.2.49, in development) |
| [Server modes](server-modes.md) | Freeroam, SixM Online, roleplay or your own kind of server, in one line |
| [Roleplay](roleplay.md) | The roleplay base: characters, jobs and duty, money and `/pay`, `/me` `/do` `/ooc`, staff roles |
| [SixM Online](sixm-online.md) | Realms, `msix.online`, paying rewards through `online.activities`, the SixM Online interface, apartments, races, PvP protection, robberies, player actions |
| [Frameworks: ESX, QBCore and SixM](frameworks.md) | What the built-in base gives you, every ESX and QBCore concept mapped to SixM, and how to build your own framework (0.2.43) |
| [Homes, garages and money](property.md) | Buy and sell homes, a garage of cars, furniture, staff money: turn SixM Online's property system on in any mode (0.2.43, Experimental) |
| [F8 menu policy](menu-policy.md) | Who may open the SixM Menu and which features work on your server: config, per-player Lua, what the server enforces. From 0.2.48 the mod menu is for staff unless you say otherwise |
| [The game's wallet](game-wallet.md) | Read the game's own money, keep the game's pocket cash and SixM cash the same (0.2.43) |
| [Shared world](shared-world.md) | Pedestrians, traffic, police, NPC sites (`msix.npcs`), weapons and car paint the same for everyone (0.2.43, Experimental) |

## Workflow

| Page | For |
|---|---|
| [Testing with --test-resource](testing.md) | Offline tests against a fake server, in the server or in CI |
| [Hot reload](hot-reload.md) | Save a file, the resource restarts |
| [Package and share a resource](packaging.md) | Versions, dependencies, permissions and checks before you publish |
| [Example resources](examples.md) | A courier job, a shop with a page and a checkpoint race, with tests |
| [Performance and limits](performance.md) | Every budget a resource has, and what to avoid |
| [Coming from FiveM](from-fivem.md) | FiveM concepts mapped to SixM, and porting tips |
| [Upgrading to 0.2.49](upgrading.md) | Updating a 0.2.48 or older server, and the breaking changes, grants, player commands and settings since 0.2.40 |
| [For tool authors](client-and-tools.md) | Key binding files, client capabilities and log lines, for panels and launcher add-ons (0.2.43) |
| [Lua API specification](lua-api-spec.md) | The resource contract and the compatibility policy |
| [Contributing](../CONTRIBUTING.md) | How to propose a change to the docs, the SDK or the examples, and the [CLA](../CLA.md) |
| [Using a coding agent](coding-agents.md) | Claude Code, Cursor, Copilot and Codex: project files, the rules, ready prompts |

## Reference

| Page | For |
|---|---|
| [Scripting reference](../reference/README.md) | One page per `msix.*` namespace: signatures, permissions, errors, an example |
| [Lua API reference](api-reference.md) | The whole Lua API on one page, with the manifest, console commands and the test harness |
| [Cookbook](../cookbook/README.md) | Short, tested recipes for common jobs |

## The developer loop

```text
sixm-server --new-resource acme.taxi --dir resources --ui    # scaffold
sixm-server --test-resource resources/acme.taxi              # offline tests (test.lua)
sixm-server --check-resources resources                      # manifests, dependencies, syntax, grants

# in the running server's console
resource refresh
resource ensure acme.taxi
resource watch on                                            # restart on every save
resource info acme.taxi                                      # state, permissions, last error
```

None of the offline tools needs the game, an account or a database. They are part of the server
program, so every server package has them.

## What SixM gives a resource

| FiveM | SixM |
|---|---|
| `fxmanifest.lua` | `resource.toml`: id, version, scripts, config, permissions, `[dependencies]` with version ranges |
| `AddEventHandler`, `TriggerEvent` | `msix.on`, `msix.emit` (queued, bounded); server events such as `session.character_activated` |
| `exports` | `msix.exports.define`, `msix.resources.call` (between declared dependencies) |
| `RegisterCommand` | `msix.commands.register`; players run allowed commands from the chat (`/job-start`) |
| `SetTimeout`, `CreateThread` loops | `msix.timer.after`, `msix.timer.every` |
| `GetPlayers`, player identifiers | `msix.session.list`, `msix.session.get`, `msix.session.character`, `msix.players.status` |
| `IsPlayerAceAllowed` | `msix.players.allowed{session, permission}` against the server's roles |
| KVP (`SetResourceKvp`) | `msix.store.*`: a key-value store per resource, kept across restarts |
| NUI (`SendNUIMessage`, `RegisterNUICallback`) | UI pages: `msix.ui.register_method` (page to Lua), `msix.ui.emit` (Lua to page) |
| `ui_page` and `files` in `fxmanifest.lua` (streamed to players) | `[client] ui = ["ui/shop"]` in `resource.toml`: sent to players, verified by SHA-256 ([guide](client-content.md)) |
| `ensure`, `restart`, `refresh` | `resource ensure`, `resource refresh`, `resource watch on` |
| ACE permissions for resources | `permissions` in the manifest, granted by the owner in `gameplay.toml [grants]` |
| `sv_gametype`, `[gamemode]` resources, `ensure` lines | `mode = "roleplay"` ([server modes](server-modes.md)): a mode starts its resources and sets the rest; `[resources] start` |

The full mapping, with what is not there yet and porting tips, is in [Coming from FiveM](from-fivem.md).

**Not yet:** client-side scripts. [Server-sent pages](client-content.md) open over the game from
0.2.40; every page needs an `api.json` that lists its methods, and loads its code from a `.js` file.
Resources can call your own backend over HTTPS with [`msix.http`](http.md) (0.2.40).
