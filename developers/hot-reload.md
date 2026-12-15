# Hot reload

On a development server, a saved file restarts its resource. You edit, save, and try again in
the game, without restarting the server. SixM 0.2.38.

```text
resource watch on        # in the server console
resource watch status
resource watch off
```

To have it on from the start, add this to `gameplay.toml`:

```toml
[development]
watch_resources = true
```

## What happens on a save

1. The server sees the change and waits until the files stop changing, so an editor that writes
   several files triggers one restart.
2. It restarts the resource: a stop (`resource.stop`, then everything is removed) and a start.
   Resources that depend on it restart too.
3. The console shows the result:

```text
{"event":"resource_reload","resource":"acme.taxi","ok":true,"message":"reloaded acme.taxi after a file change"}
{"event":"resource_reload","resource":"acme.taxi","ok":false,"message":"resource acme.taxi could not be restarted: start: acme.taxi/main.lua:12: '=' expected near 'greeting'"}
```

A failed reload names the file and line. Fix it and save again: the next save tries again.

If the resource has [pages it sends to players](client-content.md), players already on the server
get the new page list and download only the files that changed.

## What survives a reload

| Survives | Is lost |
|---|---|
| The [store](store.md) | Lua variables and tables |
| Players' sessions and characters | Timers, listeners, commands and exports (the scripts register them again) |
| Money, items and properties (gameplay services) | Anything only in memory: put it in the store on `resource.stop` |

Write your resource so it can start while players are already playing: on start, rebuild what you
need from the store, or from `msix.session.list()` for who is online.

```lua
-- Rebuild the list of playing characters after a restart.
for _, s in ipairs(msix.session.list()) do
  if s.state == "active" then on_activated(s.session, s.character_id) end
end
```

## What needs a server restart

- **Grants** (`gameplay.toml [grants]`) are read at start.
- **Other `gameplay.toml` and `server.toml` changes**, such as `[player_commands]` and the mode.
- A **new resource folder** needs `resource refresh` (or `resource ensure <id>`, which finds it).

`resource info <id>` shows a resource's state, its permissions requested, granted and missing,
and its last error.

## Where it is refused

An official SixM Online server never reloads resources while it runs: it refuses
`resource refresh`, `resource watch` and ensuring an unknown resource, because its isolation check
runs at start. Community and development servers allow them. Keep `watch_resources` for
development servers: on a busy server a half-saved file restarts a resource players are using.

## The loop

[A hot-reload workflow](../cookbook/hot-reload.md) puts it together: offline tests while you
write, hot reload while you try it in the game.
