# Let the server open its port on your router

Players reach a server at home only when the router passes TCP port 30122 on to it. Usually you set that up by hand (port
forwarding). From 0.2.49 the server can ask the router to do it. It is off until you say so, in `gameplay.toml`:

```toml
[network]
upnp = true
```

`--upnp 1` on the command line does the same, `--upnp 0` keeps it off. Many routers have UPnP switched off: look for "UPnP" in the
router's settings. In a data centre, on most VPS and in a container there is no router to ask, and none is needed.

At start the server prints one line that says how it went:

| `{"event":"upnp", "state": ...}` | Means |
|---|---|
| `open` | The port is open. Read the text: when your provider shares one public address between customers, players still cannot get in, and only the provider can change that |
| `failed`, no router answered | UPnP is off in the router, or a firewall on this computer blocks the search. Turn it on, or forward the port by hand |
| `failed`, another device has the port | Something else on your network uses this port on the router. The server leaves it alone: use another port in `server.toml` |
| `closed` | The server stopped and the router closed the port again |

What it does and does not do:

- It opens the one TCP port of this server and nothing else, for an hour at a time, and renews that while it runs. After a crash the
  port closes by itself within the hour (a router that keeps mappings for good keeps it until the next clean stop).
- It speaks only to a router with a private address on your own network, and follows no address that points elsewhere.
- It does not touch the firewall of the computer: Windows asks on the first start whether the server may be reached; say yes.
- When the search finds nothing though UPnP is on, name the router's description yourself:
  `upnp_router = "http://192.168.1.1:5000/rootDesc.xml"` (the address is in the router's manual or a UPnP tool).
