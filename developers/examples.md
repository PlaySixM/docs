# Example resources

Each example is a complete resource with tests, in the [SixM resources](https://github.com/PlaySixM/resources)
repository. Run the tests with `sixm-server --test-resource resources/<id>`. To try one on your server, copy its folder into
`resources/`, add its `[grants]` (and `[player_commands]`) lines from its `resource.toml`, and
`resource ensure <id>`.

| Resource | Shows | Tests |
|---|---|---|
| [example.jobs](https://github.com/PlaySixM/resources/tree/main/resources/example.jobs) | A courier job: player commands, a timer that checks the server's positions, salaries with a request key per payment, the store, UI events, session events, an export | 6 |
| [example.shop](https://github.com/PlaySixM/resources/tree/main/resources/example.shop) | A shop with a page: UI methods (catalog, buy), refusals as page codes, the gameplay shop service, a daily limit in the store, a UI event, a dependency | 6 |
| [example.race](https://github.com/PlaySixM/resources/tree/main/resources/example.race) | A checkpoint time trial: countdown, checkpoints in order, split times, personal bests and a leaderboard in the store, abandon on leave, time-out and disconnect | 8 |
| [roleplay.core](https://github.com/PlaySixM/resources/tree/main/resources/roleplay.core), [roleplay.chat](https://github.com/PlaySixM/resources/tree/main/resources/roleplay.chat), [roleplay.jobs](https://github.com/PlaySixM/resources/tree/main/resources/roleplay.jobs) | The roleplay mode's base: money and `/pay`, configurable chat channels with ranges, jobs with grades and duty ([Roleplay](roleplay.md)) | 7, 8, 6 |
| [example.board](https://github.com/PlaySixM/resources/tree/main/resources/example.board) | A message board pages use: methods, events to everyone, paging through the store | none offline |
| [example.backend](https://github.com/PlaySixM/resources/tree/main/resources/example.backend) | Calling your own backend over HTTPS with `msix.http` (0.2.40): a health check and an account link with a callback per request, the owner's allow list and a secret header the script never sees ([Outbound HTTP](http.md)) | 6 |
| [online.missions](https://github.com/PlaySixM/resources/tree/main/resources/online.missions) | Co-op missions as an `online.activities` type (0.2.40): a lobby with a ready step, stages checked from the server's positions, each player's share paid through `finish`, cooldowns and daily caps in the store, a member far off the route leaving after a warning (0.2.41) ([SixM Online](sixm-online.md#co-op-missions-onlinemissions)) | 39 |
| [example.menu_policy](https://github.com/PlaySixM/resources/tree/main/resources/example.menu_policy) | The F8 menu's policy from Lua (0.2.43): framework admins, a duty toggle that gives noclip, blocked attempts logged ([Menu policy](menu-policy.md)) | 5 |
| [acme.core, acme.paycheck](https://github.com/PlaySixM/resource-template/tree/main/resources) | A framework skeleton in the resource template (0.2.43): a player object per character, money through the economy, jobs and grades, exports and events, and a resource built on it ([Frameworks](frameworks.md)) | 8, 2 |
| [online.chat](https://github.com/PlaySixM/resources/tree/main/resources/online.chat) | Lobby chat, the player list and the player actions (0.2.41): waypoints and teleports from the server's positions, spectate with `msix.players.spectate`, a block list kept with the character, settings that turn each off ([Player actions](sixm-online.md#player-actions-onlinechat)) | 22 |

The resources the SixM Online server runs are larger examples: `online.chat` (lobby chat, player
list and player actions), `vehicles.freeroam` and `online.freeroam` are in the resources repository. `online.races`,
`online.activities`, `online.sessions`, `online.homes`, `online.garage`, `online.creator`,
`online.social`, `online.minigolf`, `online.pool`, `online.progression` and, from 0.2.43, `online.property`, `online.furniture`, `online.bank`, `online.street`, `online.jobs.taxi` and `online.robberies` are in every server package under `presets/freeroam/resources/` (and in
`examples\` of the launcher's install folder); [SixM Online](sixm-online.md) describes them.

## example.jobs

```text
/job-start     start a shift: drive to the first stop
/job-status    the next stop and deliveries so far
/job-quit      end the shift
```

Every `check_ms` the resource reads each courier's position with `msix.world.player_pose`. At a
stop it pays with `msix.economy.grant` (a `request_key` per delivery, so a retry never pays twice),
counts the delivery in the store and sends `example.jobs.delivered` to the player's pages. A shift
ends on `/job-quit`, after `max_shift_s`, or when the character leaves
(`session.character_deactivated`). Other resources read a character's total with the
`deliveries` export.

The stops in `config.toml` are placeholders: replace them with places on your map.
`economy.admin` creates money; grant it only to resources you trust.

## example.shop

The page (`ui/shop`) lists the shop's items with the player's cash and buys with one click. The
resource defines the shop with the gameplay shop service, so a purchase is one transaction:
payment, stock and item. Refusals (`insufficient_funds`, `daily_limit`, `out_of_stock`, `capacity`,
`no_character`, `invalid_params`) reach the page as codes. The
[UI guide](ui-pages.md) walks through it.

## example.race

```text
/race-start    a countdown, then race through the checkpoints in order
/race-leave    give up
/race-top      the leaderboard
```

Checkpoints count only after the countdown and only in order. The finish time comes from
`msix.time.now_ms`. Each character's best time and the top 10 are kept in the store, so they
survive restarts. Pages receive `example.race.countdown`, `go`, `checkpoint` (with the next
checkpoint's position), `finished` and `abandoned`.
