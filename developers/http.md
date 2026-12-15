# Outbound HTTP for resources (`msix.http`)

Server resources can call external backends over HTTPS: a roleplay framework's Node.js API, a
website, a Discord bridge, a payment or ban service. The request runs on a worker thread, never on
the server tick, and the response comes back to the resource that asked for it. New in SixM 0.2.40.

| Function | Returns |
|---|---|
| `msix.http.request{url, method, headers, body \| json, timeout_ms, max_redirects}` | The request id (an integer). Raises an error at once when the URL is not allowed or an option is invalid |
| `msix.http.result(id)` | The response once it has arrived, `nil` before. Collected once |
| `msix.http.poll()` | Every response of this resource that has arrived (a list, oldest first), collected |
| `msix.http.cancel(id)` | `true` when the request was pending (its response is never delivered) |
| `msix.http.allowed(url)` | `true` when the operator's allow list lets this resource reach `url` |

All five need the permission `http.request`. The event `http.response` `{id, resource}` says that a
response has arrived; only the resource that made the request can collect it.

- **Where it runs.** The SixM dedicated server 0.2.40 and later, Windows and Linux.
- **Contract.** The [SDK](https://github.com/PlaySixM/sdk)'s `api/gameplay.json` and the
  [`msix.http` reference](../reference/msix.http.md).
- **Example.** [example.backend](https://github.com/PlaySixM/resources/tree/main/resources/example.backend),
  with offline tests.

---

## 1. Quick start

The resource asks for the permission:

```toml
# resources/acme.core/resource.toml
[resource]
id = "acme.core"
name = "Acme core"
version = "1.0.0"
scripts = ["main.lua"]
permissions = ["http.request", "commands.register"]
```

The server operator grants it and names what it may reach:

```toml
# gameplay.toml
[grants]
"acme.core" = ["http.request", "commands.register"]

[http.resources."acme.core"]
allow = [{ url = "https://backend.internal:8443/api/", private = true }]
headers = { Authorization = { env = "ACME_API_TOKEN" } }   # added by the server; the script never sees it
```

The resource makes requests and gets each response in a callback:

```lua
local pending = {}  -- request id -> callback

local function http(options, callback)
  local id = msix.http.request(options)   -- raises an error when the URL is not allowed
  pending[id] = callback
  return id
end

msix.on("http.response", function(e, info)
  if info.source ~= "host" or e.resource ~= msix.resource.id then return end
  local callback = pending[e.id]
  local response = callback and msix.http.result(e.id)
  if not response then return end
  pending[e.id] = nil
  callback(response)
end)

http({url = "https://backend.internal:8443/api/characters/42"}, function(r)
  if r.ok then
    msix.log.info("character " .. r.json.name .. " has " .. r.json.cash)
  else
    msix.log.warn("backend: " .. (r.error or ("HTTP " .. r.status)))
  end
end)

http({url = "https://backend.internal:8443/api/events", method = "POST", json = {kind = "login", session = "s1"}},
     function(r) if not r.ok then msix.log.warn("event not stored: " .. (r.error or r.status)) end end)
```

Copy the helper into your resource as it is; [example.backend](https://github.com/PlaySixM/resources/blob/main/resources/example.backend/main.lua)
uses it too. Without the event, a timer can collect responses with `msix.http.poll()`.

---

## 2. Requests

`msix.http.request(options)`:

| Option | Default | |
|---|---|---|
| `url` | required | `https://host[:port]/path?query`. `http://` only for private targets the operator names (section 4) |
| `method` | `"GET"` | `GET`, `HEAD`, `POST`, `PUT`, `PATCH`, `DELETE`, `OPTIONS` (any case) |
| `headers` | `{}` | `{["X-Name"] = "value"}`: at most 32 headers, 16 KiB together, values without line breaks |
| `body` | none | A string, sent as it is. Set `Content-Type` yourself |
| `json` | none | A table, sent as JSON with `Content-Type: application/json`. Give `body` or `json`, not both |
| `timeout_ms` | `[http] timeout_ms` (10000) | The whole request, redirects included: 100 to `max_timeout_ms` (30000) |
| `max_redirects` | `[http] max_redirects` (3) | 0 to the operator's maximum. 0 returns a 3xx response as it is |

- `GET` and `HEAD` have no body. A body is at most `max_request_bytes` (256 KiB).
- The server sets `Host`, `Content-Length` and `Connection: close` itself. A resource cannot set
  those, `Transfer-Encoding`, `Upgrade`, `TE`, `Trailer`, `Expect`, `Keep-Alive` or `Proxy-*`.
- Without your own, the server sends `User-Agent: SixM-Server (resource <id>)`, `Accept: */*` and
  `Accept-Encoding: identity`.
- Unknown options are refused, so a misspelt option name fails loudly.

---

## 3. Responses

`msix.http.result(id)` and the entries of `msix.http.poll()`:

| Field | |
|---|---|
| `id` | The request id |
| `ok` | `true` for a 2xx response without an error |
| `status` | The HTTP status; `0` when no response arrived |
| `headers` | `{["content-type"] = "..."}`: names in lower case; repeated headers joined with `", "` (`set-cookie` with a line break) |
| `body` | The body as a string (any bytes) |
| `json` | The parsed body, when `Content-Type` says JSON, the body parses and it is at most 256 KiB |
| `code`, `error` | Only on failure: a code (below) and a sentence for the log |
| `url` | The URL that answered (after redirects) |
| `redirects` | Redirects followed |
| `duration_ms` | Time from the start of the request |

A 4xx or 5xx answer is a response (`ok = false`, `status` set, no `code`). These codes mean that no
usable response arrived:

| `code` | Meaning |
|---|---|
| `blocked` | The host resolves to an address the entry does not allow (section 4) |
| `dns` | The host name cannot be resolved |
| `connect` | No connection could be made |
| `tls` | The certificate is not trusted, has another name, or the handshake failed |
| `timeout` | No complete response within `timeout_ms` |
| `too_large` | The body is over `max_response_bytes` (512 KiB), or the headers over 64 KiB |
| `redirect_blocked` | A redirect to a URL off the allow list, or from `https://` to `http://` |
| `protocol` | The server did not answer with valid HTTP/1.x |
| `cancelled` | Not delivered: `msix.http.cancel`, or the server is stopping |

A response waits up to 60 seconds to be collected (at most 256 per resource), then it is dropped. A
resource that stops or restarts never receives responses to the requests it made before.

### Errors at the call

`msix.http.request` raises a Lua error at once, and sends nothing, when:

| Message starts with | |
|---|---|
| `not_allowed:` | The URL is not in the allow list for this resource (or the list is empty) |
| `closed:` | The server is an official realm and the operator has not opened outbound HTTP |
| `busy:` | `max_in_flight` requests of this resource are already running |
| `rate_limited:` | More than `requests_per_second` (bursts of `request_burst`) |
| `too_large:` | The body is over `max_request_bytes` |
| `msix.http.request: ...` | An invalid option: the message names it |
| `... requires permission 'http.request'` | The resource did not request it, or the operator did not grant it |

```lua
local ok, err = pcall(msix.http.request, {url = url})
if not ok and tostring(err):find("busy:", 1, true) then
  -- try again from a timer
end
```

---

## 4. Operator configuration

Nothing is reachable until the operator lists it. `gameplay.toml`:

```toml
[http]
allow = [                                     # every resource granted http.request
  "https://api.example.com/v1/",
]
# timeout_ms = 10000            # default per request (100-120000, at most max_timeout_ms)
# max_timeout_ms = 30000        # the most a resource may ask for (1000-120000)
# max_in_flight = 4             # requests running at once, per resource (1-64)
# requests_per_second = 10      # per resource (0.01-1000), with bursts of
# request_burst = 20            #   (1-10000)
# max_request_bytes = 262144    # request body (0-786432)
# max_response_bytes = 524288   # response body (1024-786432)
# max_redirects = 3             # (0-5)
# workers = 4                   # threads for all requests (1-32), started on the first request
# ca_file = "certs/internal-ca.pem"   # also trust this CA (PEM), for a backend with a private CA
# allow_on_official_realm = false

[http.resources."acme.core"]          # one resource only: added to [http] allow
allow = [
  { url = "https://backend.internal:8443/api/", private = true },   # a name that resolves to a private address
  "http://127.0.0.1:3000",                                           # plain HTTP to a loopback address
]
headers = { Authorization = { env = "ACME_API_TOKEN" }, "X-Api-Key" = { file = "secrets/acme.key" } }
```

**Allow entries** are URL prefixes:

| Entry | Covers |
|---|---|
| `"https://api.example.com"` | Every path on that origin |
| `"https://api.example.com/v1/"` | Paths below `/v1/` |
| `"https://api.example.com/v1"` | `/v1` itself and paths below `/v1/` (not `/v10`) |
| `{ url = "https://db.internal", private = true }` | The origin, and the name may resolve to a private or loopback address |

Scheme, host and port must match exactly: `https://api.example.com` does not cover
`http://api.example.com`, `https://api.example.com:8443` or `https://sub.api.example.com`.

**Plain `http://`** is accepted only for a target the operator names as private: `localhost`, a
loopback or private IP address (`127.0.0.1`, `10.0.0.5`, `[::1]`), or a host name with
`private = true`. Even then, every address the name resolves to must be private: plain text never
leaves for the internet.

**Headers** in `[http.resources."<id>"]` are added by the server to every request of that resource.
They replace a header of the same name the script sets, never appear in Lua, in logs or in errors,
and are dropped when a redirect leaves the origin. A value is a string, `{ env = "NAME" }` (an
environment variable) or `{ file = "path" }` (the file's content, trimmed; relative to
`gameplay.toml`), so the secret need not be in `gameplay.toml`. A missing variable or file stops
the server at startup.

A resource can also read a token from its configuration (`msix.config`, which `[resource_config."<id>"]`
overrides) and set the header itself. Prefer server-added headers: the script cannot log or leak
what it never sees.

**A malformed `[http]` section stops the server at startup** with a message naming the key, and so
do misspelt keys (`alow`), plain `http://` to a public host and unreadable secret files. The server
logs `http_ready` with the number of targets when `[http]` is present.

**Official realm.** With `[online] realm = "official"` every request is refused (`closed:`) unless
`[http] allow_on_official_realm = true`, in the same way an official realm closes hot reload and
resource changes while it runs.

---

## 5. Security model

- **Deny by default.** No permission, no request; with the permission, only the URLs the operator
  lists. A per-resource entry belongs to that resource alone.
- **The address is checked, not just the name (SSRF).** The client resolves the host, checks every
  address, and connects only to an address it checked (no second lookup, so DNS rebinding between
  the check and the connection does not work). A name that resolves to a loopback or private
  address (RFC 1918, 100.64/10, fc00::/7) needs `private = true` on its entry. Link-local and cloud
  metadata addresses (169.254.0.0/16, 169.254.169.254, 100.100.100.200, fd00:ec2::254) are reachable
  only through an entry that is that exact IP address. Unspecified, multicast, broadcast,
  documentation and other reserved addresses are never reachable. IPv4-mapped, NAT64 and 6to4 IPv6
  addresses are judged by the IPv4 address inside. No proxy settings are read.
- **One reading of every URL.** URLs with user info, fragments, spaces, non-ASCII or control bytes,
  backslashes, numeric hosts other than a dotted quad (`127.1`, `0x7f.0.0.1`, `2130706433`),
  `.`/`..` path segments and encoded `/`, `\` or NUL in the path are refused, so neither the
  resolver nor the backend can read a URL differently from the allow-list check.
- **TLS is always verified.** `https://` checks the certificate chain against the operating
  system's trusted roots (plus `ca_file`) and the host name (or IP address); TLS 1.2 or later. There
  is no option to turn it off.
- **Redirects** are followed only to URLs the same allow list covers, never from `https://` to
  `http://`, at most `max_redirects` times; each target goes through the same address check.
  `Authorization`, `Cookie` and the server-added headers are dropped when a redirect leaves the origin.
  303 (and 301/302 after a POST) continue as GET without the body.
- **The tick never waits.** Requests run on `workers` threads. Responses are handed to Lua on the
  server tick. Name lookups, connections, TLS handshakes and reads all count against `timeout_ms`;
  a slow server (one byte at a time) is cut off at the deadline. Stopping the server cancels
  requests in flight.
- **Limits.** Per resource: requests in flight, requests per second, request body size. Per
  response: body size, 64 KiB of headers (100 fields), the time limit. The server keeps at most
  1024 requests in flight in all.
- **Isolation.** A response goes only to the resource that asked, and only while that run of the
  resource lasts. Another resource cannot collect it (`msix.http.result` returns `nil`). Any resource
  can see that an `http.response` event happened (its id and resource), never its contents.
  Resources can emit an event called `http.response` themselves, so check `info.source == "host"`.
- **Logs.** Failures are logged as `http_request_failed` with the resource, method, origin and path
  (no query string, no headers, no body), at most one line per second and resource.
- **Treat responses as untrusted input**, like data from players: check types and sizes before you
  pay out, store or show anything.

---

## 6. Testing a resource offline

`sixm-server --test-resource <folder>` and the SDK's `lua5.4 sixm_test.lua <folder>` (see [API reference, Testing](api-reference.md#testing))
fakes the backend:

```lua
test("a link posts JSON and tells the player", function(s)
  s:player({session = "s1", name = "Ada"})
  s:http("https://api.example.com/v1/", function(req)
    test.eq(req.json, {session = "s1", code = "ABC123"})
    return {status = 200, json = {linked = true, name = "ada_rp"}}
  end)
  s:command("backend-link", {"s1", "ABC123"})
  s:advance(0)                                   -- responses arrive on the next advance
  test.eq(s:messages({kind = "notify"})[1].text, "Linked to ada_rp.")
end)
```

| Call | Does |
|---|---|
| `s:http(prefix, handler)` | Requests whose URL starts with `prefix` go to `handler(request)`; `request = {id, url, method, headers, body, json}`. Return `{status, body, json, headers}` or a failure `{code = "timeout", error = "..."}`. URLs without a route are refused with `not_allowed:` |
| `s:http_flush()` | Delivers the responses now (`s:advance` does it too) |
| `s:http_requests()` | The requests made, in order |
