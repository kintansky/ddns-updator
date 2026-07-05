#!/bin/bash
# ddns.sh — DDNS orchestration script
#
# Workflow:
#   1. Detect current public IPv4 / IPv6 via public APIs
#   2. Compare against last-known addresses (stored in state.json)
#   3. If changed, push update to the DDNS provider via its API
#   4. Persist new addresses to state.json
#
# Config:  ~/.config/picoclaw-ddns/config.json  (chmod 600)
# State:   ~/.config/picoclaw-ddns/state.json   (auto-managed)
# Log:     stderr / stdout

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# --- Config paths ---
# CONFIG_FILE env var overrides the default path (useful for multi-domain)
if [ -n "${CONFIG_FILE:-}" ]; then
    CONFIG_PATH="$CONFIG_FILE"
else
    CONFIG_PATH="${HOME}/.config/picoclaw-ddns/config.json"
fi
CONFIG_DIR="$(dirname "$CONFIG_PATH")"
STATE_FILE="${CONFIG_DIR}/state.json"

# --- Colour helpers ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${CYAN}═══════════════════════════════════════${NC}"
echo -e "${CYAN}  🦞 PicoClaw DDNS Updater${NC}"
echo -e "${CYAN}═══════════════════════════════════════${NC}"

# --- Config check ---
if [ ! -f "$CONFIG_PATH" ]; then
    echo -e "${RED}❌ Config not found: ${CONFIG_PATH}${NC}"
    echo "Create it with:"
    cat <<'EOF'
{
  "provider": "dynv6",
  "dynv6": {
    "hostname": "yourname.dynv6.net",
    "token": "your-http-token"
  }
}
EOF
    echo ""
    echo "Then lock permissions: chmod 600 ${CONFIG_PATH}"
    exit 1
fi

# --- Permission warning ---
PERMS=$(stat -c "%a" "$CONFIG_PATH" 2>/dev/null || stat -f "%OLp" "$CONFIG_PATH" 2>/dev/null)
if [ "$PERMS" != "600" ] && [ "${PERMS: -3}" != "600" ]; then
    echo -e "${YELLOW}⚠️  Config permissions are ${PERMS} (should be 600). Run:${NC}"
    echo "   chmod 600 ${CONFIG_PATH}"
fi

# --- Read config ---
HOSTNAME=$(jq -r '.dynv6.hostname // empty' "$CONFIG_PATH")
TOKEN=$(jq -r '.dynv6.token // empty' "$CONFIG_PATH")

if [ -z "$HOSTNAME" ] || [ -z "$TOKEN" ]; then
    echo -e "${RED}❌ Config missing hostname or token${NC}"
    exit 1
fi

echo -e "${GREEN}📋 Domain: ${HOSTNAME}${NC}"

# --- Fetch current IPs ---
echo -e "${YELLOW}🌐 Detecting public IPs...${NC}"
IP_JSON=$("${SCRIPT_DIR}/get_ip.sh")
CURRENT_IPV4=$(echo "$IP_JSON" | jq -r '.ipv4 // empty')
CURRENT_IPV6=$(echo "$IP_JSON" | jq -r '.ipv6 // empty')

echo "   IPv4: ${CURRENT_IPV4:-(none)}"
echo "   IPv6: ${CURRENT_IPV6:-(none)}"

# --- Load last-known state ---
LAST_IPV4=""
LAST_IPV6=""
if [ -f "$STATE_FILE" ]; then
    LAST_IPV4=$(jq -r '.ipv4 // empty' "$STATE_FILE")
    LAST_IPV6=$(jq -r '.ipv6 // empty' "$STATE_FILE")
fi

# --- Diff ---
NEED_UPDATE=false
CHANGED=""

if [ -n "$CURRENT_IPV4" ] && [ "$CURRENT_IPV4" != "$LAST_IPV4" ]; then
    NEED_UPDATE=true
    CHANGED="${CHANGED} IPv4(${LAST_IPV4:-(none)} → ${CURRENT_IPV4})"
fi

if [ -n "$CURRENT_IPV6" ] && [ "$CURRENT_IPV6" != "$LAST_IPV6" ]; then
    NEED_UPDATE=true
    CHANGED="${CHANGED} IPv6(${LAST_IPV6:-(none)} → ${CURRENT_IPV6})"
fi

if [ "$NEED_UPDATE" = true ]; then
    echo -e "${YELLOW}🔄 IPs changed:${CHANGED}${NC}"
    echo -e "${YELLOW}📤 Pushing DDNS update...${NC}"

    "${SCRIPT_DIR}/update_dynv6.sh" "$HOSTNAME" "$TOKEN" "$CURRENT_IPV4" "$CURRENT_IPV6"

    # Persist new state
    mkdir -p "$CONFIG_DIR"
    echo "{\"ipv4\":\"$CURRENT_IPV4\",\"ipv6\":\"$CURRENT_IPV6\",\"updated\":\"$(date -Iseconds)\"}" > "$STATE_FILE"
    chmod 600 "$STATE_FILE"

    echo -e "${GREEN}✅ DDNS update complete!${NC}"
else
    echo -e "${GREEN}✅ IPs unchanged — nothing to update${NC}"
    echo "   IPv4: ${LAST_IPV4:-(none)}"
    echo "   IPv6: ${LAST_IPV6:-(none)}"
fi

echo -e "${CYAN}═══════════════════════════════════════${NC}"
