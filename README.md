# Docker FRP

A multi-architecture Docker image for **FRP (Fast Reverse Proxy)** built automatically using GitHub Actions and published to the GitHub Container Registry (GHCR).

This image includes both the **`frps` (server)** and **`frpc` (client)** binaries, giving you the flexibility to use a single image for both roles.

## Supported Architectures

The image is built for the following platforms:
- `linux/amd64`
- `linux/arm64`
- `linux/386`
- `linux/riscv64`

## How to Run

### 1. Run as FRP Server (frps)

By default, the container is configured to run `frps`.

You can run it with a custom configuration mounted into the container:

```bash
docker run -d \
  --name frps \
  --restart always \
  --network host \
  -v /path/to/your/frps.toml:/etc/frp/frps.toml \
  ghcr.io/xiaoxianbuild/docker-frp:latest
```

*(Note: `--network host` is highly recommended for FRP servers to easily map all port forwards without needing to expose them individually.)*

### 2. Run as FRP Client (frpc)

To run as an FRP client, you can override the default command (`CMD`):

```bash
docker run -d \
  --name frpc \
  --restart always \
  -v /path/to/your/frpc.toml:/etc/frp/frpc.toml \
  ghcr.io/xiaoxianbuild/docker-frp:latest \
  frpc -c /etc/frp/frpc.toml
```

---

## Docker Compose Example

### FRP Server (frps)
```yaml
services:
  frps:
    image: ghcr.io/xiaoxianbuild/docker-frp:latest
    container_name: frps
    restart: always
    network_mode: host
    volumes:
      - ./frps.toml:/etc/frp/frps.toml
```

### FRP Client (frpc)
```yaml
services:
  frpc:
    image: ghcr.io/xiaoxianbuild/docker-frp:latest
    container_name: frpc
    restart: always
    command: frpc -c /etc/frp/frpc.toml
    volumes:
      - ./frpc.toml:/etc/frp/frpc.toml
```

---

## Build Configuration

- **Default FRP Version:** `0.68.1` (configurable via `--build-arg FRP_VERSION=xxx`)
- **Default Entrypoint/CMD:** `frps -c /etc/frp/frps.toml`
- **Default Configurations:** Basic template configuration files from the official FRP releases are pre-populated at `/etc/frp/frps.toml` and `/etc/frp/frpc.toml` inside the image.
