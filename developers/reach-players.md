# Texts, animations and routes

Your script runs on the server. This page shows what it can make one player see or do. Texts with replies, animations for scripts and other languages are new in 0.2.46. We tested it on a real server with test players, but **not yet in the game itself**.

| You want | Use | From |
|---|---|---|
| A line of text on their screen | [`msix.players.notify`](../reference/msix.players.md) | Older servers too |
| A text they can answer | [`online.messages`](#a-text-with-replies) | 0.2.46 |
| A route on their map | [`online.player.waypoint`](#a-route-on-the-map) | Older servers too |
| Icons on their map | [`online.blips`](#places-on-the-map) | Older servers too, more kinds from 0.2.47 |
| A task that stays on screen | [`online.objective`](#a-task-on-screen) | Older servers too |
| Your page, opened for them | [`online.page.open`](#open-your-page) | Older servers too |
| An animation others see | [`online.social`](#an-animation) | 0.2.46 |

## A text with replies

The player reads it in the corner, and on the page **F8 > Online > Server Pages > Texts**. They answer there, or in the chat with `/texts 1`.

```lua
msix.emit("online.messages.send", {
  session = session,                  -- or character_id = character: it then waits until they come back
  from = "Rico",                      -- up to 32 bytes
  text = "Need a driver tonight?",    -- one line, up to 240 bytes
  choices = {"Yes", "Not today"},     -- up to 3, each up to 24 bytes. Leave out for no replies
  id = "job-7",                       -- your own id: it comes back with the answer
  expires_s = 600,                    -- after this they can no longer answer
  place = {x = 10.0, y = 20.0, z = 3.0, name = "Garage"},   -- adds a "Set route" button
})

msix.on("online.messages.reply", function(e, info)
  if info.source ~= "online.messages" or e.resource ~= msix.resource.id then return end
  if e.id == "job-7" and e.choice == 1 then msix.log.info(e.session, "said", e.label) end
end)
```

Your resource needs no permission for this.

- **Keep the line with `info.source`.** Every resource hears every answer. The server sets `info.source`, so another resource cannot fake one.
- **Check again when the answer comes.** Is the player still near? Is the job still free? They may answer minutes later.
- **Not too many.** One resource can send a player 5 texts at once, then one every 3 seconds. The rest is dropped, and the log says so.
- A player keeps 10 conversations with 8 texts each, for 14 days. You can change this, and every word, in the resource's `config.toml`.

`mode = "online"` starts `online.messages` for you. On another server, copy its folder from `presets/freeroam/resources` and add:

```toml
[resources]
"start+" = ["online.messages"]

[player_commands]
"allowed+" = ["texts"]

[grants]
"online.messages" = ["sessions.read", "store", "sixm.ui.send", "ui.methods", "ui.events", "commands.register"]
```

## A route on the map

```lua
msix.ui.send({session = session, name = "online.player.waypoint", data = {x = 10.0, y = 20.0, z = 3.0, name = "Garage"}})
```

It sets the game's own waypoint once. The player can move or remove it. Permission: `sixm.ui.send`, like everything that uses `msix.ui.send`.

## Places on the map

```lua
msix.ui.send({session = session, name = "online.blips", data = {layer = "acme_jobs", blips = {
  {id = "depot", kind = "mission", as = "courier", x = -1622.4, y = 437.3, z = 3.4},
  {id = "shop", kind = "business_sale", x = -816.0, y = -242.6, z = 2.9},
}}})
msix.ui.send({session = session, name = "online.blips", data = {layer = "acme_jobs", blips = {}}})   -- take them away
```

- **`layer`** is your own name for this group of icons. Sending it again replaces the whole group. Put your resource's name in it, so two resources never use the same one.
- **`kind`** gives the icon and the name on the map. The names come from the game, in the player's language. You cannot write your own.
- **`as`** is for the new kinds: players on 0.2.47 see `as`, older ones see `kind`. Without `as`, an older game leaves out a kind it does not know.

| kind | Name on the map | On the minimap |
|---|---|---|
| `player` | Player | Always |
| `home`, `vehicle` | Apartment, Personal Vehicle | Always |
| `race`, `pool`, `golf` | Races, Pool, Mini Golf | Always |
| `mission` | Work | Always |
| `objective`, `objective_minor`, `race_finish` | The game's own | Always |
| `courier`, `taxi` (0.2.47) | Courier, Taxi | Always: for the place to drive to now |
| `home_sale`, `business_sale` (0.2.47) | For Sale | When near |
| `business` (0.2.47) | Investments | When near |
| `supplier`, `dealer`, `pawn`, `yard` (0.2.47) | Stash House, Narcotics, Pawn Shop, Scrapyard | When near |
| `robbery`, `mission_start`, `car_meet` (0.2.47) | Robbery, Work, Car Meet | When near |
| `area_red`, `area_yellow`, `area_green`, `area_blue` (0.2.49) | None | A circle of that colour; needs `radius` |

On the big map all of them show. Players find them in its **Online** tab and choose with **O** what the map shows.

- One message holds about 50 places. A larger one is not sent, and only the server's log says so (`ui_event_dropped`). Use a second layer.
- `radius` (0.2.49), 5 to 5000 metres, draws a circle on the map around a place of any kind. It says where something is; it does not keep anybody out. Not yet seen in the game.
- A player's game shows 256 icons of all layers together (96 before 0.2.47).
- Send a layer when it changed, not on a timer.
- A place on the map is known to the player. Leave out what they should find.

## A task on screen

```lua
msix.ui.send({session = session, name = "online.objective", data = {text = "Drive to the garage", x = 10.0, y = 20.0, z = 3.0}})
msix.ui.send({session = session, name = "online.objective", data = {text = ""}})   -- take it away
```

## Open your page

```lua
msix.ui.send({session = session, name = "online.page.open", data = {page = "acme-notes"}})
```

`page` is the `id` in the page's `manifest.json`. Do this when the player asked for it, for example with a command. Nobody likes a window that opens while they drive. A page you open after a press on E closes by itself when the player is more than 30 m from where they pressed.

## An animation

`online.social` plays the game's own animations, and everyone near sees them. The things a character holds, like a mop, come with it.

```lua
msix.emit("online.social.play", {session = session, emote = "mop", seconds = 8, ref = "floor-3"})
msix.emit("online.social.stop", {session = session})      -- only stops what your resource started

msix.on("online.social.state", function(e, info)
  if info.source ~= "online.social" or e.resource ~= msix.resource.id then return end
  if e.ref == "floor-3" and e.state == "ended" and e.why == "time" then msix.log.info(e.session, "cleaned the floor") end
end)
```

`seconds` is 1 to 3600. Without it the animation goes on until someone stops it. The player must stand still and be on foot. `e.state` is `playing`, `refused` or `ended`:

| `e.why` | Meaning |
|---|---|
| `time` | It played to the end. Now you can pay for the work |
| `walked off`, `cancelled in game`, `in a vehicle` | The player stopped early. Do not pay |
| `stopped`, `replaced` | Someone stopped it, or another animation started |
| `left`, `gone`, `new body` | The player is no longer there |
| `moving`, `vehicle`, `not-ready` | Refused: they were moving, in a car or not in the world yet |
| `unknown`, `too-fast` | Refused: no such animation, or two within half a second |

| For | `emote` |
|---|---|
| Fun | `dance`, `dance_techno`, `dance_rock`, `dance_latin`, `cheer`, `smoke`, `drink`, `eat`, `selfie`, `yoga` |
| Standing around | `arms_crossed`, `wait`, `lean`, `guard`, `phone`, `read`, `map`, `exhausted`, `sit`, `sleep` |
| Work | `mop`, `sweep`, `rake`, `leaf_blower`, `weld`, `hammer`, `drill`, `inspect`, `clipboard`, `notebook`, `tablet` |
| Outdoors | `photo`, `binoculars`, `fish` |

Players use the same list with `/emote mop`. To keep one for your scripts only, set `players = false` on it in the `config.toml` of `online.social`. An animation is only something to look at: give money by your own rules, not because an animation played.

## Your players' language

SixM draws some words in the game itself: who killed you, the microphone, the race panel, the chat box. `online.texts` changes them for everyone on your server:

```toml
[resource_config."online.texts"]
language = "it"      # it, es, de, fr, pt or nl

[resource_config."online.texts".texts]
"death.killed" = "{name} ti ha steso"      # change a single word or line
```

`mode = "online"` starts it. On another server copy its folder from `presets/freeroam/resources`, add it to `"start+"`, and grant it `["sixm.ui.send"]`. The words in the F8 menu stay English for now, and the game's own texts follow the game's language setting.

## The look of the chat

These settings belong to `online.chat`:

```toml
[resource_config."online.chat"]
format = "[Lobby] {name}: {text}"   # "" is SixM's own look
name_color = "yellow"               # white, grey, yellow, blue, red, green, orange, pink, purple, cyan
text_color = "white"
place = "top-left"                  # bottom-left, top-left, right or top-right
show_s = 15                         # seconds a line stays, 3 to 60

[resource_config."online.chat".role_colors]
moderator = "green"                 # owner, admin, developer, moderator, viewer
```

Players need the 0.2.46 launcher to see it.
