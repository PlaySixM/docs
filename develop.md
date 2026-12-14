# Develop a resource

From SixM 0.2.38 the [developer guides](developers/README.md) cover the whole workflow: `sixm-server --new-resource` creates a resource with tests, `--test-resource` runs them offline, `resource watch on` reloads it on every save, and the [Lua API reference](developers/api-reference.md) lists every function. This page is the short version.

Start with a read-only Lua command. Declare the script, ID, version and required permissions in `resource.toml`, then grant them in the server's `gameplay.toml`. Keep permission checks on the server. Derive the acting player's identity from trusted session context rather than a browser-supplied character ID: for a player command the server inserts the caller's own session as the first argument.

The SDK's `api/gameplay.json` describes checked server methods and permissions. `api/events.json` lists session and gameplay event fields, and `api/ui.json` lists the methods and events available to in-game UI pages. For example, `msix.world.player_pose({session = session})` takes an admitted session and requires `world.read`. It returns a server pose or nil when the session has no active position. `msix.players.status({session = session})` returns the player's own reported ping and operator role and requires `sixm.players.status`. Decimal entity and generation IDs are opaque strings. The runtime binding on each client separately determines which entities can be displayed and controlled.

A resource sends an event to one player's UI with `msix.ui.send({session = s, name = "online.<name>", data = {...}})`, which requires `sixm.ui.send`. Only names in the `online.` namespace are accepted, and the page must treat every field as untrusted text.

A UI resource has an entry HTML page, a manifest and locally bundled assets. Use the host's bridge and explicitly request the permissions needed by each method or event. Keep credentials and privileged operations out of page scripts. Test standalone helpers without a live game, then verify the resource in a supported server and host combination. A successful server command alone does not prove the game applied it.

The [SixM resources](https://github.com/PlaySixM/resources) repository has working examples with offline tests: the lobby chat and player list, freeroam vehicles, personal freeroam actions and a respawn lifecycle.
