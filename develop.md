# Develop a resource

Start with a read-only Lua command. Declare the script, ID, version and required permissions in `resource.toml`, then grant them in the server's gameplay configuration. Keep permission checks on the server. Derive the acting player's identity from trusted session context rather than a browser-supplied character ID.

The SDK's `api/gameplay.json` describes checked server methods and permissions. `api/events.json` lists session and gameplay event fields. For example, `msix.world.player_pose({session = session})` takes an admitted session and requires `world.read`. It returns a server pose or nil when the session has no active position. Decimal entity and generation IDs are opaque strings. The runtime binding on each client separately determines which entities can be displayed and controlled.

A UI resource has an entry HTML page, a manifest and locally bundled assets. Use the host's bridge and explicitly request the permissions needed by each method or event. Keep credentials and privileged operations out of page scripts. Test standalone helpers without a live game, then verify the resource in a supported server/host combination. A successful server command alone does not prove the native renderer applied it.
