# The store

The store keeps a resource's data across restarts: a key-value store per resource in the server's
own database (`state/gameplay.db`). It is the SixM counterpart of FiveM's KVP, with tables as
values, expiry and atomic counters. Permission `store`. SixM 0.2.41.

- **Per resource.** No resource can read another's keys, even with the same names.
- **Per server.** Each server has its own data. Values are server-wide, not per player: put the
  character id in the key for per-character data.
- **Durable.** An acknowledged write survives a crash or a power cut.

## Functions

| Function | Returns | Does |
|---|---|---|
| `msix.store.get(key)` | the value, or `nil` | `nil` when absent or expired |
| `msix.store.set(key, value [, {ttl_s = n, if_absent = true}])` | `true`, or `false` when `if_absent` and the key exists | Writes. `ttl_s` (1 to 315,360,000 seconds) makes the key expire. `if_absent` writes only a key that does not exist |
| `msix.store.delete(key)` | `true` if a live key was deleted | |
| `msix.store.incr(key [, by [, {ttl_s = n}]])` | the new whole number | Adds atomically (default 1; an absent key counts as 0). The expiry is set only when the key is created |
| `msix.store.set_many({[key] = value, ...} [, {ttl_s = n}])` | keys written | 1 to 100 keys in **one** transaction, all or none |
| `msix.store.delete_many({key, ...})` | keys deleted | Up to 100 keys in one transaction |
| `msix.store.keys{prefix, cursor, limit}` | `{keys, next_cursor}` | Live keys starting with `prefix`, in byte order, 1 to 1000 per call (default 100). Pass `next_cursor` back as `cursor`; `nil` means the last page |

## Keys and values

- **Keys:** 1 to 128 bytes of UTF-8 without control characters. Use prefixes like folders:
  `"notes:" .. character_id`, `"best:" .. character_id`, `"ride:" .. id`.
- **Values:** strings, numbers, booleans and tables (lists and records, nested up to 32 levels),
  stored as JSON, at most 64 KiB each. `nil` cannot be stored: use `delete`.
- **Limit:** 100,000 live keys per resource (the owner can change it). A new key past that fails
  with `store_full: ...`; replacing an existing key always works. Expired keys do not count.

## Atomic operations

Each call is one database transaction. Separate calls together are **not** atomic, so:

- **Counters and ids:** `msix.store.incr("next_order")` gives a unique, increasing number.
- **Claims:** `msix.store.set("plate:" .. plate, character_id, {if_absent = true})` succeeds for
  exactly one caller.
- **Things that change together:** keep them in one table value, or write them with one
  `set_many`.

```lua
-- One phone number per character, never reused.
local function number_of(character_id)
  local mine = msix.store.get("phone_of:" .. character_id)
  if mine then return mine end
  for _ = 1, 20 do
    local n = string.format("555-%04d", math.random(0, 9999))
    if msix.store.set("phone:" .. n, character_id, {if_absent = true}) then   -- atomic claim
      msix.store.set("phone_of:" .. character_id, n)
      return n
    end
  end
  error("no free number")
end
```

## Expiry

`ttl_s` turns a key into a timer that needs no code: cooldowns, daily limits, temporary bans
from an activity.

```lua
-- At most 3 adverts an hour per account (a window that starts at the first advert).
if msix.store.incr("ads:" .. account_id, 1, {ttl_s = 3600}) > 3 then return "Slow down." end

-- Once a day per character.
if msix.store.set("daily:" .. character_id .. ":" .. os.date("!%Y-%m-%d"), true, {if_absent = true, ttl_s = 2 * 86400}) then
  -- first claim today
end
```

## Paging through keys

```lua
local cursor
repeat
  local page = msix.store.keys({prefix = "post:", cursor = cursor, limit = 100})
  for _, key in ipairs(page.keys) do ... end
  cursor = page.next_cursor
until cursor == nil
```

Reading thousands of keys in one call costs time. For a page in a UI, return one page and its
`next_cursor`, and let the page ask for the next one.

## Cost: plan for a slow disk

Every write is a durable commit on the server's main thread. A commit takes about a millisecond
on an idle SSD, but ten or twenty times that on a busy disk. Reads are much cheaper.

- Make at most about **5 separate writes** per handler, timer or event. Put more into one
  `set_many` or `delete_many`, or into one table value.
- **Never write on every tick.** Keep hot data in Lua variables and write when something changes,
  on `session.save`, or when the character leaves.
- Spread big jobs over several `msix.timer.after` calls.

A script call has 250 ms by default on a SixM server. Up to 0.2.46 that includes its database time; from 0.2.47 waiting
for the disk hardly counts.
[Performance and limits](performance.md) has the rest.

## Per-character data: the store or `characters.data`?

| | `msix.store` | `msix.characters.data` |
|---|---|---|
| Permission | `store` | `characters.data` |
| Keyed by | Your keys (put the character id in them) | Character and key |
| Server-wide data (records, counters) | Yes | No |
| Expiry, counters, claims, paging | Yes | No |
| Value size | 64 KiB | 64 KiB |

Both are private to your resource. The store does everything most resources need;
[Saving data per character](../cookbook/data-per-character.md) shows the pattern.

## Errors

| Message starts with | Meaning |
|---|---|
| `too_large:` | The value is over 64 KiB as JSON |
| `store_full:` | The resource holds its maximum number of live keys |
| `... requires permission 'store'` | The resource did not request or was not granted `store` |

## Testing

The test kit has a real in-memory store with expiry. Read and seed it with `s:store_get(key)` and
`s:store_set(key, value)`; `s:advance(ms)` moves the clock, so keys expire as they would.
[`msix.store`](../reference/msix.store.md) has every signature.
