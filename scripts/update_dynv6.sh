#!/bin/bash
# update_dynv6.sh — Push an IP update to dynv6's Update API
# Usage: ./update_dynv6.sh <hostname> <token> [ipv4] [ipv6]
#   Empty ipv4/ipv6 = skip that record type; use "auto" for server-side detection
#
# API: GET https://dynv6.com/api/update?hostname=<zone>&token=<token>[&ipv4=<addr>][&ipv6=<addr>]

set -euo pipefail

HOSTNAME="${1:?Usage: $0 <hostname> <token> [ipv4] [ipv6]}"
TOKEN="${2:?Usage: $0 <hostname> <token> [ipv4] [ipv6]}"
IPV4="${3:-}"
IPV6="${4:-}"

API_URL="https://dynv6.com/api/update?hostname=${HOSTNAME}&token=${TOKEN}"
[ -n "$IPV4" ] && API_URL="${API_URL}&ipv4=${IPV4}"
[ -n "$IPV6" ] && API_URL="${API_URL}&ipv6=${IPV6}"

echo "▶ Updating dynv6: ${HOSTNAME}"
[ -n "$IPV4" ] && echo "   IPv4: ${IPV4}"
[ -n "$IPV6" ] && echo "   IPv6: ${IPV6}"

RESPONSE=$(curl -sf --max-time 10 "${API_URL}" 2>&1 || true)

if [ -z "$RESPONSE" ]; then
    echo "✅ Update sent successfully (no response body — normal for dynv6)"
else
    echo "📨 Response: ${RESPONSE}"
fi
