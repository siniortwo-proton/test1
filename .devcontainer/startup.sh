#!/bin/bash
set -e

# ── helpers ────────────────────────────────────────────────────────────────────
log()  { printf '\033[0;34m[INFO]\033[0m  %s\n' "$*"; }
ok()   { printf '\033[0;32m[ OK ]\033[0m  %s\n' "$*"; }
err()  { printf '\033[0;31m[ERR ]\033[0m  %s\n' "$*" >&2; exit 1; }
warn() { printf '\033[0;33m[WARN]\033[0m  %s\n' "$*"; }
line() { printf '%.0s─' {1..62}; printf '\n'; }

# ── validate environment ───────────────────────────────────────────────────────
log "Validating environment..."

[ -z "$CODESPACE_NAME" ] && err "CODESPACE_NAME is not set. Are you running inside a Codespace?"
[ -f "/usr/local/bin/xray" ] || err "Xray binary not found at /usr/local/bin/xray"
[ -f "/etc/config.template.json" ] || err "Config template not found at /etc/config.template.json"

ok "Environment OK"

# ── resolve UUID ───────────────────────────────────────────────────────────────
# Priority: 1) GitHub Secret (VLESS_UUID) → 2) generate fresh one
if [ -n "$VLESS_UUID" ]; then
  # basic UUID format validation
  echo "$VLESS_UUID" | grep -qE \
    '^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$' \
    || err "VLESS_UUID secret is set but has invalid UUID format."
  UUID="$VLESS_UUID"
  log "Using UUID from VLESS_UUID secret"
else
  UUID=$(cat /proc/sys/kernel/random/uuid 2>/dev/null \
    || python3 -c "import uuid; print(uuid.uuid4())" 2>/dev/null \
    || err "Cannot generate UUID — no /proc/sys/kernel/random/uuid or python3")
  warn "No VLESS_UUID secret found. Generated a random UUID for this session."
  warn "Set VLESS_UUID in your Codespace secrets to keep it stable across restarts."
fi

ok "UUID resolved: $UUID"

# ── build final config ─────────────────────────────────────────────────────────
log "Building Xray config..."
sed "s/__UUID__/$UUID/" /etc/config.template.json > /etc/config.json \
  || err "Failed to write config from template."

# verify the resulting JSON is parseable
python3 -c "import json,sys; json.load(open('/etc/config.json'))" 2>/dev/null \
  || err "Generated config.json is not valid JSON. Template may be corrupted."

ok "Config written to /etc/config.json"

# ── build connection details ───────────────────────────────────────────────────
HOST="${CODESPACE_NAME}-443.app.github.dev"
VLESS_LINK="vless://${UUID}@${HOST}:443?encryption=none&security=tls&type=xhttp&mode=packet-up&sni=${HOST}&path=%2F#G2Ray-${CODESPACE_NAME}"

# ── print banner ───────────────────────────────────────────────────────────────
echo ""
line
printf '  🚀  G2Ray — Xray Proxy Service\n'
line
echo ""
printf '  %-18s %s\n' "Status:"    "Running"
printf '  %-18s %s\n' "Host:"      "$HOST"
printf '  %-18s %s\n' "Port:"      "443"
printf '  %-18s %s\n' "Protocol:"  "VLESS"
printf '  %-18s %s\n' "Transport:" "xhttp / packet-up"
printf '  %-18s %s\n' "TLS:"       "enabled"
printf '  %-18s %s\n' "UUID:"      "$UUID"
echo ""
line
printf '  📋  VLESS Link (import into V2RayNG / Clash Meta):\n'
line
echo ""
printf '  %s\n' "$VLESS_LINK"
echo ""
line
echo ""

# ── wait for port to be forwarded ─────────────────────────────────────────────
log "Waiting for port 443 to be forwarded by Codespace..."
WAIT=0
MAX_WAIT=30
until curl -sk --max-time 2 "https://${HOST}" > /dev/null 2>&1; do
  sleep 2
  WAIT=$((WAIT + 2))
  if [ "$WAIT" -ge "$MAX_WAIT" ]; then
    warn "Port 443 does not appear reachable yet. Xray will still start."
    warn "If the connection fails, try reloading the Codespace."
    break
  fi
done
[ "$WAIT" -lt "$MAX_WAIT" ] && ok "Port 443 is reachable externally."

# ── launch xray ───────────────────────────────────────────────────────────────
log "Starting Xray..."
exec /usr/local/bin/xray run -c /etc/config.json
