# Exports

An **export** is a function one resource offers to others. The resource that wants it declares a
dependency and calls it by name. Use exports for questions that need an answer: "what is this
character's level?", "format this amount". SixM 0.2.38.

```lua
-- in acme.core
msix.exports.define("format_money", function(cents)
  return string.format("$%d.%02d", cents // 100, cents % 100)
end)
```

```toml
# acme.taxi/resource.toml
[dependencies]
"acme.core" = "^1.0"
```

```lua
-- in acme.taxi
local text = msix.resources.call("acme.core", "format_money", 123450)   -- "$1234.50"
```

## Rules

- **Declared dependencies only.** A resource can call the exports of the resources in its
  `[dependencies]` and no others. That keeps the dependency graph acyclic and visible.
- **Synchronous.** The call runs the export at once and returns its result. It shares the caller's
  time budget.
- **Copied.** Arguments and results are copied plain data. A function or a table with a cycle is
  refused.
- **Errors propagate.** An error in the export becomes an error in the caller. Wrap the call in
  `pcall` when you can handle it.
- **Limits.** 64 exports per resource; calls nest at most 8 deep (A calls B calls C ...).
- **Restricted callers.** `allow` names the only resources that may call an export:

```lua
msix.exports.define("reset", function(character_id) ... end, {allow = {"acme.admin"}})
```

Defining exports and calling them need no permission (`exports` and `resources.call` are in every
resource's baseline). What the export does inside still needs the exporting resource's own
permissions.

## Dependencies

```toml
[dependencies]
"acme.core" = "^1.2"                # >=1.2.0, <2.0.0
"gameplay.characters" = ">=2.1, <3"
```

| Requirement | Accepts |
|---|---|
| `^1.2` or `1.2` | `>=1.2.0, <2.0.0` (for `0.x`: the same minor) |
| `~1.2` | `>=1.2.0, <1.3.0` |
| `=1.2.3`, `>1.2`, `>=1.2`, `<2`, `<=2.1` | The comparison |
| `*` | Any version |
| `>=1.2, <1.5` | All terms |

What the server does with them:

- It **starts** dependencies first and **stops** dependents first. Restarting a resource restarts
  the ones that depend on it.
- It **refuses** to start a resource whose dependency is missing, has an unsuitable version, or
  forms a cycle, and names the problem: `'acme.taxi' requires 'acme.core' ^1.2, but version 1.1.0
  is installed`.

Depend on the smallest range you tested. Do not add a dependency just to start after a resource.

## Designing exports

- **Check arguments.** An export is called by code you did not write. Check types and ranges as
  you would for a command, and raise a clear error.
- **Never take a player's word.** An export that acts for a player should take a character id the
  caller got from the server (`msix.session.character`), never one a player typed.
- **Version them.** Adding an export or an optional argument is a MINOR version. Removing one or
  changing what it returns is a MAJOR version ([Package and share](packaging.md#version-it)).
- **Return tables, not many values.** Only the first return value reaches the caller.

## Exports and events

| | Export | Event |
|---|---|---|
| Direction | One caller, one resource | One emitter, every listener |
| Answer | Yes, synchronously | No |
| Needs a dependency | Yes | No |
| Good for | Queries, actions with a result | "Something happened" |

A resource often offers both: `level_of(character_id)` as an export, and a `level_up` event when it
changes. [Talking between resources](../cookbook/exports.md) builds exactly that.

## Testing

The test kit provides dependencies with `s:dependency` and calls your own exports with
`s:export`:

```lua
s:dependency("acme.core", {exports = {format_money = function(c) return "$" .. c // 100 end}})
test.eq(s:export("level_of", "c1"), {xp = 0, level = 1})
```

See [Testing](testing.md), and [`msix.exports`](../reference/msix.exports.md) and
[`msix.resources`](../reference/msix.resources.md) in the reference.
