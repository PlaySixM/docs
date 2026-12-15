# Resources and resource.toml

A **resource** is a folder in the server's `resources/` directory: a manifest (`resource.toml`),
one or more Lua scripts, and optionally a configuration file, data files, tests and pages. The
folder name is the resource's id. SixM 0.2.39.

```text
resources/acme.taxi/
  resource.toml     the manifest: id, version, scripts, permissions, dependencies
  config.toml       settings, read as msix.config
  main.lua          the server script (more scripts run in the order the manifest lists them)
  lib/fares.lua     a module: require("lib.fares")
  data/stops.txt    a data file: msix.files.read("data/stops.txt")
  test.lua          offline tests, never run by the server
  ui/taxi/          a page (manifest.json, index.html, ...)
  README.md
```

`sixm-server --new-resource acme.taxi --dir resources [--ui]` writes this layout for you.

## The id

3 to 64 characters of lower-case letters, digits, `_` and `-`, in parts separated by dots that
each start with a letter: `acme.taxi`, `acme.taxi-dispatch`. Start it with your own name, so it
does not clash with other people's resources. The folder must be named after the id, which stops
one folder from claiming another resource's grants.

## The manifest

```toml
[resource]
id = "acme.taxi"                    # required; the folder name
version = "1.2.0"                   # required; MAJOR.MINOR.PATCH
scripts = ["main.lua", "rides.lua"] # required; run in this order
name = "Taxi"
description = "Players call a taxi."
authors = ["Acme"]
config = "config.toml"              # read as msix.config
permissions = ["commands.register", "store"]

[dependencies]                      # started first, stopped after this one
"acme.core" = "^1.0"

[limits]                            # can only lower the server's limits
memory_mb = 8

[client]
ui = ["ui/taxi"]                    # pages the server sends to players (up to 4)
```

| Key | Meaning |
|---|---|
| `id`, `version`, `scripts` | Required. `scripts` run once, in order, when the resource starts. Keep `test.lua` out of it |
| `name`, `description`, `authors` | Shown by `resource info` and in your README |
| `config` | A TOML file read into `msix.config` |
| `permissions` | What the resource asks for. The owner grants it in `gameplay.toml [grants]`: [Commands and permissions](commands-and-permissions.md) |
| `[dependencies]` | Other resources with version ranges: [Exports](exports.md#dependencies) |
| `[limits]` | Lower this resource's budgets (`memory_mb`). A manifest cannot raise them: [Performance and limits](performance.md) |
| `[client] ui` | Page folders the server sends to players: [Send your pages to players](client-content.md) |

`sixm-server --check-resources resources` checks every manifest, the dependencies, the Lua
syntax of every file and the grants, and exits with code 1 on errors.

## Configuration

`config.toml` holds the settings an owner may want to change. The resource reads it as
`msix.config`. Owners override keys without editing your files:

```toml
# gameplay.toml
[resource_config."acme.taxi"]
fare_per_km = 250
```

The override replaces top-level keys of your `config.toml`. Give every key a default in your code,
so an older config file keeps working after an update:

```lua
local fare = msix.config.fare_per_km or 200
```

## Files and modules

```lua
local stops = msix.files.read("data/stops.txt")   -- a file of this resource, 1 MiB at most
local fares = require("lib.fares")                -- lib/fares.lua, loaded once
```

Paths stay inside the resource folder. There is no `io`, so a resource cannot read or write any
other file. Keep data that changes in [the store](store.md).

## Logging

```lua
msix.log.info("started with", #stops, "stops")   -- print() is the same
msix.log.warn("no fare configured")
msix.log.error("payment failed:", err)
```

Each line is written as a `resource_log` event tagged with the resource id, at most 100 a second
(bursts of 200).

## What a resource can use

Each resource runs in its own Lua 5.4 instance. Everything it can reach is in the `msix` table,
plus the safe parts of the standard library:

- **Available:** `string`, `table`, `math`, `utf8`, `coroutine`, `pcall`, `error`, `load` (source
  text only), and from `os` only `time`, `clock`, `date` and `difftime`.
- **Removed:** `io`, `debug`, `package`, `dofile`, `loadfile`, `string.dump` and the rest of `os`.
- **No natives.** The game's functions are not callable from a resource. The server's API is.

Values that cross to the server or another resource are copied plain data: `nil`, booleans,
numbers, strings, and tables of these, at most 32 levels deep and 1 MiB. A table is a list or a
record with string keys, not both. Functions and cycles are refused.

## The lifecycle

1. **Start.** The server checks the manifest and dependencies, then runs `scripts` in order.
   Loading has a bigger budget than later calls (50,000,000 instructions and 1 second). An error
   while loading stops the start, with the file and line.
2. **Running.** The resource does work only when something calls it: an event, a timer, a
   command, an export or a page method. Each call has its own budget.
3. **Stop.** The resource receives `resource.stop` (only it does), then the server removes its
   listeners, timers, commands and exports and closes its Lua instance. Anything kept only in Lua
   variables is gone: put what must survive in the store.

```lua
msix.on("resource.stop", function()
  msix.store.set("open_rides", rides)   -- keep state across a restart
end)
```

A restart (`resource restart`, `resource ensure`, or a save with [hot reload](hot-reload.md)) is a
stop and a start. Resources that depend on it restart too.

An error in an event handler, timer, command or export is logged with the file, line and a stack
trace. 20 errors within 10 seconds stop the resource.

## Console commands

| Command | Does |
|---|---|
| `resource list` | Every resource with version and state |
| `resource info <id>` | State, version, dependencies, permissions requested, granted and missing, counts, last error |
| `resource refresh` | Finds new folders under `resources/` |
| `resource ensure <id>` | Starts a stopped resource, restarts a running one |
| `resource start <id>`, `stop <id>`, `restart <id>` | The lifecycle, in dependency order |
| `resource watch on` | [Hot reload](hot-reload.md) |
| `script <command> [args]` | Runs a command a resource registered |

## Next

- [Events](events.md) and [exports](exports.md): how resources talk.
- [Commands and permissions](commands-and-permissions.md): how players and owners use them.
- The manifest keys and limits in one place: [Lua API reference](api-reference.md#the-manifest-resourcetoml).
