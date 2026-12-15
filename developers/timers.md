# Timers

A resource does work only when something calls it. To do something later, or regularly, it asks
for a timer. There is no `Wait()` and no thread that sleeps: a handler always runs to its end.
Permission `timers` (every resource has it). SixM 0.2.39.

```lua
local id = msix.timer.after(1500, function() ... end)    -- once, in 1.5 seconds
local id = msix.timer.every(1000, function() ... end)    -- every second, until cancelled
msix.timer.cancel(id)                                    -- true when it was still pending
```

- **Precision is one server tick.** At the default 20 ticks a second, a timer fires up to 50 ms
  late.
- **No catching up.** A repeating timer that is late fires once, not once for every interval it
  missed.
- **Limits:** delays up to 24 hours (`every`: at least 1 ms), at most 256 timers per resource.
- **Budget:** each run is a call with its own time and instruction budget. All of one resource's
  timers and handlers together get at most 20 ms per server update; what is left waits for the
  next update.

## Measuring time

| For | Use |
|---|---|
| Durations: lap times, cooldowns in memory, shift length | `msix.time.now_ms()`: milliseconds since the server started, never goes backwards |
| Dates and wall-clock time: daily resets, timestamps you store | `os.time()`, `os.date()` |

`msix.time.now_ms()` starts again at 0 when the server restarts: never store it. Store `os.time()`.

## Coming from `Wait()` loops

A FiveM loop like this:

```lua
CreateThread(function()
  while true do
    Wait(1000)
    checkPlayers()
  end
end)
```

is one line in SixM, and costs nothing between runs:

```lua
msix.timer.every(1000, checkPlayers)
```

A countdown that used `Wait` between steps becomes a chain of `after` calls, or one `every` timer
that counts:

```lua
local function countdown(session, n)
  if n == 0 then return start_race(session) end
  msix.players.notify({session = session, text = tostring(n)})
  msix.timer.after(1000, function() countdown(session, n - 1) end)
end
```

## Doing it right

1. **One timer for everyone.** Keep a table of the players you track and walk it in one timer,
   instead of a timer per player that you must remember to cancel.
2. **Stop when idle.** Cancel the timer when the table is empty and start it again when someone
   joins. An idle resource then costs nothing.
3. **Choose the longest interval that works.** A job checks positions every second, not every
   tick. A save every minute is plenty.
4. **Keep each run short.** Do a bounded amount of work per run. Spread a big job over several
   runs with `after`.
5. **Clean up on leave.** Remove players on `session.character_deactivated` and `session.closed`.
6. **Don't write the store every run.** Write when something changed.

[A timer loop done right](../cookbook/timer-loop.md) is a complete, tested example.

## Testing

The test kit has its own clock. `s:advance(ms)` moves it, and due timers fire in order:

```lua
s:command("duty", {"s1"})
s:advance(10 * 60 * 1000)          -- ten minutes pass
test.eq(#paid, 1)
```

[`msix.timer`](../reference/msix.timer.md) and [`msix.time`](../reference/msix.time.md) have the
signatures.
