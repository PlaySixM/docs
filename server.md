# Community development server

The dedicated server runs independently of the game and accepts connections when empty. The current service runs on Windows x64 and Ubuntu x64. Headless tests exercise server authority, account admission and resources. Obtain a separately authorised dedicated-server package and its matching libraries. These public sources do not include that implementation.

For a private smoke test, unpack the approved server package into its own directory. Copy its matching data preset into a writable test directory. From the directory containing the server binary, use an unused loopback port:

```sh
./sixm-server --data ./test-data --bind 127.0.0.1 --port 30121 --tls required
```

Use the package's production admission settings on an internet-facing server. Give players the verified TLS fingerprint through a trusted channel. Keep the data directory, database, server keys and identity across restarts and back them up before upgrades. Never distribute the TLS private key with a client. A local-only listener cannot accept internet clients.

Server Lua resources load from the configured resources directory. Request capabilities in a resource manifest and grant each resource only its required permissions in the server configuration. Browser views have a distinct permission layer. The dedicated server continues to run without a rendering client. Empty-server persistence is determined by the resource and database policy. It does not simulate a complete game client or render vehicles.
