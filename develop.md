# Develop a resource

The [scripting manual](developers/README.md) covers the whole loop: scaffold a resource, test it offline, run it with hot reload and share it. The [scripting reference](reference/README.md) has every function and the [cookbook](cookbook/README.md) has tested recipes. This page is the short version.

```text
sixm-server --new-resource acme.taxi --dir resources --ui    # scaffold, with a page
sixm-server --test-resource resources/acme.taxi              # offline tests (test.lua)
sixm-server --check-resources resources                      # manifests, dependencies, syntax, grants
```

Then, in the running server's console: `resource refresh`, `resource ensure acme.taxi` and `resource watch on`, which restarts a resource on every save. The tools are part of the server program in every server package since 0.2.38 and need no game, account or database.

Declare the scripts, ID, version, dependencies and required permissions in `resource.toml`, then grant them in the server's `gameplay.toml`. Keep permission checks on the server. Derive the acting player's identity from trusted session context rather than a page-supplied character ID: for a player command the server inserts the caller's own session as the first argument, and a page method reads its caller from `msix.ui.call()`.

The [SDK](https://github.com/PlaySixM/sdk) describes the API. `api/gameplay.json` lists checked server methods and their permissions, `api/events.json` the session and gameplay events, and `api/ui.json` the methods and events available to in-game UI pages. `lua/sixm_test.lua` runs a resource's tests with a plain Lua 5.4 interpreter. The [Lua API reference](developers/api-reference.md) lists every `msix.*` function. Decimal entity and generation IDs are opaque strings. The runtime binding on each client separately determines which entities can be displayed and controlled.

A resource talks to its own UI pages with methods (`msix.ui.register_method`) and events (`msix.ui.emit`): see [UI pages](developers/ui-pages.md). It can list its page folders under `[client] ui` so that the server sends them to players, verified by SHA-256, and from 0.2.40 they open over the game ([Send your pages to players](developers/client-content.md)). Each page lists its methods in `api.json`. Pages must treat every field as untrusted text and keep credentials and privileged operations out of page scripts. A successful server command alone does not prove the game applied it.

A [server mode](developers/server-modes.md) (`mode = "roleplay"`) picks the resources, commands, interface and world of a whole server in one line.

The [SixM resources](https://github.com/PlaySixM/resources) repository has working examples with tests: a courier job, a shop with a page, a checkpoint race, the roleplay base, the lobby chat and player list, freeroam vehicles, personal freeroam actions and a respawn lifecycle.
