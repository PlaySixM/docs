# SixM documentation

SixM is a multiplayer platform in public alpha. The Windows launcher handles account sign-in, compatible installations, updates and joining a server. A dedicated server owns sessions, admission, entity identity and gameplay resource permissions.

- [Install and join](install.md)
- [Play SixM Online: controls, chat, voice and the F8 menu](play.md)
- [Host a community server](hosting/README.md): [Windows](hosting/windows.md), [Linux](hosting/linux.md), [Pterodactyl](hosting/pterodactyl.md), [configuration](hosting/configuration.md), [operators](hosting/operators.md) and [in-game commands](hosting/ingame-commands.md)
- [Run a development server](server.md)
- [Write resources and read API capabilities](develop.md)
- [Developers: your first resource, the Lua API, UI pages, packaging and examples](developers/README.md) (SixM 0.2.38)
- [Troubleshoot the launcher and sessions](troubleshooting.md)

The website versions are at [sixm.win/docs](https://sixm.win/docs/). Validate these pages with `node --test test/links.test.mjs` (Node.js 20 or later).
