# Send your pages to players

A resource can ship its own in-game pages (a shop, a phone app, a job board) and the server sends
them to every player who joins. Players install nothing. This is the SixM counterpart of FiveM
streaming a resource's NUI files. It covers pages and the files they use, never game assets.

**Version:** SixM 0.2.39, which is being tested. The published 0.2.38 server ignores `[client]`,
and no released game client shows server-sent pages yet ([Not yet](#not-yet)).

## Declare the pages

Put each page in a folder inside the resource and list the folders in `resource.toml`:

```toml
[resource]
id = "acme.shop"
version = "1.0.0"
scripts = ["main.lua"]
permissions = ["ui.methods", "ui.events"]

[client]
ui = ["ui/shop"]          # up to 4 page folders
```

Each folder is a UI page as described in the [UI guide](ui-pages.md): a `manifest.json`
and the files it uses.

```json
{
  "id": "acme-shop",
  "version": "1.0.0",
  "title": "Shop",
  "entry": "index.html",
  "permissions": ["app.call:acme.shop.*", "app.events:acme.shop.*", "ui.focus"],
  "sixm": { "kind": "panel", "hotkey": "F7" }
}
```

That's all. Start the server and it prints `{"event":"content","pages":1,"bytes":...}`.

## What happens when a player joins

1. After login, the server sends a short list of its pages: id, resource, version and a digest.
2. The player's client downloads what it does not have. Files are addressed by SHA-256, so a page
   that did not change since the last visit, or that another server also sends, downloads nothing.
3. Every file is checked against its hash. A page is shown only once all its files have passed.
   One file that does not match and the page is left out, with the reason in the client's log.
4. The page runs in its own sandbox, like any community page: no network, no file access, and
   only the permissions below.

When you restart a resource (or hot reload saves a file), players already in the server get the
new page list and download only the files that changed.

## Rules

The server checks these at start and `sixm-server --check-resources` reports them with the file
name. A resource whose pages break a rule still runs; only its pages are not sent.

| Rule | Limit |
|---|---|
| Pages per resource | 4 |
| Pages per server | 16 |
| Size of one resource's pages together | 4 MiB |
| Size of all pages on the server | 32 MiB |
| Files per page | 512 |
| File types | `.html .htm .css .js .mjs .json .map .png .jpg .jpeg .gif .webp .svg .ico .woff .woff2 .ttf .otf .mp3 .ogg .wav .webm .mp4 .txt` |
| File and folder names | letters, digits, `. _ -`; no hidden names (starting with `.`); at most 8 folders deep; no links |
| Page id (`manifest.json` `id`) | 1-40 of `a-z 0-9 -`; not one of SixM's own (`hud`, `menus`, `notifications`, `character`, `bank`, `inventory`, `online`, `freeroam`, `creator`, `launcher`, `sixm`); unique on the server |
| Permissions | only `app.call:<resource>.*`, `app.events:<resource>.*` (with your resource id) and `ui.focus` |
| `sixm.domain` | not `menus` or `hud`: a server's page never shares a sandbox with SixM's interface |

The permission rule means a server's page can call its own resource's methods and receive its
events, and nothing else. It can't move a player's money through the bank page's methods, for
example; your Lua code decides what the page may do.

## Players' side

Downloaded files are kept by hash in the client's content cache (`--content-cache <folder>`), with
each page laid out under `pages/<digest>/<id>/`. Deleting the cache is always safe: pages download
again on the next join.

## How it works (protocol)

A client that can store pages says so when it connects (`contentCapability`). After login the
server sends the `content.index` event:

```json
{"t":"event","name":"content.index","script":false,"data":{"pages":[
  {"id":"acme-shop","resource":"acme.shop","version":"1.0.0","digest":"<sha256>","files":4,"bytes":200213}]}}
```

The digest is the SHA-256 of the page's file list, `{"id":...,"version":...,"files":[[path, sha256,
size], ...]}`, which the client fetches like any file. Two records carry files:

| Record | From | Fields |
|---|---|---|
| `fetch` | client | session, request, offset, SHA-256 (64 hex digits) |
| `blob` | server | session, request, status (0 ok, 1 not found, 2 busy, 3 bad offset), total size, offset, up to 60000 bytes |

A client keeps at most 4 requests open. The server answers at most 64 requests and 16 MiB a
second per player; past that it answers "busy" and the client waits 250 ms. Past 256 requests in
a second, it closes the connection. A client or server without the capability never sees these
records, so older clients join exactly as before.

## Not yet

- Client-side Lua scripts (`[client] scripts`): refused with a message for now.
- Game assets (models, textures, maps): not sent, by design.

- **Showing the pages in the game.** The server side and the download are in SixM 0.2.39 and are
  tested with the headless client's `--content-cache`. The published 0.2.38 server does not have
  them: it logs `unknown key 'client' in resource.toml (ignored)` and sends nothing. The in-game display arrives in a later game
  client: until then, players' games don't ask for the page list and join exactly as before.
