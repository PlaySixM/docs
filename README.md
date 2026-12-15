# SixM documentation

SixM is a multiplayer platform in public alpha. The Windows launcher handles account sign-in, compatible installations, updates and joining a server. A dedicated server owns sessions, admission, entity identity and gameplay resource permissions. These pages describe SixM 0.2.38.

- [Install and join](install.md)
- [Play SixM Online: controls, chat, voice and the F8 menu](play.md)
- [Host a community server](hosting/README.md): [Linux in one line](hosting/linux.md), [Windows](hosting/windows.md), [Pterodactyl](hosting/pterodactyl.md), [Docker](hosting/docker.md) (not published yet), [configuration](hosting/configuration.md), [operators](hosting/operators.md) and [in-game commands](hosting/ingame-commands.md)
- [Develop for SixM](developers/README.md): [your first resource](developers/first-resource.md), [server modes](developers/server-modes.md), [roleplay](developers/roleplay.md), [Lua API](developers/api-reference.md), [UI pages](developers/ui-pages.md), [server-sent pages](developers/client-content.md), [packaging](developers/packaging.md) and [examples](developers/examples.md)
- [Run a development server](server.md)
- [Write resources and read API capabilities](develop.md)
- [Troubleshoot the launcher and sessions](troubleshooting.md)

The website versions are at [sixm.win/docs](https://sixm.win/docs/). Validate these pages with `node --test test/links.test.mjs` (Node.js 20 or later).
