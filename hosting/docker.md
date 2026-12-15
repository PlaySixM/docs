# Host a SixM server with Docker

> **Status.** The Docker image `ghcr.io/playsixm/sixm-server` is not published yet, so the commands
> on this page do not work yet. Until it is, use the [Linux installer](linux.md),
> [Pterodactyl](pterodactyl.md) or [Windows](windows.md). This page describes the image as it will
> be published.

The image `ghcr.io/playsixm/sixm-server` holds the Linux server artifact on Ubuntu 24.04. It runs as
user 1000, keeps the world in the `/data` volume and is configured with environment variables.
Any x64 Linux host with Docker runs it, also one whose glibc is too old for the server itself.

## One command

```sh
docker run -d --name sixm --init -i --restart unless-stopped -p 30122:30122 \
    -v sixm-data:/data -e SIXM_NAME="Marina Friends" ghcr.io/playsixm/sixm-server
docker logs sixm | grep -A9 "is up"
```

The log shows what players enter in the launcher. A container cannot see the host's public
address: set `SIXM_PUBLIC_ADDRESS` to have it printed.

## Compose

Save this as `compose.yaml`, edit the name, then run the commands below:

```yaml
services:
  sixm:
    image: ghcr.io/playsixm/sixm-server:latest
    container_name: sixm
    restart: unless-stopped
    init: true
    stdin_open: true
    stop_grace_period: 45s
    ports:
      - "30122:30122/tcp"
    environment:
      SIXM_NAME: "My SixM server"
      SIXM_MAX_PLAYERS: "16"
      # SIXM_PUBLIC_ADDRESS: "203.0.113.10"   # shown to players in the join block
      # SIXM_PUBLIC_PORT: "30130"             # when the host port above is not 30122
    volumes:
      - sixm-data:/data

volumes:
  sixm-data:
```


```sh
docker compose up -d
docker compose logs sixm | grep -A9 "is up"
```

## Settings

| Variable | Default | Meaning |
|---|---|---|
| `SIXM_NAME` | My SixM server | 1 to 64 characters |
| `SIXM_DESCRIPTION` | the freeroam description | Up to 240 characters |
| `SIXM_MAX_PLAYERS` | 16 | 1 to 64 |
| `SIXM_PUBLIC_ADDRESS` | none | The address shown in the join block |
| `SIXM_PUBLIC_PORT` | 30122 | The host port, when you publish another one (`-p 30130:30122`) |
| `SIXM_REGISTRATION_ID`, `SIXM_REGISTRATION_KEY` | none | A sixm.win registration, so the launcher lists the server ([Registration](registration.md)) |

These are written to `server.toml` at every start. Everything else is in the volume:
`docker run --rm -it -v sixm-data:/data ubuntu:24.04 bash`, or a bind mount (`-v ./sixm-data:/data`,
owned by uid 1000), then `docker restart sixm`.

## Console

```sh
docker attach --sig-proxy=false sixm
```

Type `help`, `players`, `operator set YourName owner`. Ctrl+C leaves the console; the server keeps
running. (Without `--sig-proxy=false`, Ctrl+C stops the server.)

## Update

```sh
docker compose pull && docker compose up -d
```

or `docker pull ghcr.io/playsixm/sixm-server` and recreate the container. The server inside the
image never updates itself: the tag decides the version. Pin one with
`ghcr.io/playsixm/sixm-server:0.2.40`. The world and its TLS key stay in the volume.

## Health and stop

The image's health check confirms the server listens on its port. `docker exec sixm
/opt/sixm-server/status.sh` sends a pinned status query and prints the players. `docker stop`
saves every session first (allow 45 seconds: compose sets `stop_grace_period`).

More: [Linux](linux.md) · [Pterodactyl](pterodactyl.md) · [configuration reference](configuration.md)
