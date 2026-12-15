# Register a server on sixm.win (listing in the launcher)

A community server is joinable as soon as it runs: players add it with the address, port and TLS
key from its join block. To appear in the launcher's **server list**, it also needs a registration
on sixm.win. From SixM 0.2.40 the server itself sends the website a heartbeat every 30 seconds.
No agent, Python or management API is needed.

## How it works

1. On https://sixm.win/developers, **Create a server**. With **Directory visibility: Public** the
   launcher lists it. The website shows a **registration ID** (`srv_` and 24 characters) and a
   **registration key** (`sm1_` and 43 characters). The key is shown once. **Security > Rotate key**
   makes a new one.
2. Save both on the host:

   | Install | Command |
   |---|---|
   | Linux installer | `sudo sixm register` (asks for the ID and the key) |
   | Archive on Linux | `./start.sh --register --configure` |
   | Windows | double-click `register.cmd` |
   | Pterodactyl | Startup tab: **Registration ID** and **Registration Key**, then **Restart** |
   | Docker | `SIXM_REGISTRATION_ID` and `SIXM_REGISTRATION_KEY` in the environment |

   They are saved in `sixm-data/state/registration.json`. A running server picks them up within
   seconds, without a restart. `--unregister` (`sudo sixm unregister`) removes them.

   On a new Linux install you can register at once. Pass the key through the environment, never on
   the command line:

   ```sh
   curl -fsSL https://downloads.sixm.win/server/install.sh | sudo SIXM_REGISTRATION_KEY=sm1_... bash -s -- --registration srv_...
   ```
3. Every 30 seconds the server posts a heartbeat to `https://auth.sixm.win` with its player count,
   capacity, version, game port and TLS pin. The website then shows it **online**. It records the
   address the heartbeat came from. Every 10 minutes it checks that it can open a TCP connection to
   that address and port.
4. The launcher lists a server when all of these are true:
   - it is public;
   - its last heartbeat is less than 90 seconds old;
   - the website knows its public IPv4 address, port and TLS pin;
   - the TCP check did not fail.

   The listing carries the address, port and pin, so players join it with one click.
5. The answer to each heartbeat carries the website team. The server makes them its `website`
   [operators](operators.md), so the registration's owner becomes the server's owner with no
   console command.

The server writes what happened to `sixm-data/state/registration-status.json`. The `registration`
console command prints it, and so does the start, after the join block. Errors are also printed
as `{"event":"registration","state":"error",...}` lines.

## Check it: the doctor

| Install | Command |
|---|---|
| Linux installer | `sudo sixm doctor` |
| Archive on Linux | `./doctor.sh` |
| Windows | double-click `doctor.cmd` |
| Pterodactyl | the console after each start, and the `registration` console command |

The doctor checks, in order:

1. the version;
2. the settings (a server on `127.0.0.1` is unreachable and sends no heartbeat);
3. the TLS key, and whether the server is running;
4. the host firewall (ufw, firewalld or Windows Firewall);
5. HTTPS to the account service, and the clock;
6. the registration and the last heartbeat;
7. the website's TCP check of the game port;
8. whether the launcher lists the server.

It ends with numbered next steps.

## "Unverified" / "Never connected" on the website

The website never received a heartbeat with this registration's key. Check these in order:

| Cause | Fix |
|---|---|
| The server is 0.2.38 or older: it has no built-in heartbeat | Update: `sudo sixm update`; Windows and Pterodactyl update at every start |
| The ID and key were never saved on the host | See step 2 above |
| Wrong or old key (the log says "does not accept this registration key", HTTP 401) | Copy both again. If the key is lost, use **Rotate key** and register again |
| The server listens on 127.0.0.1 | `sudo sixm set address 0.0.0.0` / `--address 0.0.0.0` |
| No outgoing HTTPS from the host (the log says "cannot reach https://auth.sixm.win") | Allow TCP 443 outbound and check DNS |
| The clock is more than a minute off ("clock" in the log) | Turn on time sync (`sudo timedatectl set-ntp true`) |
| Two servers with one key ("newer heartbeat with this key", HTTP 409) | One registration per server |

## Online but not listed

The doctor and the server page on sixm.win name the reason:

| Reason | Fix |
|---|---|
| Visibility is private | Set **Directory visibility: Public** on the server's page |
| "could not connect to <address>:<port>" | The game port is closed from the internet. Allow TCP in the provider's firewall (security group) and in ufw or Windows Firewall. At home, forward the TCP port on the router. Under carrier-grade NAT, use a VPS |
| "heartbeats do not come from a public IPv4 address" | The host has no public IPv4 (IPv6-only, or CGNAT). Use a host with a public IPv4 address |
| "update the server to 0.2.39 or newer" | The heartbeat did not report a port and TLS pin. Update the server (0.2.40 is the first published version that sends them) |

Servers before 0.2.40 cannot send the heartbeat: update them. The public listing carries the
address the heartbeat came from, never the join details an owner types on the website.
