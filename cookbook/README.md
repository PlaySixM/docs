# Cookbook

Short recipes for common jobs. Each one is a complete resource in [resources](resources/), with a
`test.lua` that passes against the offline test kit, so you can copy it, run it and change it.
[gameplay.toml](gameplay.toml) has the grants and player commands of all of them. SixM 0.2.39.

| Recipe | Resource | Shows |
|---|---|---|
| [A /command with a permission](command-with-permission.md) | `cookbook.dispatch` | Player commands, custom roles, `msix.players.allowed` |
| [A job with pay](job-with-pay.md) | `cookbook.paycheck` | Duty, salaries with `msix.economy.grant` and request keys |
| [A shop page](shop-page.md) | `cookbook.kiosk` | A page, page methods, `msix.shops.purchase` |
| [A race](race.md) | `cookbook.sprint` | Authoritative positions, a countdown, best times |
| [Saving data per character](data-per-character.md) | `cookbook.notes` | Store keys by character, one value per character |
| [A timer loop done right](timer-loop.md) | `cookbook.afk` | One timer for everyone, stopped when idle |
| [Talking between resources](exports.md) | `cookbook.levels`, `cookbook.levelup` | Exports, dependencies, events |
| [An admin command](admin-command.md) | `cookbook.givecash` | Operator roles, console use, unique request keys, an audit line |
| [A UI page calling Lua](ui-page.md) | `cookbook.hello` | The smallest page with a method and an event |
| [A hot-reload workflow](hot-reload.md) | | Edit, test, save, try |
| [A spam limit](rate-limit.md) | `cookbook.ads` | `msix.store.incr` with an expiry |
| [A welcome message](welcome.md) | `cookbook.welcome` | Session events, a first visit with `if_absent` |

## Run the tests

```text
sixm-server --test-resource cookbook/resources/cookbook.paycheck
sixm-server --check-resources cookbook/resources
```

Or without a server, with Lua 5.4 and the [SDK](https://github.com/PlaySixM/sdk):

```text
for r in cookbook/resources/*/; do lua5.4 sdk/lua/sixm_test.lua "$r"; done
```

The code on each page is the code in `resources/`: this repository's tests check that they match.

## Conventions in these recipes

- Ids start with `cookbook.`. Use your own prefix (`acme.`) when you copy one.
- The gameplay services (economy, shops, positions, sessions) are stubbed in the tests; on a
  server they are real.
- Amounts are whole numbers of cents.
- Every value-moving call has a `request_key` that is unique per operation.

More patterns are in the [example resources](../developers/examples.md) and the
[resources repository](https://github.com/PlaySixM/resources).
