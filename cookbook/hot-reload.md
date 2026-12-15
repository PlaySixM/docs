# A hot-reload workflow

**Goal:** change a resource and see the result in seconds: tests while you write, hot reload while
you try it in the game.

## Set up once

1. A development server on your PC or a test machine
   ([Host your server](../developers/host-your-server.md)). Never develop on the server your
   players use.
2. In its `gameplay.toml`:

   ```toml
   [development]
   watch_resources = true      # resource watch on from the start

   [grants]
   "acme.taxi" = ["commands.register", "sessions.read", "store"]

   [player_commands]
   allowed = [..., "taxi"]
   ```

3. Restart the server once, so the grants and commands are read.
4. Open the `resources` folder in your editor with the SDK's annotations
   ([editor setup](https://github.com/PlaySixM/sdk#editor-setup-vs-code)).

## The loop

```text
 edit main.lua
   -> sixm-server --test-resource resources/acme.taxi     seconds, no game needed
   -> save                                               the server restarts acme.taxi
   -> try it in the game, read the console
   -> repeat
```

1. **Write a test first** for what you are about to change, and run
   `sixm-server --test-resource resources/acme.taxi`. Most mistakes show up here, with a file and
   line, before the game is involved.
2. **Save.** With the watcher on, the console shows
   `{"event":"resource_reload","resource":"acme.taxi","ok":true,...}`. A syntax error shows
   `"ok":false` with the file and line; fix it and save again.
3. **Try it in the game.** Your command or page now runs the new code. Players stay connected.
4. **Look at the state** with `resource info acme.taxi`: version, permissions granted and missing,
   counts and the last error.

## Keep state across reloads

A reload throws away Lua variables. Keep anything players would miss in the store, and rebuild
the rest on start:

```lua
local open_rides = msix.store.get("open_rides") or {}
msix.on("resource.stop", function() msix.store.set("open_rides", open_rides) end)
```

## When a reload is not enough

| You changed | Do |
|---|---|
| A `.lua` file, `config.toml`, a page file | Save: hot reload handles it |
| `resource.toml` (scripts, version, dependencies) | Save: the restart reads the manifest again |
| `permissions` in `resource.toml` | Also grant them in `gameplay.toml`, then restart the server |
| `gameplay.toml` or `server.toml` | Restart the server |
| A new resource folder | `resource ensure <id>` |

## Before you share

```text
sixm-server --test-resource resources/acme.taxi
sixm-server --check-resources resources
```

Then [package it](../developers/packaging.md).

More: [Hot reload](../developers/hot-reload.md), [Testing](../developers/testing.md).
