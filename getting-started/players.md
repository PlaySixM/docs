# Getting started for players

This guide takes you from nothing to playing on **SixM Online**, the official SixM server. Follow
the steps in order. Each step says what to click and what you should see. The same guide is on the
website as the [player guide](https://sixm.win/docs/player-alpha/).

## What you need

- A Windows 10 or 11 PC (64-bit). The launcher does not run on Mac or Linux.
- The game, installed on your PC.
- **LarpCity** or **VODKA** installed on your PC (both are explained just below). SixM does not
  provide the game or these ports. You can find them from https://portwatch-vi.xyz.
- A save: you have started free roam with LarpCity or VODKA on its own at least once and saved.
- A SixM account. You can make one in step 2.

You do not need to change your router or forward a port to play. That is only for people who host
a server.

## Words used in this guide

| Word | What it means |
|---|---|
| **Launcher** | The SixM app. You sign in, set up your game and join servers with it |
| **Port** | A community program that runs the game on a Windows PC. SixM works on top of a port. The launcher calls it the **compatibility host**, or **host** for short |
| **LarpCity** | A port. It has packages for NVIDIA, AMD and Intel Arc graphics cards. Its program is `larp.exe`, inside a folder called `bin` |
| **VODKA** | Another port, made from LarpCity. It needs an NVIDIA RTX graphics card. Its program is `vodka.exe` |
| **Vodka Continued** | The port that follows VODKA. It needs an NVIDIA RTX graphics card. Its program is `vodka-continued.exe` or `vodka.exe` |
| **VODKA RDNA** | The version of VODKA for AMD Radeon graphics cards |
| **Larp More Better** | Another port made from LarpCity, for NVIDIA first, also AMD and Intel Arc |
| **Host folder** | The folder where your port (LarpCity or VODKA) is installed. It has nothing to do with hosting a server |
| **Game folder** | The folder where the game itself is installed. It contains `game_scarlett_master.exe` |
| **Prepare** | A button in the launcher. It makes SixM's own copy of your port and your save for online play. Your own files are not changed |
| **Server** | A computer that runs a shared world for many players. SixM Online is the official one |

## Step 1: Install the launcher

1. Open the [SixM download page](https://sixm.win/download/) and select **Download SixM Setup.exe**.
   It is also on the [launcher releases](https://github.com/PlaySixM/launcher/releases).
2. Double-click **SixM Setup.exe** and follow the setup wizard.
3. When it finishes, open **SixM** from the desktop or the Start menu.

**You should see:** the SixM launcher, with a sidebar on the left (**Play**, **Servers**,
**Saved Servers** and more).

Windows may warn about an unknown publisher, because this beta installer is not signed yet. Keep
Windows security protections on. To make sure your download is the real one, compare its SHA-256
with the published `.sha256` file ([install and join](../install.md) shows how). If Windows blocks
the installation, ask for help on the [Discord](https://discord.gg/playsixm).

## Step 2: Sign in

1. In the launcher, select **Sign in with your browser**. Your browser opens the SixM website.
2. No account yet? [Register on sixm.win](https://sixm.win/register/), open the email SixM sends
   you and verify your address.
3. Sign in on the website, then choose **Sign in to the launcher**.
4. Go back to the launcher. It updates by itself.

**You should see:** your name and avatar at the bottom of the sidebar. The launcher never sees your
password.

## Step 3: Choose LarpCity or VODKA

Already have LarpCity or VODKA working on your PC? Use that one and go to step 4.

If not, pick by your graphics card:

| Your graphics card | Use | In the launcher's list it is called |
|---|---|---|
| NVIDIA RTX | Vodka Continued, VODKA, LarpCity or Larp More Better | **VODKA or Vodka Continued (NVIDIA RTX)**, **LarpCity** or **Larp More Better** |
| AMD Radeon | VODKA RDNA, or LarpCity's AMD package | **VODKA RDNA (AMD Radeon)** or **LarpCity** |
| Intel Arc | LarpCity's Arc package, or Larp More Better | **LarpCity** or **Larp More Better** |

Plain VODKA does not run on AMD cards. The versions SixM supports are in
[supported versions](#supported-versions).

Official pages, the only ones to download from:

- Vodka Continued: [git.gtahub.st/ClemEsBot1/vodka-continued](https://git.gtahub.st/ClemEsBot1/vodka-continued), with a second copy at [codefloe.com/ClemEsBot1/vodka-continued](https://codefloe.com/ClemEsBot1/vodka-continued)
- Larp More Better: [its releases on GitHub](https://github.com/larp-more-better/larp-more-better/releases)

**Warning:** the site `vodkacontinued.com` is fake and spreads malware. Do not open it.

## Step 4: Make a save

SixM starts you from your own save, so you need one first.

1. Open LarpCity or VODKA with its own launcher, not with SixM.
2. VODKA only: on its **Runtimes** page, install what it lists, if you have not already.
3. Start the game, load free roam and save once.
4. Close the game and that launcher.

The first start of VODKA RDNA downloads its shaders and runtimes and can take up to 25 minutes.
Let it finish.

## Step 5: Add your installation

An **installation** is the launcher's record of which port and which game you play with.

1. In the SixM launcher, select **Installations** in the sidebar, then **Add installation**.
2. In the **Compatibility host** list, choose the port from step 3: **LarpCity**,
   **VODKA or Vodka Continued (NVIDIA RTX)**, **VODKA RDNA (AMD Radeon)** or **Larp More Better**. Any other port:
   **Another port**.
3. Next to **Host folder**, select **Detect**. The launcher looks in Downloads, Desktop, Documents,
   Program Files and Games. If it finds more than one folder, pick yours. If it finds none, select
   **Browse…** and choose the folder from the table below.
4. Next to **Game folder**, select **Browse…** and choose the folder that contains
   `game_scarlett_master.exe`.

### Which folder do I pick?

This is where most people get stuck. Pick the folder that **directly contains** the file in the
last column. Open the folder in File Explorer first and check the file is there.

| Box | You use | Choose the folder that contains |
|---|---|---|
| Host folder | LarpCity | A folder called `bin`, with `larp.exe` inside it. Choose the LarpCity folder itself, not `bin` |
| Host folder | VODKA or Vodka Continued | `vodka.exe` or `vodka-continued.exe` |
| Host folder | VODKA RDNA | `vodka.exe` and `play.ps1` (the folder where you extracted `vodka-rdna-win64.zip`) |
| Host folder | Larp More Better | `larp-launcher.exe`, with a folder called `bin` beside it |
| Game folder | Any | `game_scarlett_master.exe` |

Do not choose a ZIP file, your whole Downloads folder, or the game folder as the host folder.

**You should see:** **Detected version** shows a version number, and there is no red message under
either folder. If a message says "No ... files found here", that folder is the wrong one: try again
with the table above.

## Step 6: Prepare

1. Scroll down to **Prepare for multiplayer** and select **Prepare**. You do not need a ZIP file.
2. Wait. The first time it copies your setup and save into SixM's own folder, which can take a few
   minutes. Leave the launcher open.

**You should see:** a message that the installation is prepared. The **Host folder** box is now
called **Prepared host** and points to SixM's own copy. Leave it as it is. The installation shows
**Supported**, or **Not tested yet** for a newer version SixM has not checked yet (it should still
work). To run the checks again later, select **Validate** on the same page.

## Step 7: Join SixM Online

1. Select **Play** in the sidebar.
2. Read the reminder to back up your game saves, then choose **Got it**. SixM changes your game
   world while you play: where you start, your home, your vehicles and some game files.
3. Next to the big **Play** button it should say **Joins SixM Online**. Select **Play**. If it
   names another server, go to **Servers**, find **SixM Online** and select **Join** instead.
4. The game starts and joins the server.

The first start takes longer, because the game builds its graphics data once. Later starts are
quicker.

## Step 8: Check it worked

You are online when:

- you appear at your apartment's door;
- **Page Up** shows the player list, with you in it;
- **Y** opens the chat, and your messages show up for other players.

Next, learn the keys:

| Key | Does |
|---|---|
| **F8** | The SixM Menu: character, homes, races, voice, settings. The mod menu (cars, teleports, weapons) only on servers that give it to you |
| **Y** | Lobby chat. A line starting with `/` is a command; `/help` lists yours |
| **Page Up** | The player list |
| **N** (hold) | Push to talk (proximity voice) |

Chat and the player list can swap keys in **F8 > Online > Controls**. From v0.2.43 the launcher's
**Controls** page changes every SixM key, including push to talk on a controller or a DualSense mic
button.

Prepared copies of the game take about 1 GB each. From v0.2.43 **Settings > Storage** in the
launcher moves them to another drive.

[Play SixM Online](../play.md) has the rest.

## If something goes wrong

| You see | What it means and what to do |
|---|---|
| "Choose the staged Larp folder containing bin/larp.exe" | Your installation is not prepared yet. You can see this with VODKA too. Do [step 5](#step-5-add-your-installation) and [step 6](#step-6-prepare) again, and wait for **Prepared host** to show |
| "Choose the game directory containing the supported game executable" | The **Game folder** is wrong. Choose the folder with `game_scarlett_master.exe` |
| "No ... files found here" under the host folder | The **Host folder** is wrong. Use the table in [which folder do I pick](#which-folder-do-i-pick) |
| "This folder is VODKA for NVIDIA, not VODKA RDNA" | You chose VODKA RDNA in the list, but the folder is plain VODKA. Choose your VODKA RDNA folder, or pick **VODKA or Vodka Continued (NVIDIA RTX)** in the list |
| "The Direct3D 12 Agility SDK is missing beside vodka.exe" | Open VODKA's own launcher, install everything on its **Runtimes** page, close it and select **Prepare** again |
| **Setup required** | Select **Prepare** ([step 6](#step-6-prepare)) |
| Sign-in or the server list does not load | Your network may be blocking SixM. See [troubleshooting](../troubleshooting.md#the-launcher-cannot-reach-sixm) |
| A code such as `SIXM-GAME-1002` | Look it up in the [error codes](https://sixm.win/docs/common-issues/#error-codes) |

## Stuck?

- Read [troubleshooting](../troubleshooting.md) and the website's
  [common issues and error codes](https://sixm.win/docs/common-issues/).
- Ask on the [SixM Discord](https://discord.gg/playsixm). Say which port and version you use, which
  step you are on and the exact message. A support bundle helps: launcher > **Diagnostics** >
  **Generate support bundle**.
- Keep account codes and sign-in links private.

## Supported versions

- **LarpCity** 1.3.0, 1.3.1, 1.4-rc.1, 1.4-rc.4 and 1.4.0, for NVIDIA, AMD or Intel Arc.
- **Vodka Continued** 1.0.2, 1.1.0, 1.1.1, 1.1.2-beta.2, 1.1.3 and 1.1.4. It follows VODKA and needs an NVIDIA RTX card.
- **VODKA** 0.7.0 to 0.7.7, 0.8.0 and 0.8.1. Needs an NVIDIA RTX card. The pooop.fun app on the in-game phone needs 0.8.1.
- **VODKA RDNA** 1.4.0, for AMD Radeon.
- **Larp More Better** 0.6.0, 0.8.1 and 0.9.1, for NVIDIA first, also AMD and Intel Arc.
- **larp-amd** 4.7 to 4.7.4, for AMD Radeon (listed as **larp-amd (AMD Radeon)**).

New in 0.2.49: Larp More Better 0.9.1, LarpCity 1.4.0, Vodka Continued 1.1.3 and 1.1.4, and the ports with their own name below. SixM knows their files and prepares them, but none of them has been played on SixM by us yet [untested].

New in 0.2.48: Vodka Continued, Larp More Better and LarpCity 1.4-rc.4. SixM knows their files and prepares them, but a whole session on SixM Online with each of them is [untested].

**Another port.** Do you use a GTA VI port that is not listed, such as Coroq, Kelvaroq, PegasusVI, TEQUILA, Hustler, Victory Bogdy, Sauce, KittyGasm, Battlemage Unified, RYUKI, Beer, Hyperport, Mandy, Suspect Classic, Golden Hour, LarpSandwich Native, Fidelity or Arc-Cointosser? Choose **Another port** in the **Compatibility host** list and pick its folder. The launcher says that SixM hasn't tested it yet. Most ports of this kind can be prepared. If yours cannot, the launcher says why in one sentence [untested].

A newer version than these still starts, with a warning: "SixM hasn't tested ... yet: it should
work; tell us if something breaks." If something does break, tell us on the
[Discord](https://discord.gg/playsixm) and use a version from the list meanwhile.

The launcher and the game client are Windows only; running them through Proton or Wine has not
been tested.

## Next

- [Install and join](../install.md): more detail on each step above.
- [Play SixM Online](../play.md): the F8 menu, chat, the player list and voice.
- [Troubleshooting](../troubleshooting.md): sign-in, installations, voice and connection problems.
- Want your own server? [Getting started for server hosts](server-hosts.md).
