# docker-bind9

[![Build & Publish Docker Image](https://github.com/cachamber/docker-bind9/actions/workflows/docker-build.yml/badge.svg)](https://github.com/cachamber/docker-bind9/actions/workflows/docker-build.yml)
[![Update Changelog](https://github.com/cachamber/docker-bind9/actions/workflows/changelog.yml/badge.svg)](https://github.com/cachamber/docker-bind9/actions/workflows/changelog.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

Lightweight multi-architecture (`linux/amd64`, `linux/arm64`) **BIND9** Docker container built on [`ghcr.io/linuxserver/baseimage-alpine:3.25`](https://github.com/linuxserver/docker-baseimage-alpine) with s6-overlay process management and custom [LinuxServer container branding](https://docs.linuxserver.io/general/container-branding/).

## Included Packages

- `bind` — ISC BIND9 DNS server (`named`)
- `bind-tools` — `dig`, `host`, `nslookup`, `rndc`, etc.
- `bind-plugins` — BIND9 dynamically loadable plugins
- `bind-dnssec-tools` — DNSSEC signing and key management utilities

## Quick Start

### Docker Compose

See [examples/compose.yml](examples/compose.yml) and [examples/named.conf](examples/named.conf).

```yaml
services:
  bind:
    image: ghcr.io/cachamber/docker-bind9:latest
    container_name: bind
    environment:
      - TZ=UTC
      - PUID=1000
      - PGID=1000
    volumes:
      - ./config:/config
      - ./log:/log
      - /etc/localtime:/etc/localtime:ro
    ports:
      - "53:53/tcp"
      - "53:53/udp"
      - "953:953/tcp"
      - "5353:5353/tcp"
    restart: unless-stopped
```

```bash
mkdir -p config log
# Place your named.conf (and any zone files) in ./config
docker compose up -d
```

### Docker CLI

```bash
docker run -d \
  --name bind \
  -e TZ=UTC \
  -e PUID=1000 \
  -e PGID=1000 \
  -v /path/to/config:/config \
  -v /path/to/log:/log \
  -p 53:53/tcp \
  -p 53:53/udp \
  -p 953:953/tcp \
  -p 5353:5353/tcp \
  --restart unless-stopped \
  ghcr.io/cachamber/docker-bind9:latest
```

## Configuration

### Environment Variables

| Variable | Default | Description |
| --- | --- | --- |
| `PUID` | `911` | User ID that `named` (`abc`) runs as |
| `PGID` | `911` | Group ID that `named` (`abc`) runs as |
| `TZ` | `UTC` | Container timezone (e.g., `America/Chicago`) |

### Volumes

| Container Path | Description |
| --- | --- |
| `/config` | Configuration directory containing `named.conf`, zone files, and keys |
| `/log` | Directory for BIND9 log files |

> **Permissions:** `named` runs in the foreground as the `abc` user mapped to `PUID:PGID`. Ensure both `/config` (BIND9 checks write access on its configured `directory`) and `/log` are writable by that UID/GID.

### Exposed Ports

| Port | Protocol | Purpose |
| --- | --- | --- |
| `53` | TCP / UDP | Standard DNS queries and zone transfers |
| `953` | TCP | RNDC remote control channel |
| `5353` | TCP | Optional alternate / mDNS / custom listener port |

## Custom Branding

Container startup logs use custom branding at [`root/etc/s6-overlay/s6-rc.d/init-adduser/branding`](root/etc/s6-overlay/s6-rc.d/init-adduser/branding), following the [LinuxServer Container Branding guide](https://docs.linuxserver.io/general/container-branding/).

## Building Locally

Single-architecture build:

```bash
docker build \
  --build-arg BUILD_DATE="$(date -u +%Y-%m-%d)" \
  --build-arg VERSION="dev" \
  -t docker-bind9:local .
```

Multi-architecture build with Buildx:

```bash
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  --build-arg BUILD_DATE="$(date -u +%Y-%m-%d)" \
  --build-arg VERSION="dev" \
  -t ghcr.io/cachamber/docker-bind9:dev .
```

## CI/CD & Changelog

- **Image builds:** [`.github/workflows/docker-build.yml`](.github/workflows/docker-build.yml) smoke-tests the image against a minimal authoritative zone, then builds and pushes `linux/amd64` and `linux/arm64` images to GitHub Container Registry (`ghcr.io/cachamber/docker-bind9`) on pushes to `main`, version tags (`v*`), manual dispatch, and a weekly Monday schedule (for Alpine/BIND9 security updates).
- **Changelog:** [`.github/workflows/changelog.yml`](.github/workflows/changelog.yml) runs [`git-cliff`](https://git-cliff.org/) using [`cliff.toml`](cliff.toml) on pushes to `main` and version tags (`v*`), automatically updating and committing [CHANGELOG.md](CHANGELOG.md).

Please follow [Conventional Commits](https://www.conventionalcommits.org/) (e.g., `feat:`, `fix:`, `docs:`, `chore:`) so generated changelog entries stay well organized.

## Versioning & Releases

Push a semantic version tag to publish versioned container tags and update the changelog:

```bash
git tag v1.0.0
git push origin v1.0.0
```

## License

[MIT](LICENSE)
