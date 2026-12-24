# Press E

A prompt on the player's screen when they walk up to a person, a player, a place or an object, and the
answer in your script. From SixM 0.2.46, permission `sixm.interact`. **Experimental.** Seen in the game:
prompts at people and places, the greeting and the hand-over. Not yet: prompts at objects (`models`) and at other players.

```lua
msix.interact.show({session = session, id = "door", x = -30, y = 45, z = 2.8, title = "Back door",
  options = {{id = "open", label = "Open"}, {id = "knock", label = "Knock"}}})

msix.on("interact.used", function(e, info)
  if info.source ~= "host" or e.resource ~= msix.resource.id then return end   -- every resource hears every press
  if e.id == "door" and e.option == "open" then
    msix.players.notify({session = e.session, text = "It is locked."})
  end
end)
```

## Show a prompt

| Field | |
|---|---|
| `session` | The player who sees it. Each player has their own prompts |
| `id` | Your name for it: 1-64 of `a-z A-Z 0-9 _ . : -` |
| `options` | 1 to 4 of `{id, label, key?}`. A label is at most 40 bytes. The keys are **E**, **G**, **B** and **M**, in this order; on a controller the D-pad: right, left, up, down |
| `key` of an option | Optional: `"E"`, `"G"`, `"B"` or `"M"`. This option then always has this key. No two the same; options without one take the free keys in order |
| `title` | Optional, at most 40 bytes |
| Where | Exactly one of: `entity` (a shared NPC from `msix.npcs.near` or `msix.npcs.list`), `player` (another player's session), `x, y, z` (a place), `models` (1-8 names of objects, such as a cash machine) |
| `radius` | 0.5-60 m, 2.2 if you leave it out. At most 10 for `entity`, `player` and `models` |
| `height` | How far above or below still counts: 0.5-20 m, 2.5 if you leave it out |
| `vehicle` | `false` (default): on foot only. `true`: also in a vehicle. `"only"`: only in one |

- `show` returns `true`, or `false` when the player's launcher is too old, or they or the target are not
  in the world yet. **Keep a command or a page for those players.** `msix.interact.supported({session = s})`
  tells whether a player's game can draw prompts.
- The same `id` again changes the prompt in place. An unchanged one is not sent, so a timer that shows it
  every few seconds costs nothing, and it reaches players who just joined.
- Do some of your choices come and go? Give every option its `key`. Otherwise the others move up, and a player
  who learned **G** presses something else.
- Nothing shows, and no key counts, while a page, the F8 menu, the chat, the phone or the pause menu is open,
  while the player aims or is down, and on a dark screen.
- No prompt shows at a person who fights, runs away or is down, or while the player fights. It comes back after 3 calm
  seconds. A person the player hurt on foot talks to them again after a minute. The game does all this for you.
- A player has at most 16 prompts, from all resources together. When several are near, the game shows one.
- `msix.interact.hide({session = s, id = "door"})` takes one away; without `id`, all of yours. They also go by
  themselves when the person is gone, the player changes character or your resource stops.

## When the key is pressed

`interact.used` carries `session`, `id`, `option` and `resource`, and `entity` or `player` when the prompt
sits on one. The server has checked that the prompt is still shown, that the choice exists and that the
player is close (with some room for lag). Check your own rules, such as money and stock, yourself.

With `models` the server cannot know where the object is. The event then has `unchecked = true`: fine to open
a page, never enough to give something away.

## Make a person react

```lua
local npc = msix.npcs.near({session = session, radius = 3})[1]
if npc then msix.interact.react({session = session, entity = npc.entity, kind = "greet"}) end
```

| `kind` | The person |
|---|---|
| `greet` | stops, turns to the player, nods and greets |
| `nod` | stops, turns and nods, without a word |
| `refuse` | turns, with an annoyed line |
| `handover` | turns and reaches out, as the player does, and says thanks |
| `bye` | says goodbye and walks on |

The person keeps facing the player who pressed last, also when that player walks round them. They stay while the
player stands at the prompt and 8 seconds longer, then go on with what they did.

Everyone within 40 m sees the turn. The two arms may show only to the player who pressed. Nothing is in their hands. The voice line plays only where the game has one. `false` means there is no
such person.

## The key of a page

Your page asks for a key in its `manifest.json`, but a player can get another one when that key is taken. Do
not write a key in a text. Ask for the one this player has:

```lua
local key = msix.interact.page_key({session = session, page = "shop"})   -- the id in the page's manifest.json
msix.players.notify({session = session, text = key and ("Press " .. key .. " for the shop.") or "Open the shop in F8 > Online > Server Pages."})
```

`nil` means the page has no key, the player joined a second ago, or their launcher is older.

## A whole script

A person you can talk to. `/guide` does the same for players without the prompt. The manifest asks for
`commands.register`, `sessions.read`, `world.read`, `players.notify`, `sixm.npcs` and `sixm.interact`; the
place, the name and the answers are in its `config.toml`.

```lua
-- Press E next to a person and they answer. /guide does the same, for players whose game has no E prompt.
local cfg = msix.config

local function near(session)
  local p = msix.world.player_pose({session = session})
  if not p then return false end
  local dx, dy, dz = p.x - cfg.x, p.y - cfg.y, p.z - cfg.z
  local reach = cfg.reach_m + 3                 -- the server sees a player a little later than they see themselves
  return dx * dx + dy * dy + dz * dz <= reach * reach
end

-- The NPC itself. It exists only while a player is close, so ask for it each time.
local function person()
  local ok, list = pcall(msix.npcs.list, {site = cfg.site})
  return ok and list[1] or nil
end

local function answer(session, topic_id)
  if not near(session) then return "There is nobody here to talk to." end
  for _, topic in ipairs(cfg.topics) do
    if topic.id == topic_id then
      local npc = person()
      if npc and msix.interact then
        pcall(msix.interact.react, {session = session, entity = npc.entity, kind = "greet"})
      end
      return cfg.name .. ": " .. topic.says
    end
  end
  return "Ask about something else."
end

-- The prompt. The player's game shows it when they walk up to the place.
local function show_prompt(session)
  local options = {}
  for i, topic in ipairs(cfg.topics) do options[i] = {id = topic.id, label = topic.label} end
  msix.interact.show({session = session, id = "acme.guide", x = cfg.x, y = cfg.y, z = cfg.z,
    radius = cfg.reach_m, title = cfg.name, options = options})
end

-- Offered again every 3 seconds: a player who just joined is not in the world yet, and an unchanged prompt is not sent twice.
if msix.interact then                           -- nil on a server older than 0.2.46
  msix.timer.every(3000, function()
    for _, s in ipairs(msix.session.list({})) do
      if s.state == "active" then show_prompt(s.session) end
    end
  end)
end

-- Every resource hears every press: take only the server's own word, and only for your prompts.
msix.on("interact.used", function(e, info)
  if info.source ~= "host" or e.resource ~= msix.resource.id then return end
  msix.players.notify({session = e.session, text = answer(e.session, e.option)})
end)

msix.commands.register("guide", "guide <work or rules>: ask the guide", function(args)
  return answer(args[1], args[2] or cfg.topics[1].id)
end)
```

The same script with its manifest, settings and tests, and a shop that works the same way, are on
https://sixm.win/docs/recipes/.

## Good prompts

- A verb and a thing, one to three words, the price last: `Buy water  $2.50`.
- One choice is best. For more than four, open [your page](reach-players.md#open-your-page).
- Something happens at once. No extra "are you sure", except for a lot of money.
- When it does not work, one short line: `Not enough cash`.
