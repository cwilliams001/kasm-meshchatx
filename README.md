# KASM MeshChatX Workspace

[![Docker Pulls](https://img.shields.io/docker/pulls/williamsct1/kasm-meshchatx)](https://hub.docker.com/r/williamsct1/kasm-meshchatx)
[![Docker Image Size](https://img.shields.io/docker/image-size/williamsct1/kasm-meshchatx/latest)](https://hub.docker.com/r/williamsct1/kasm-meshchatx)
[![Docker Image Version](https://img.shields.io/docker/v/williamsct1/kasm-meshchatx/latest)](https://hub.docker.com/r/williamsct1/kasm-meshchatx/tags)
[![GitHub Workflow Status](https://img.shields.io/github/actions/workflow/status/cwilliams001/kasm-meshchatx/docker-build-push.yml)](https://github.com/cwilliams001/kasm-meshchatx/actions)

A custom KASM workspace for running [Reticulum MeshChatX](https://github.com/Quad4-Software/MeshChatX) — an extensively modified, feature-rich fork of [Reticulum MeshChat](https://github.com/liamcottle/reticulum-meshchat) by Liam Cottle, maintained by [Quad4 Software](https://meshchatx.com). MeshChatX is a decentralized chat client built on the Reticulum Network Stack.

> **Successor to [`kasm-meshchat`](https://github.com/cwilliams001/kasm-meshchat).** That repository wrapped the original `liamcottle/reticulum-meshchat`; this one wraps the MeshChatX fork. The old image (`williamsct1/kasm-meshchat`) remains available on Docker Hub but is no longer updated.

## Container Registry

The pre-built container image is available on Docker Hub:

- [williamsct1/kasm-meshchatx](https://hub.docker.com/r/williamsct1/kasm-meshchatx)
- Latest: `docker pull williamsct1/kasm-meshchatx:latest`
- Specific version: `docker pull williamsct1/kasm-meshchatx:4.6.2`

> The version tag corresponds to the MeshChatX release bundled in the image.

## Description

This KASM workspace provides a containerized environment for running MeshChatX with a web-based interface. It is built on top of the KASM Ubuntu Noble desktop image (Python 3.12) and installs MeshChatX from its official pre-built wheel.

## Why use KASM for MeshChatX?

### Remote access & portability
- Access your MeshChatX client from any device with a web browser
- Maintain consistent connections and configurations regardless of where you access from
- No need to install or configure MeshChatX on multiple devices

### Persistent configuration
- Your network connections, contacts, and settings persist between sessions
- Configuration remains consistent regardless of the device you use
- Maintain continuous connectivity to your mesh network

### Easy deployment
- Pre-configured environment with all necessary dependencies
- No build toolchain required (uses the upstream wheel)
- Automatic startup and connection to default Reticulum testnet nodes

## Features

- Pre-configured MeshChatX installation (from the official wheel)
- Web-based interface accessible through KASM
- Customizable Reticulum network interfaces
- Automatic startup of the MeshChatX service
- Desktop shortcut for easy access
- Persistent storage for configurations and connections

## Quick start: using the pre-built image

### Prerequisites

- A running KASM Workspaces installation
- Admin access to your KASM Workspaces instance

KASM single-server install docs: <https://kasmweb.com/docs/latest/index.html>

### Installation steps

1. Log into your KASM Workspaces admin interface.

2. Navigate to Workspaces.
   - Click **Workspaces** in the left sidebar
   - Click **Add Workspace**

3. Configure the new workspace details:
   - **Workspace Type**: Container
   - **Friendly Name**: MeshChatX (or your preferred name)
   - **Description**: Reticulum MeshChatX Client
   - **Thumbnail URL**: <https://raw.githubusercontent.com/markqvist/Reticulum/master/docs/source/graphics/rns_logo_512.png>
   - **Docker Image**: `williamsct1/kasm-meshchatx:latest`
   - **Docker Registry**: `https://index.docker.io/v1/`
   - **Persistent Profile Path**: `/mnt/kasm_profiles/{image_id}/{user_id}`
   - Click **Save**

4. Launch the workspace.
   - Return to the main KASM interface
   - Click the MeshChatX workspace icon
   - The workspace will launch with MeshChatX starting automatically

5. Using MeshChatX:
   - MeshChatX starts automatically when the workspace launches
   - The web interface opens automatically in Chrome
   - Connections and settings persist between sessions via the persistent profile

![MeshChatX Demo](assets/kasm-meshchatx-demo.gif)

## Building your own image

### Prerequisites

- Docker installed on your system
- Git for cloning the repository

### Build steps

1. Clone this repository:

   ```bash
   git clone https://github.com/cwilliams001/kasm-meshchatx.git
   cd kasm-meshchatx
   ```

2. Build the Docker image (replace `<version>` with the MeshChatX release you want — see the [releases page](https://github.com/Quad4-Software/MeshChatX/releases)):

   ```bash
   docker build \
     --build-arg MESHCHATX_VERSION=4.6.2 \
     -t yourusername/kasm-meshchatx:latest .
   ```

3. (Optional) Push to Docker Hub:

   ```bash
   docker push yourusername/kasm-meshchatx:latest
   ```

## Configuration

### Reticulum network interfaces

The default configuration includes several pre-configured network interfaces. Customize them by editing the `config` file before building, or by editing the live config at `~/.reticulum/config` inside a running workspace.

The default configuration includes:

- Default Interface (`AutoInterface`) — commented out by default
- RNS Testnet BetweenTheBorders
- RNS Testnet Amsterdam

### Runtime layout

| Path inside the container | Purpose |
| --- | --- |
| `~/.reticulum/config` | Reticulum stack config (interfaces, transport, logging) |
| `~/meshchatx-storage/` | MeshChatX databases, identities, settings |

Both directories live under the KASM user's home, so they are preserved by KASM's persistent profile mount.

### MeshChatX runtime flags used here

The startup script runs:

```bash
meshchatx \
  --headless \
  --no-https \
  --host 127.0.0.1 \
  --port 8000 \
  --storage-dir "$HOME/meshchatx-storage" \
  --reticulum-config-dir "$HOME/.reticulum"
```

`--no-https` is set because MeshChatX otherwise serves over HTTPS with a self-signed certificate, which would trigger a warning in the auto-launched Chrome window. The server only listens on localhost inside the container, so plain HTTP is appropriate here.

### Troubleshooting

If MeshChatX doesn't start automatically:

1. Open a terminal in the workspace
2. Run: `/usr/local/bin/start-meshchatx.sh`

To restart MeshChatX:

1. Open a terminal
2. Run: `pkill -f meshchatx`
3. Then run: `/usr/local/bin/start-meshchatx.sh`

## Notes

- The workspace uses persistent storage, so your MeshChatX configuration and connections are saved between sessions.
- The container auto-connects to the default Reticulum testnet nodes shipped in the `config` file.
- You can modify the network configuration by editing `~/.reticulum/config` inside a running workspace, or by editing the `config` file in this repo and rebuilding.

## License

This project is licensed under the [MIT License](LICENSE) — see the LICENSE file for details.

## Acknowledgments

- [Reticulum](https://github.com/markqvist/Reticulum) by Mark Qvist
- [Reticulum MeshChat](https://github.com/liamcottle/reticulum-meshchat) by Liam Cottle (the project MeshChatX is forked from)
- [Reticulum MeshChatX](https://github.com/Quad4-Software/MeshChatX) by Quad4 Software
- [KASM Workspaces](https://www.kasmweb.com/) for the base container images
