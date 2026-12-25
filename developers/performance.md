# Performance and limits

All resources share the server's main thread. To keep one resource from slowing down everyone,
every resource has budgets: time and instructions per call, memory, and a share of each server
update. A resource that goes over a budget gets an error in that call; the server keeps running.
This page lists the limits and what to avoid. SixM 0.2.47.

## The limits

| Limit | Default | When it is reached |
|---|---|---|
| Time per call (a handler, timer, command, export or page method) | **250 ms** of processor time on a SixM server (`[gameplay] script_time_per_call_ms`, 50 to 1000). Up to 0.2.46: real time, database time included | The call raises `time limit exceeded` and ends there, also inside a `pcall` |
| Real time per call, waiting for the disk included | 5 s (20 times the number above) | `time limit exceeded (real time: ...)` |
| Lua instructions per call | 5,000,000 | `instruction limit exceeded` |
| Loading the scripts at start | 50,000,000 instructions and 1 s | The start fails |
| Memory per resource | 16 MiB (`[limits] memory_mb` can lower it) | `not enough memory`; other resources are unaffected |
| Time per server update, all resources | 50 ms | Remaining timers and events wait for the next update |
| Time per server update, one resource | 20 ms | That resource's remaining work waits for the next update |
| Errors | 20 within 10 seconds | The resource is stopped |
| Starts | 10 a minute per resource | Further starts fail |
| Listeners, timers | 256 each per resource | The call raises |
| Commands, exports | 64 each per resource | The call raises |
| Nested export calls | 8 deep | The call raises |
| A value crossing to the server or another resource | 1 MiB, 32 levels of nesting | The call raises |
| Queued events | 8 MiB per resource, 64 MiB in total | `msix.emit` raises |
| Log lines | 100 a second per resource, bursts of 200 | Extra lines are dropped |
| Store value | 64 KiB | `too_large:` |
| Store keys | 100,000 live keys per resource | `store_full:` |
| Page reply or event | 4096 bytes | `too_large:` |
| Page events | 20 a second per resource and player, bursts of 40 | `rate_limited:` |
| Player commands | 5 a second per player, bursts of 10 (`[limits]` in `gameplay.toml`) | The command is refused |

A manifest can lower its own limits (`[limits] memory_mb = 8`) but never raise them. The server
runs at 20 updates a second by default (`--hz`), so one update is 50 ms.

An instruction budget cannot be dodged: once a call is over it, the error is raised again on every
instruction, so `pcall` cannot swallow it and keep going. Pattern matching (`string.find`,
`gsub`, `match`) is charged too.

## What to avoid

| Avoid | Do instead |
|---|---|
| A timer every few milliseconds "to be responsive" | The longest interval that works: positions every 250 to 1000 ms, saves every minute |
| One timer per player | One timer that walks a table of players ([A timer loop done right](../cookbook/timer-loop.md)) |
| A timer that runs while nobody needs it | Cancel it when its table is empty |
| A store write on every tick or every event | Keep hot data in Lua variables; write on change, on `session.save` or when the character leaves |
| Many separate store writes in one call | At most about 5; batch the rest with `set_many` or one table value ([The store](store.md#cost-plan-for-a-slow-disk)) |
| Reading every key of the store in one call | Page with `msix.store.keys` and `next_cursor` |
| Tables keyed by session that never shrink | Remove entries on `session.character_deactivated` and `session.closed` |
| Building long strings with `..` in a loop | Collect parts in a table, then `table.concat` |
| Big payloads to pages | Send what changed; page long lists (4096 bytes per message) |
| An event to every player on every change | Send to the players it concerns, or batch changes |
| Calling `msix.world.player_pose` for every player many times a second | Once per player per check, at a sensible interval |
| `pcall` around everything to hide errors | Handle the errors you expect; let bugs raise so they are logged with a stack trace |

## Measuring

There is no profiler yet. To time a piece of code:

```lua
local t0 = os.clock()
rebuild_leaderboard()
local ms = (os.clock() - t0) * 1000
if ms > 5 then msix.log.warn(string.format("rebuild_leaderboard took %.1f ms", ms)) end
```

- `resource info <id>` shows the counts of listeners, timers, commands and exports, and the last
  error.
- A call that takes more than a few milliseconds in normal play is worth a look: twenty such calls
  fill a whole update.
- Test with many players: add 50 or 100 players with `s:player` in a test and time a timer run.

## When a call is too slow

1. Read the error in the log: it names the file and line where the budget ran out.
2. If it says `(real time: ...)`, the disk or the machine is too slow. Batch the writes first. On a 0.2.46 or
   older server a slow disk counts as script time: raise `[gameplay] script_time_per_call_ms` there.
3. If the instruction limit is hit, the call does too much: split it over several timer runs.

## Why the limits exist

FiveM leaves a slow loop free to stall the whole server, and you learn about it from a hitch
warning later. SixM cuts a runaway call off and names it, so one broken resource cannot take the
server down. The [Lua API reference](api-reference.md#errors-and-limits) lists the same limits next
to the API.
