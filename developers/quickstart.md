# Quickstart: your resource on a local server in five minutes

From nothing to "my resource runs on my own server and a test player can use it". No game, no
SixM account and no port forwarding: the server runs on `127.0.0.1` with **test logins**
(synthetic accounts that only work on loopback). Copy each block into a terminal. SixM 0.2.39.

| You need | Windows | Linux (x64 Ubuntu 24.04+ or Debian 13) |
|---|---|---|
| The server | The SixM launcher, installed (it carries the server and the dev tools) | The server package from downloads.sixm.win |
| A terminal | PowerShell | bash |

## Windows

**1. Find the server and make a development folder.**

```powershell
$sixm = "$env:LOCALAPPDATA\Programs\SixM Launcher"
$kit  = Join-Path $sixm (Get-Content "$sixm\sixm-install.json" | ConvertFrom-Json).active
$dev  = "$HOME\sixm-dev"; New-Item -ItemType Directory -Force $dev | Out-Null; Set-Location $dev
Set-Alias sixm-server "$kit\sixm-server.exe"; Set-Alias sixm-client "$kit\sixm-client.exe"
```

**2. Create server data with test logins.** The package's local development mode writes a
SixM Online server with synthetic accounts. Then switch it to a community realm (hot reload works
there) and turn the file watcher on.

```powershell
& "$kit\New-GameplayTrialData.ps1" -Online -LoopbackPair -Destination "$dev\server-data"
# 0.2.39 bug: the data names vehicle-catalogue.json but the tool does not copy it; the server refuses to start without it.
Copy-Item "$kit\examples\vehicle-catalogue.observed.json" "$dev\server-data\vehicle-catalogue.json"
$toml = "$dev\server-data\gameplay.toml"
$t = (Get-Content $toml -Raw).Replace('realm = "official"', 'realm = "community"')
[IO.File]::WriteAllText($toml, $t + "`n[development]`nwatch_resources = true`n")
```

**3. Create a resource, test it, grant it.**

```powershell
sixm-server --new-resource acme.hello --dir "$dev\server-data\resources"
sixm-server --test-resource "$dev\server-data\resources\acme.hello"
$t = Get-Content $toml -Raw
$t = $t -replace '(?m)^\[grants\]\r?$', "[grants]`n`"acme.hello`" = [`"commands.register`", `"store`"]"
$t = $t -replace '(?m)^allowed = \[', 'allowed = ["acme-hello-hello", '
[IO.File]::WriteAllText($toml, $t)
sixm-server --check-resources "$dev\server-data\resources"
```

**4. Start the server.** Leave this window open; it is the server console.

```powershell
sixm-server --data "$dev\server-data" --bind 127.0.0.1 --port 30199 --console 1
```

Type `resource info acme.hello` and `script acme-hello-hello Ada` into it.

**5. Join as a test player** from a second PowerShell window:

```powershell
$sixm = "$env:LOCALAPPDATA\Programs\SixM Launcher"
$kit  = Join-Path $sixm (Get-Content "$sixm\sixm-install.json" | ConvertFrom-Json).active
& "$kit\sixm-client.exe" --host 127.0.0.1 --port 30199 --tls 0 --login synthetic:ada --interactive 1
```

Type `acme-hello-hello` (a player command, as if the player typed `/acme-hello-hello`). The answer
comes back as `{"event":"result",...,"ok":true,"text":"Hello, 1! (visit 1)"}`: the server passed
the player's own session (`1`) as the first argument. `characters` lists the test player's
character. `quit` leaves. A second window with `synthetic:bo` is a second player.

## Linux

```sh
mkdir -p ~/sixm-dev && cd ~/sixm-dev
v=$(curl -fsSL https://downloads.sixm.win/server/latest.txt)
curl -fLO "https://downloads.sixm.win/server/$v/sixm-server-$v-linux-x64.tar.gz"
tar -xzf "sixm-server-$v-linux-x64.tar.gz" && mv "sixm-server-$v-linux-x64" server
./server/setup.sh --data ./server-data --address 127.0.0.1 --port 30199 > /dev/null

# Test logins instead of SixM accounts (loopback only), and hot reload.
sed -i -e 's/^authentication = "sixm"/authentication = "synthetic"/' \
       -e 's/^require_online_status = true/require_online_status = false/' server-data/gameplay.toml
printf '\n[development]\nwatch_resources = true\n' >> server-data/gameplay.toml

# A resource, its tests, its grant and its player command.
./server/bin/sixm-server --new-resource acme.hello --dir server-data/resources
./server/bin/sixm-server --test-resource server-data/resources/acme.hello
sed -i -e 's/^\[grants\]$/[grants]\n"acme.hello" = ["commands.register", "store"]/' \
       -e '0,/^allowed = \[/s//allowed = ["acme-hello-hello", /' server-data/gameplay.toml
./server/bin/sixm-server --check-resources server-data/resources

# The server, with its console in this terminal.
./server/bin/sixm-server --data server-data --bind 127.0.0.1 --port 30199 --console 1
```

In a second terminal, join as a test player and type `acme-hello-hello`:

```sh
~/sixm-dev/server/bin/sixm-client --host 127.0.0.1 --port 30199 --tls 0 --login synthetic:ada --interactive 1
```

## Edit and see it

`[development] watch_resources = true` restarts a resource when you save one of its files. Change
`greeting` in `server-data/resources/acme.hello/config.toml` and save; the console shows

```text
{"event":"resource_reload","resource":"acme.hello","ok":true,"message":"reloaded acme.hello after a file change"}
```

and the next `acme-hello-hello` uses the new greeting. A script error shows its file and line, and
the next save tries again. Grant changes in `gameplay.toml` need a server restart (Ctrl+C, then
step 4 again).

## Good to know

- **Test logins** (`authentication = "synthetic"`) let anyone be anyone, so the server refuses
  them on any address but loopback. Never use them on a server others can reach.
- Port 30199 keeps clear of 30120, which the launcher's local pair and other test servers use. If
  it is taken (`socket error 10048` on Windows, `already in use` on Linux), pick another.
- `--tls 0` is fine on `127.0.0.1`. A real server needs its TLS pin, printed in its `listen` line.
- **Community realm.** An official realm refuses to start a resource that holds
  `economy.admin` or `economy.transfer` and never reloads resources while it runs. See
  [SixM Online for resource developers](sixm-online.md).
- The test client has no game: positions and vehicles need a real game client. Commands, events,
  timers, the store, characters and money all work.
- The published release is 0.2.38 (launcher and downloads.sixm.win); 0.2.39 is being tested.
  Everything on this page works on both. The vehicle-catalogue step is needed on 0.2.38 too.

## See it in the game (optional)

The Windows launcher's install folder has the local two-player setup: `START-HERE.md`, section
"Two development profiles on one PC". It prepares two game profiles (A and B) with their own test
logins, then:

```powershell
& "$kit\Private-Pair.ps1" -Role Server -Address 127.0.0.1 -Port 30120 -LocalProfile A `
    -ServerData "<profiles folder>\server-data" -SessionFile "<profiles folder>\session.json"
```

`Local-Development.ps1 -Profiles <profiles folder> -Action Join -Profile A` joins with profile A.
Put your resource in `<profiles folder>\server-data\resources` and grant it as above. Known
0.2.39 issue: Private-Pair prints `Export-PairHostEvidence is not recognized` on join; the join
still works, only the saved join observations are missing.

## Next

- A project with git, editor completion and agent rules:
  `sdk/tools/new-project.sh my-resources acme.hello` in the [SDK](https://github.com/PlaySixM/sdk).
- [Create your first resource](first-resource.md) explains each file.
- [Testing](testing.md) · [Using a coding agent](coding-agents.md) · [Scripting reference](../reference/README.md)
