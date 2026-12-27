# Play SixM Online

SixM Online is a shared freeroam world. Join a server from the launcher; the official SixM Online server is listed under **Servers**.

## Controls

| Key | Does |
|---|---|
| **F8** | Opens the SixM Menu. F8 closes it again |
| **Y** | Opens the lobby chat |
| **Page Up** | Shows the player list |
| **N** (hold) | Push to talk |

A hint with these keys appears at the top left for 12 seconds after you join. It shows the keys in effect.

Chat and the player list can swap keys in **F8 > Online > Controls**. The game passes only a few keys to SixM, so Y and Page Up are the two choices. Push to talk is set in **F8 > Settings > Voice**.

## The SixM Menu (F8)

Arrow keys and Enter move through the menu, Backspace goes back and F8 closes it. On a controller, RB + d-pad left opens it.

From v0.2.48 a server decides whether players have the mod menu: spawning cars, teleports, health, weapons and the other local options. SixM Online does not give it to players. Without it F8 opens the Online page alone.

- **Vehicles** (mod menu). Spawner > Vehicle Spawner lists the server's vehicles. The server spawns the vehicle, so every player sees it. You have one vehicle at a time: a new one replaces the last. Vehicle > Instant Repair, Lock, Unlock and Delete act on your own vehicle through the server. Repair has a short cooldown.
- **Server-owned rows.** World > Time & Weather, the population rows, and Player > Wardrobe, Model Changer and Swap Character show N/A. The server owns these, and the row says why when you select it.
- **Local options** (mod menu). Everything else acts on your own game only, for example god mode, wanted level, weapons, teleports and visuals. Other players don't see it.
- **Online > Players** (from v0.2.41). Everyone on the server with their voice and ping. **Waypoint to Nearest Player** is the first row. Select a player for **Set Waypoint** (any distance), **Teleport to Player**, **Spectate** (Backspace stops) and **Block Teleports** (they can no longer teleport to you or spectate you). These work only with players in your own session, not during a race, mission, minigolf or pool game, and a server can turn them off.
- **Online > Apartments** (SixM Online). Choose your apartment. You join at its door and come back there after a death (not in a race or mission). Start at Home off starts you at the server's spawn instead.
- **Settings > Voice.** Voice mode, the push-to-talk key or controller buttons, microphone, speakers, both volumes and the open-microphone threshold. Join a server first: before that the page only says to join.

If F8 also triggers another mod's key on your setup, choose another key in **Settings > Hotkeys**.

## Chat

Press **Y**, type a message and press **Enter**. Everyone on the server sees it. Messages are up to 120 characters, one a second. A line that starts with `/` is a command: the server answers only you. `/help` lists the commands you may use. Server staff have a tag next to their name: `HOST`, `ADMIN`, `DEV`, `MOD` or `STAFF`.

From v0.2.41 the chat keeps its history: Y shows the last 100 lines, **Page Up** and **Page Down** scroll while it is open, and **Up** recalls your last messages. When you join, you see the last lobby messages sent before you came. Long lines wrap. The chat is also saved on your PC, one file a day, in `%LOCALAPPDATA%\SixM\logs` (`chat-YYYY-MM-DD.log`, the newest 14 days).

## Player list

Press **Page Up** to see everyone on the server, with their ping, their voice state (talking, on, off or no voice chat) and staff tags.

## Map

From v0.2.41, on SixM Online, the other players of your session are on your map, minimap and compass, wherever they are, and every SixM blip shows its name when you point at it on the pause map, and the map's legend has a Free Roam section.

## Proximity voice

Players near each other hear each other. Closer voices are louder, and a voice comes from the speaker's side. The range is 25 metres unless the server sets another one (1 to 50 metres).

- **Push to talk** (the default): hold **N**. The microphone in the bottom-left panel turns green while you talk. From v0.2.43 the mic button of a PlayStation DualSense or DualSense Edge controller can talk too: turn it on in the launcher's **Controls** page (wired or Bluetooth; not while HidHide or DS4Windows hides the controller).
- **Open microphone**: you are heard whenever you speak above the threshold.
- **Off**: you neither send nor hear voice.

The microphone caption shows your state: HOLD N, OPEN MIC, TALKING, VOICE OFF, NO MIC or MUTED. Server staff can mute a player's voice; the microphone then shows a red slash. Voice goes through the server on your existing connection, so there is nothing to open on your router. The server relays the audio and never decodes it.

Voice needs a server that offers it. If a server runs without voice, the menu and the player list say so.

## Updates

From v0.2.37 the launcher checks downloads.sixm.win for a signed update and installs it. It accepts only updates signed with SixM's release key.
