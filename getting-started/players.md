# Getting started for players

SixM is in public alpha. You need a Windows 10 or 11 PC (x64), a supported copy of the game with
its compatibility host, and a SixM account. This page is the short path; each step links to the
full guide.

## 1. Install the launcher

Download **SixM Setup.exe** from the [SixM download page](https://sixm.win/download/) or the
[launcher releases](https://github.com/PlaySixM/launcher/releases), and compare its SHA-256 with
the published `.sha256` file. Setup installs into a per-user folder. The launcher then updates
itself and accepts only updates signed with SixM's release key.

## 2. Sign in

Open SixM and sign in through the browser. Choose a username when asked, and verify your email if
the account site asks you to. Enter your password only on the official sign-in site.

## 3. Prepare your game

First load free roam once in your compatibility host on its own and save. Under
**Installations**, let the launcher find your game and the host, and choose **Prepare** (from
v0.2.41 the launcher asks for the host's release ZIP only when it cannot check a file without it). The launcher finds your save, copies it into a separate Online profile and
leaves your own saves untouched. The first Prepare can take a few minutes.

You don't need to forward a port or change your router to join a server. The launcher and the
game client are Windows only; running them through Proton or Wine has not been tested.

## 4. Join a server

The official SixM Online server is listed under **Servers**. For a community server, use
**Servers > Add server** and enter the address, port and TLS key its host gave you. Join when the
launcher reports that your installation is compatible.

## 5. Learn the keys

| Key | Does |
|---|---|
| **F8** | The SixM Menu: vehicles, settings, voice |
| **Y** | Lobby chat. A line starting with `/` is a command; `/help` lists yours |
| **Page Up** | The player list |
| **N** (hold) | Push to talk (proximity voice) |

Chat and the player list can swap keys in **F8 > Online > Controls**. From v0.2.43 the launcher's
**Controls** page changes every SixM key, including push to talk on a controller or a DualSense mic
button.

Prepared copies of the game take about 1 GB each. From v0.2.43 **Settings > Storage** in the
launcher moves them to another drive.

## Next

- [Install and join](../install.md): the details of each step above.
- [Play SixM Online](../play.md): the F8 menu, chat, the player list and voice.
- [Troubleshooting](../troubleshooting.md): sign-in, installations, voice and connection problems.
- Want your own server? [Getting started for server hosts](server-hosts.md).
