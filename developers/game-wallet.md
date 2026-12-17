# The game's wallet

**SixM 0.2.43.** A character's money is the server's: `msix.economy.*`, shown to the player with the
`wallet.changed` UI event. The game has money of its own too: the pocket cash its HUD shows, and
its bank app. A server can read both from each player's game, make the game's pocket cash show the
character's server cash, or keep the two in step both ways.

```toml
[economy]
game_wallet = "sync"       # "off" (default), "read", "mirror" or "sync" (the online mode and preset use "sync")
game_wallet_cap = 20000    # mirror and sync: the most the pocket shows, 1-20000 dollars
game_bank = "off"          # "read": report the bank app balance even with game_wallet = "off"; "mirror" is refused
```

| `game_wallet` | The game |
|---|---|
| `off` | Nothing (as before 0.2.43) |
| `read` | Reports its pocket cash and bank app balance about once a second while they change, and every 30 s |
| `mirror` | Reports them, and sets its pocket cash to the character's server cash |
| `sync` | The mirror, and the game's own spends are charged to the character's cash ([below](#sync)) |

Players need the 0.2.43 launcher. Older games ignore the setting; older servers never send it.

## Reading it from Lua

`msix.players.game_wallet(session)` (permission `sixm.players.wallet`) returns the last report:
`{cash, bank, observed_ms, mode, cap, mirror}`, or `nil` without a report or with
`game_wallet = "off"`. Reference: [msix.players](../reference/msix.players.md).

- `cash`: the game's pocket wallet in dollars, as the game counts it. Absent when it could not be
  read.
- `bank`: the story character's bank app balance in dollars. Absent when it could not be read.
- `observed_ms`: when the server received it (Unix ms). `mirror`: the mirror's state: `on`,
  `capped` (the server's cash is above the cap), `no-wallet` (the player's body has no wallet of its
  own), `unsupported` (the game build's code is not the expected one, or the game undid three
  writes), `restored`, `read`, `off`.

**The player's game sends it, so it is advisory: never pay out from it.** Use the server's economy
for money; use this to show, compare or log.

## The mirror

While the player is alive in the world, SixM's game module sets the pocket wallet to the
character's server cash through the game's own inventory code, checks the result and lets the HUD
show its own "wallet updated" message. Writes wait until the wallet has not changed for 1.5 s.

- **The cap.** The game's pocket holds at most $20,000. Above `game_wallet_cap` the wallet shows the
  cap and the state reads `capped`; the rest stays on the server (show it on your HUD from
  `msix.economy` or `wallet.changed`). A lower cap leaves room for NPC loot: a full pocket cannot
  rise, so a pickup cannot be seen.
- **Never $0.** The game deletes an emptied cash item, and then nothing can raise the wallet again:
  an empty server balance shows $1.
- **Leaving.** When the mirror ends (the player leaves, or the server switches it off), the wallet
  is put back to what the game's own changes left: the story save keeps no server money.
- **In-game purchases with `mirror`.** A purchase in a game shop takes money from the game's wallet
  only; the server is not charged, and the mirror tops the wallet back up. Use `sync` to charge it.
- **NPC loot.** The NPC-loot float (`[combat.loot]`) is off while mirroring; loot is still credited.

## Sync

`game_wallet = "sync"` makes the game's pocket cash the character's SixM cash, both ways. It is on
in the `online` mode and the Online preset; a community server turns it on with the line above
(`game_wallet_cap` applies). The bank app is never touched: the pocket mirrors the character's
**cash** only, never the bank.

- **Down.** Every change of the character's cash on the server (an activity's pay, `/money-give`, a
  purchase, a deposit or withdrawal, a robbery's cut) reaches the game, and the pocket is set to it
  (above the cap: the cap).
- **Spends.** What the game itself takes from the pocket (a garage repair, a shop, an NPC who asks
  for a dollar) is counted by the game module as one running total per game run, and the server
  charges the difference to the character's cash: each dollar once (request key
  `game-spend:<character>:<run>:<total>`), never below 0. A spend above the cash there is is charged
  in part and the real cash is pushed back to the game. After a server restart nothing is charged
  twice. Log line `game_wallet_spend {session, character_id, spent, charged_cents, short}`.
- **Rises.** Through the NPC-loot rules as before: NPC loot is credited within `[combat.loot]`'s
  limits, a till or vault during a robbery goes to its take (the event `sixm.wallet.rise`, paid as
  cash when the crew gets away), and any other rise is taken back out by the mirror's next write.
- **A SixM body.** A creator look's body has no pocket of its own; with sync the game module pays
  the character's cash into it through the game's own credit, so the game's own scripts can take
  money from it. With no SixM cash the pocket stays empty.
- **Trust.** A spend is what the player's game says it spent: a modified game can under-report its
  own purchases (it can never add money: rises go through the loot rules). Never pay out from the
  game's wallet.

> **Experimental.** Sync is tested against the server's own rules and with a headless game client;
> whether every in-game spend (garage repairs, NPC interactions) is counted has not been checked in
> game yet.

### No double credit with NPC loot

The server credits a rise of the game's wallet as NPC loot ([SixM Online](sixm-online.md)). While
mirroring, the wallet the game reports is **the game's wallet minus everything SixM itself wrote
into it**, so a mirror write never moves the reported number; only the game's own changes do. A
pickup is credited once (a recent kill, the limits), a rise the server does not credit (an ATM, a
trainer) is taken back out by the next write, and spending money SixM put there credits nothing.

### `sixm.wallet.rise`

`{session, character_id, rise, outcome}` when a rise of the game wallet was not credited as NPC
loot (`outcome`: `no-kill`, `too-large`, `no-kill-data`). `online.robberies` counts it as a robbery's
take while the player is inside the place. Treat it as a hint the player's game gave, never as
money to pay out without your own limits.

## The bank app

The bank app can be **read**, not mirrored: `bank` in the report is the story character's balance.
Writing it by hand makes the game refuse its own bank transactions until the save is loaded again,
and a deposit can only go up, so `game_bank = "mirror"` stops the server with that reason. Keep the
bank balance on the server (`msix.economy`; `wallet.changed` carries `bank`) and show it in your
own page; read `bank` from `msix.players.game_wallet` if you want to compare or import a story
balance once.
