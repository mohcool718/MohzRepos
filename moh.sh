#!/usr/bin/env bash
set -euo pipefail

# Cloudflared Installer for Ubuntu Server (no login)
# This script installs cloudflared and sets up basic directory structure.
# Does NOT run 'cloudflared login'

# Optional: set CF_VERSION to pin to a specific version
CF_VERSION="${CF_VERSION:-latest}"

ARCH="$(uname -m)"
case "$ARCH" in
  x86_64|amd64) ARCH_TAG="amd64" ;;
  aarch64|arm64) ARCH_TAG="arm64" ;;
  *) echo "Unsupported architecture: $ARCH"; exit 1 ;;
esac

log() { echo "==> $*"; }

if [[ $EUID -ne 0 ]]; then
  log "Please run as root (e.g., sudo $0)"
  exit 1
fi

log "Installing cloudflared (version: $CF_VERSION) for Ubuntu..."

TMPDIR="$(mktemp -d)"
cd "$TMPDIR"

# Download .deb from GitHub release
if [[ "$CF_VERSION" == "latest" ]]; then
  URL="https://github.com/cloudflare/cloudflared/releases/latest/download/cloudflared-linux-${ARCH_TAG}.deb"
else
  URL="https://github.com/cloudflare/cloudflared/releases/download/${CF_VERSION}/cloudflared-linux-${ARCH_TAG}.deb"
fi

log "Downloading: $URL"
curl -fsSLO "$URL"

log "Installing .deb..."
dpkg -i "cloudflared-linux-${ARCH_TAG}.deb" || apt-get -f install -y

log "cloudflared installed at: $(command -v cloudflared)"
cloudflared --version || true

log "Creating /etc/cloudflared directory..."
mkdir -p /etc/cloudflared
chmod 755 /etc/cloudflared

log "Installation complete. No tunnel or login has been performed."

# Optional systemd setup (stub service, not enabled)
log "You may now configure tunnels manually using credentials and config.yml"
log "To start a tunnel, use: cloudflared tunnel run <NAME>"

# Clean up
cd /
rm -rf "$TMPDIR"
