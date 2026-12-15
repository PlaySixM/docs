# Getting started for script developers

SixM resources are folders of server-side Lua 5.4 with a manifest, `resource.toml`. A resource
registers commands, listens to events, keeps data in a store, serves the pages players use, and
calls the server's gameplay services for characters, money, items, shops and property. It runs in
its own sandbox and can use only the permissions the server owner grants it.

**Fastest start:** the [quickstart](../developers/quickstart.md) runs a resource on a local server
with test logins in about five minutes, on Windows or Linux.

What you need:

- **A SixM server package** (0.2.38 or later), to run the tools and a test server. The
  [Getting started for server hosts](server-hosts.md) page installs one. The tools need no game,
  account or database.
- **An editor with the SixM annotations.** Clone the [SDK](https://github.com/PlaySixM/sdk) and
  follow its [editor setup](https://github.com/PlaySixM/sdk#editor-setup-vs-code): VS Code then
  completes every `msix.*` function and shows its permission and errors.
- Optional: **Lua 5.4**, to run your tests in CI without a server.

## The loop

```text
sixm-server --new-resource acme.taxi --dir resources --ui    # scaffold a resource, with a page
sixm-server --test-resource resources/acme.taxi              # run its offline tests (test.lua)
sixm-server --check-resources resources                      # manifests, dependencies, syntax, grants
```

Then, in the running server's console:

```text
resource refresh            # find the new folder
resource ensure acme.taxi   # start it, or restart it
resource watch on           # restart it on every save
```

[Create your first resource](../developers/first-resource.md) walks through all of it in about
ten minutes.

## Five things to know

1. **Server only, for now.** Resources run on the server. There are no client scripts yet;
   players act through commands and pages, and the server tells the game what happened.
2. **Identity comes from the connection.** A player command gets the caller's own session as its
   first argument, a page method reads its caller from `msix.ui.call()`. Never trust an id a
   player typed or a page sent.
3. **Permissions are default-deny.** List what you need in `resource.toml`; the owner grants it in
   `gameplay.toml [grants]`. A call without the permission raises an error that names it.
4. **No loops that wait.** Use `msix.timer.every` instead of `while true do Wait() end`. Each call
   has a time, instruction and memory budget: [Performance and limits](../developers/performance.md).
5. **Money and items go through services.** `msix.economy.*`, `msix.shops.purchase` and
   `msix.inventory.*` keep balances consistent, and a `request_key` makes a retry harmless.

## Where to go next

| To | Read |
|---|---|
| Understand the pieces | The [scripting manual](../developers/README.md) |
| Look up a function | The [scripting reference](../reference/README.md) |
| Copy a working pattern | The [cookbook](../cookbook/README.md) |
| Map FiveM habits to SixM | [Coming from FiveM](../developers/from-fivem.md) |
| Work with Claude Code, Cursor, Copilot or Codex | [Using a coding agent](../developers/coding-agents.md) |
