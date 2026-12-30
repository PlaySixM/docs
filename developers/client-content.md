# Send your pages to players

A resource can ship its own in-game pages (a shop, a phone app, a job board) and the server sends
them to every player who joins. Players install nothing. This is the SixM counterpart of FiveM
streaming a resource's NUI files. It covers pages and the files they use, never game assets.

**Version:** SixM 0.2.40. Pages open over the game for every player on the server, and their
buttons call your resource's Lua. The 0.2.38 server ignores `[client]` with a warning; players'
launchers update themselves to 0.2.40.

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
  "sixm": { "kind": "panel", "hotkey": "F3" }
}
```

Start the server and it prints `{"event":"content","pages":1,"bytes":...}`.

## Scripts and methods

Two mistakes leave a page drawn on screen but dead: clicks and keys seem to go nowhere and nothing
reaches your Lua. The server still sends such a page and prints a `content_warning` line for each
(`sixm-server --check-resources` lists them as warnings); the player's client log says it too.

- **No inline code.** The page runs under the Content-Security-Policy `script-src 'self'`: a
  `<script>` without `src`, or an `onclick="..."` attribute, never runs. Put your code in a `.js`
  file in the page folder and load it with `<script src="shop.js"></script>`. Inline `<style>` is fine.
- **Declare every method in `api.json`.** The page's UI host only lets `msix.request` call methods
  listed in the page folder's `api.json`; any other call fails inside the page before it reaches the
  game. Each method's `permission` names the method itself (no `*`):

```json
{ "methods": { "acme.shop.buy": { "permission": "app.call:acme.shop.buy" } } }
```

Your Lua side registers the same method name with `msix.ui.register_method`. A complete page:

```html
<!-- index.html -->
<script src="/_msix/msix-ui.js"></script>
<button id="buy">Buy</button>
<script src="shop.js"></script>
```

```js
// shop.js
document.getElementById('buy').addEventListener('click', async () => {
  const r = await msix.request('acme.shop.buy', {});
});
```

`sixm-server --new-resource <id> --ui` writes a page that calls one method, with its `api.json` and
the `[client] ui` line in `resource.toml` (0.2.41), so the server sends it to players as generated.
The 0.2.40 generator wrote neither: add both to a page made with it.

From 0.2.47 a resource with a switch of its own can keep its pages back while it is off:

```toml
[client]
ui = ["ui/shop"]
ui_if = "enabled"   # sent only while enabled = true in config.toml (or in the server's [resource_config])
```

And a page that makes sense only in one place can stay out of **F8 > Online > Server Pages** with
`"listed": false` in the `sixm` table of its `manifest.json`. Your resource still opens it with `online.page.open`.
Players on 0.2.46 or older see it in the list all the same.

A page that stayed blank, most likely on Windows 10: from 0.2.48 SixM has a second way to show pages. The player finds it as the
last row of **F8 > Online > Server Pages**: **Pages stay invisible? Show them another way**. If a page still cannot open, the player reads the code `SIXM-UI-1003` and the game goes on
[untested on Windows 10].

## What happens when a player joins

1. After login, the server sends a short list of its pages: id, resource, version and a digest.
2. The player's client downloads what it does not have. Files are addressed by SHA-256, so a page
   that did not change since the last visit, or that another server also sends, downloads nothing.
3. Every file is checked against its hash. A page is shown only once all its files have passed.
   One file that does not match and the page is left out, with the reason in the client's log.
4. The page runs in its own sandbox: a UI host and Windows AppContainer of its own (never SixM's
   menus or HUD), which may read only that page's folder. No network, no other files, and only the
   permissions below. The player's client checks the permissions again before showing the page.
5. The player opens it with its `sixm.hotkey` (ask for F3 or F4; a page gets only F2 to F6. When another
   page has the key, or you ask for F7 to F12, yours gets a free one, and from 0.2.49 End and Delete when all five are taken) or from **F8 > Online > Server Pages** (0.2.46), or sees it at once if it is a `hud`. Your server's `[ui]` profile does not hide it: the
   server sent it, so it is on.

To show a page as soon as somebody joins, send `online.page.open` with `{page = "<its id>"}` on `session.character_activated`: from
0.2.49 the game waits up to a minute for the page and the world. An older one may drop it while it is still loading. The player can always
close the page with Esc.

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
each page laid out under `pages/<digest>/<id>/`. The launcher keeps it in its profile
(`%LOCALAPPDATA%\SixM\Launcher\content`). Deleting the cache is always safe: pages download again
on the next join.

The client's log says what happened to each page: `server page acme-shop (acme.shop) -> page-acme-shop,
F3 opens it` when it is ready, or `server page ... refused: <reason>` (for example a page id that an
installed interface already uses, such as `dealership`, or a permission outside your resource).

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

Players need the 0.2.40 launcher (it updates itself). Older games don't ask for the page list and
join exactly as before.
