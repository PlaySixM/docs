# SixM for developers

SixM servers run **resources**: folders of Lua scripts with a manifest, the way FiveM servers run
resources. Server owners pick the resources they want and grant each one the permissions it may
use. Script authors write resources, test them offline and share them. These pages describe
SixM 0.2.38.

The [SixM SDK](https://github.com/PlaySixM/sdk) has the API catalogues, Lua editor annotations and the offline test kit
(`lua/sixm_test.lua`). The [SixM resources](https://github.com/PlaySixM/resources) repository has every example on these pages,
with tests.

| Page | For |
|---|---|
| [Create your first resource](first-resource.md) | Scaffold, test, run and hot reload a resource in about ten minutes |
| [Host your server](host-your-server.md) | A server to develop on: install, data folder, grants, console |
| [Server modes](server-modes.md) | Freeroam, SixM Online, roleplay or your own kind of server, in one line; everything a mode decides |
| [Roleplay](roleplay.md) | The roleplay base: characters, jobs and duty, money and `/pay`, `/me` `/do` `/ooc`, staff roles |
| [Lua API reference](api-reference.md) | Every `msix.*` function, event, console command and the test harness |
| [UI pages that talk to your resource](ui-pages.md) | An HTML page that calls Lua methods and receives events |
| [Send your pages to players](client-content.md) | `[client] ui`: the server sends your pages to everyone who joins, verified by hash |
| [Package and share a resource](packaging.md) | Versions, dependencies, permissions and checks before you publish |
| [Example resources](examples.md) | A courier job, a shop with a page and a checkpoint race, with tests |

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

**Not yet:** client-side scripts, and showing server-sent pages in the game. The server side of
[Send your pages to players](client-content.md) is in 0.2.38; the in-game display arrives in a later
game client.
