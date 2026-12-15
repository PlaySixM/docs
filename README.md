# SixM documentation

SixM is a multiplayer platform in public alpha. Players join servers with the Windows launcher.
Communities host the dedicated server on Linux, Windows or a game panel. Script developers write
server **resources** in Lua, the way FiveM servers run resources. These pages describe
**SixM 0.2.39**, which is being tested. The published release (launcher and server downloads) is
**0.2.38**; pages say where 0.2.38 differs.

## Getting started

| I want to | Start here |
|---|---|
| Play on a SixM server | [Getting started for players](getting-started/players.md) |
| Host a server for my community | [Getting started for server hosts](getting-started/server-hosts.md) |
| Write Lua resources | [Quickstart: a resource on a local server in five minutes](developers/quickstart.md), then [Getting started for script developers](getting-started/script-developers.md) |
| Use Claude Code, Cursor, Copilot or Codex | [Using a coding agent](developers/coding-agents.md) and [llms-full.txt](llms-full.txt), the whole API in one file |
| Bring my FiveM experience or scripts | [Coming from FiveM](developers/from-fivem.md) |

## Server manual

For people who run a server. Start with the [server manual's overview](hosting/README.md).

- **Install:** [Linux in one line](hosting/linux.md) · [Windows](hosting/windows.md) ·
  [Pterodactyl](hosting/pterodactyl.md) · [Docker](hosting/docker.md) (image not published yet)
- **Configure:** [configuration reference](hosting/configuration.md) ·
  [server modes](developers/server-modes.md) (freeroam, SixM Online, roleplay)
- **Run it:** [operators and roles](hosting/operators.md) · [in-game commands](hosting/ingame-commands.md) ·
  [updating and backups](hosting/updating.md) · [troubleshooting](hosting/troubleshooting.md)

## Scripting manual

For people who write resources. Start with the [scripting manual's overview](developers/README.md).

- **First steps:** [quickstart](developers/quickstart.md) · [create your first resource](developers/first-resource.md) ·
  [a server to develop on](developers/host-your-server.md)
- **Concepts:** [resources and resource.toml](developers/resources.md) · [events](developers/events.md) ·
  [exports](developers/exports.md) · [commands and permissions](developers/commands-and-permissions.md) ·
  [the store](developers/store.md) · [timers](developers/timers.md)
- **Pages:** [UI pages that talk to your resource](developers/ui-pages.md) ·
  [server-sent pages](developers/client-content.md)
- **Whole servers:** [server modes](developers/server-modes.md) · [the roleplay base](developers/roleplay.md) ·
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

## New in 0.2.39

- **SixM Online:** a personal vehicle (`online.garage`) and the character creator
  (`online.creator`) join the `online` mode; races have respawn and the game's race HUD; choose
  your apartment in F8. See [SixM Online for resource developers](developers/sixm-online.md).
- **Scripting reference:** `msix.online` (`realm`, `resources`, `set_spawn`, `clear_spawn`) is
  documented. Functions without fields are called with no argument: `msix.world.state()`.
- **Developer kit:** a [quickstart](developers/quickstart.md) with test logins, the SDK's project
  template and generators, `AGENTS.md` for coding agents and [llms-full.txt](llms-full.txt).

## Coming in 0.2.40

These are **not released yet**. They are planned for SixM 0.2.40 and described here so you can plan:

- **Combat:** damage between players decided by the server, a shared wanted level, respawn points,
  regeneration and items (`gameplay.toml [combat]`); resource events `sixm.combat.hit` and
  `sixm.wanted.changed`.
- **Missions, minigolf and pool** as `online.activities` types; `finish` takes a per-player share
  of cash and RP, and a new `start` export starts a ready lobby.
- **Emotes and name tags** (`online.social`), and body shape in the character creator.
- **Lua:** `msix.looks.people` and `msix.looks.expect` (permission `sixm.looks`).

Showing server-sent pages in the game comes later still: the server can already
[send its pages to players](developers/client-content.md), but no released game client displays them yet.

## Other pages

- [Install and join](install.md) · [Play SixM Online: controls, chat, voice and the F8 menu](play.md) ·
  [troubleshoot the launcher and sessions](troubleshooting.md)
- [A private development server](server.md) · [Develop a resource: the short version](develop.md)

The website versions are at [sixm.win/docs](https://sixm.win/docs/). Check these pages with
`node --test test/*.test.mjs` (Node.js 20 or later): it checks every relative link and anchor, that the
cookbook pages show the code that is tested, and, when an SDK checkout is next to this one, that
the scripting reference, `llms.txt` and `llms-full.txt` match it.
