#!/bin/bash
# get_ip.sh — Detect public IPv4/IPv6 addresses via public APIs
# Output: JSON { "ipv4": "...", "ipv6": "..." }
# Returns null for an address type if unreachable or unavailable.

set -euo pipefail

IPV4=""
IPV6=""

# --- Detect IPv4 (try multiple sources for reliability) ---
for src in "https://api.ipify.org" "https://ifconfig.me" "https://ipv4.icanhazip.com"; do
    IPV4=$(curl -sf4 --max-time 5 "$src" 2>/dev/null || true)
    [ -n "$IPV4" ] && break
done

# --- Detect IPv6 (only if the host has IPv6 connectivity) ---
if curl -sf6 --max-time 5 "https://api64.ipify.org" -o /dev/null 2>/dev/null; then
    for src in "https://api64.ipify.org" "https://ifconfig.me" "https://ipv6.icanhazip.com"; do
        IPV6=$(curl -sf6 --max-time 5 "$src" 2>/dev/null || true)
        [ -n "$IPV6" ] && break
    done
fi

# Output as JSON
printf '{"ipv4":%s,"ipv6":%s}\n' \
    "$( [ -n "$IPV4" ] && echo "\"$IPV4\"" || echo null )" \
    "$( [ -n "$IPV6" ] && echo "\"$IPV6\"" || echo null )"
