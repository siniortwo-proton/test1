#!/bin/sh
set -e

# ── helpers ────────────────────────────────────────────────────────────────────
log()  { printf '\033[0;34m[INFO]\033[0m  %s\n' "$*"; }
ok()   { printf '\033[0;32m[ OK ]\033[0m  %s\n' "$*"; }
err()  { printf '\033[0;31m[ERR ]\033[0m  %s\n' "$*" >&2; exit 1; }
warn() { printf '\033[0;33m[WARN]\033[0m  %s\n' "$*"; }

# ── fetch latest xray release tag ─────────────────────────────────────────────
log "Fetching latest Xray-core release..."
LATEST=$(curl -fsSL \
  -H "Accept: application/vnd.github+json" \
  https://api.github.com/repos/XTLS/Xray-core/releases/latest \
  | grep '"tag_name"' | head -1 | cut -d'"' -f4)

[ -z "$LATEST" ] && err "Could not determine latest Xray version. Check your network."
log "Latest version: $LATEST"

# ── download ───────────────────────────────────────────────────────────────────
DOWNLOAD_URL="https://github.com/XTLS/Xray-core/releases/download/${LATEST}/Xray-linux-64.zip"
log "Downloading Xray from: $DOWNLOAD_URL"

curl -fsSL -o /tmp/xray.zip "$DOWNLOAD_URL" \
  || err "Download failed. URL may be unavailable: $DOWNLOAD_URL"

# ── verify download is a valid zip ─────────────────────────────────────────────
file /tmp/xray.zip | grep -q "Zip" \
  || err "Downloaded file is not a valid zip archive. Aborting."

# ── install ────────────────────────────────────────────────────────────────────
log "Extracting and installing Xray..."
unzip -q /tmp/xray.zip xray -d /tmp/ \
  || err "Failed to extract xray binary from archive."

chmod +x /tmp/xray
mv /tmp/xray /usr/local/bin/xray
rm -f /tmp/xray.zip

# ── sanity check ───────────────────────────────────────────────────────────────
/usr/local/bin/xray version > /dev/null 2>&1 \
  || err "Xray binary failed to execute after installation."

ok "Xray ${LATEST} installed successfully → /usr/local/bin/xray"
