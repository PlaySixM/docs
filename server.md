# Development server

To host a server for other players, follow the [hosting guides](hosting/README.md). This page covers a private test server for resource development.

The dedicated server runs independently of the game and accepts connections when empty. It runs on Windows x64 and Ubuntu x64 and needs no game, GPU or launcher. These public sources do not include its implementation: use an approved server package.

For a private smoke test, unpack the server package into its own directory and run setup with a test data directory and an unused port. Bind it to loopback (`--address 127.0.0.1` with `start.sh`, `-Address 127.0.0.1` with `start.ps1`) so that only this computer can connect. Setup prints the TLS pin, which the launcher needs to add the server.

Keep the data directory, database and TLS identity across restarts and back them up before upgrades. Never distribute the TLS private key with a client. A local-only listener cannot accept internet clients.

Server Lua resources load from the data directory's `resources/` folder. Request capabilities in a resource manifest and grant each resource only the permissions it needs in `gameplay.toml` ([configuration](hosting/configuration.md)). After you change a resource's files, `resource ensure <id>` in the console reloads it without a restart. Browser views have a separate permission layer. The dedicated server does not simulate a game client or render vehicles.
