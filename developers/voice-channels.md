# Radio channels and calls

(0.2.49) A script can put players on a radio channel or connect two of them in a call. Both reach the other players
wherever they are. **[untested]** Checked with stand-in players and synthetic sound; nobody has heard it in the game yet.

It needs the server's voice chat (`--voice 1`, proximity voice) and players with SixM 0.2.49 or newer. An older
game stays out of channels and calls and hears and speaks to people nearby as before. Without a script nothing changes for anybody.

```lua
-- resource.toml: permissions = ["sixm.voice"], and in gameplay.toml [grants] "my.radio" = ["sixm.voice"]
msix.voice.join({session = session, channel = "police"})
```

## What the player does

| Key | Speaks to |
|---|---|
| Voice key (N), or an open microphone | People nearby, as always. In a call also the other player |
| Radio key (comma; F8 > Settings > Voice, or F8 > Online > Controls) | Only the players in the channel the script chose. Nobody nearby hears it. Without a channel the key does nothing |

A radio or call voice has no distance and no side, at the player's own voice volume, with a light radio sound. The HUD's microphone
lights for both keys.

## Functions

Permission `sixm.voice`. A channel belongs to the resource that made it: `"police"` of another resource is another channel.

| Function | Returns |
|---|---|
| `msix.voice.join{session, channel, same_instance?}` | `true` when the player is in the channel now. `false`: not playing, no voice chat, or an older game. `channel` is 1-64 of `a-z A-Z 0-9 _ . : -`, not `"proximity"`. With `same_instance = true` the player leaves it by themselves when they go to another instance |
| `msix.voice.leave{session, channel}` | `true` when they were in it |
| `msix.voice.talk_to{session, channel}` | What the radio key speaks into. The first channel a player joins is chosen by itself; `"proximity"` is none of yours. `false`: they are not in that channel. A player who leaves the chosen channel has none until you call this or `join` again |
| `msix.voice.call{a, b}` | Connects two players (sessions). `false`: one is not playing, is in a call already, or has an older game |
| `msix.voice.hangup{session}` | Ends the call your resource connected; `true` when there was one |
| `msix.voice.status{session}` | `{supported, channels, talks_to, call?}`: your resource's channels the player is in, the one their radio key speaks into (`"proximity"`: none of them) and the other player's session in a call. `nil` for an unknown session |

A full channel, a player in too many channels and a resource with too many raise `invalid-state`.

| Event | When |
|---|---|
| `voice.talk_start {resource, channel, session}` | Somebody began to talk in a channel |
| `voice.talk_stop {resource, channel, session}` | They have been silent for 0.4 s, or left it |
| `voice.call_ended {resource, a, b, reason}` | `reason` is `hangup` (a script, or its resource stopped) or `left` (a player left) |

Every resource gets every event: compare `resource` with your own id.

## What ends by itself

- A player who disconnects or changes character is out of every channel, and their call ends. Join them again on
  `session.character_activated`.
- A resource that stops or restarts leaves no channel and no call behind (within a second). When it starts, join the players who are there.
- Going through a door or into another instance changes nothing, but for `same_instance = true`.

## Limits

| | |
|---|---|
| Channels a player is in, all resources together | 8 |
| Players in a channel | 64 |
| Channels of a resource | 256 |
| Players talking in one channel at the same time | 4; a fifth is not sent on until one stops |
| Voice records the server sends on through channels | 10,000 a second for the whole server; what is over it is dropped |

The limits of proximity voice hold too: how much one player may send, a player whose connection is behind, and `voice mute`.
The server alone decides who is in a channel: a game cannot join one or name one. The server passes the sound on and never decodes or keeps it.

## An example: a radio for every job

[roleplay.radio](https://github.com/PlaySixM/resources/tree/main/resources/roleplay.radio) gives each job of `roleplay.jobs` a channel while on duty ([Roleplay](roleplay.md#a-radio-for-the-jobs-0249)).

The line of a phone call, for a page of your own (`ui.methods`, `commands.register`, `players.notify`):

```lua
local ringing = {}   -- who is called -> who calls
msix.commands.register("phone.answer", "the page's Answer button", function()
  local me = msix.ui.call().session
  local caller = ringing[me]
  ringing[me] = nil
  if not caller or not msix.voice.call({a = caller, b = me}) then return msix.ui.error("no_line", "Nobody is there") end
  return {}
end)
msix.ui.register_method({method = "my.phone.answer", command = "phone.answer"})
msix.on("voice.call_ended", function(e)
  if e.resource ~= "my.phone" then return end
  for _, session in ipairs({e.a, e.b}) do pcall(msix.players.notify, {session = session, text = "Call ended"}) end
end)
```
