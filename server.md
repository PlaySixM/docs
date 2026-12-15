# Development server

To host a server for other players, follow the [hosting guides](hosting/README.md). This page covers a private test server for resource development. [Host your server](developers/host-your-server.md) has the developer's summary of the data folder, grants and console.

The dedicated server runs independently of the game and accepts connections when empty. It runs on Windows x64 and Ubuntu x64 and needs no game, GPU or launcher. These public sources do not include its implementation: use the official server package from the [server releases](https://github.com/PlaySixM/server/releases) or downloads.sixm.win.

For a private smoke test, extract the server package into its own directory and start it with an unused port, bound to loopback so that only this computer can connect: `./start.sh --address 127.0.0.1 --port 30199 --no-update` on Linux, `.\start.ps1 -Address 127.0.0.1 -Port 30199 -NoUpdate` on Windows. The first start writes `sixm-data/` next to the server folder, creates the TLS identity and prints the join block with the TLS key, which the launcher needs to add the server.

Keep the data directory, database and TLS identity across restarts and back them up before upgrades. Never distribute the TLS private key with a client. A local-only listener cannot accept internet clients.

Server Lua resources load from the data directory's `resources/` folder. Request capabilities in a resource manifest and grant each resource only the permissions it needs in `gameplay.toml` ([configuration](hosting/configuration.md)). After you change a resource's files, `resource ensure <id>` in the console reloads it without a restart. `resource watch on` restarts a resource on every save, and `[development] watch_resources = true` in `gameplay.toml` turns that on at start. Grant changes still need a restart. Browser views have a separate permission layer. The dedicated server does not simulate a game client or render vehicles.
