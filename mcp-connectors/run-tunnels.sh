#!/usr/bin/env bash
# Expose the four local HTTP MCP connectors as PUBLIC HTTPS URLs via Cloudflare
# quick tunnels, so Claude Science (safeFetch = public-https-only) can register
# them as Remote connectors while the sandbox stays ON.
#
# Prereq: connectors running in HTTP mode (./run-http.sh) on 9001-9004.
#
# WARNING: quick-tunnel URLs are PUBLIC and UNAUTHENTICATED. Synthetic data only.
#          Stop them after the demo with ./stop-tunnels.sh.
set -uo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CF="${CLOUDFLARED:-$HOME/.local/bin/cloudflared}"
LOG="$HERE/.tunnel-logs"; mkdir -p "$LOG"

names=(order-db case-db variant-db report-db)
ports=(9001 9002 9003 9004)

for i in "${!names[@]}"; do
  n="${names[$i]}"; p="${ports[$i]}"
  : > "$LOG/$n.log"
  setsid nohup "$CF" tunnel --no-autoupdate --protocol http2 --url "http://localhost:$p" >"$LOG/$n.log" 2>&1 </dev/null &
done

echo "Started 4 cloudflared quick tunnels. Resolving public URLs..."
echo
for i in "${!names[@]}"; do
  n="${names[$i]}"
  url=$(timeout 45 grep -m1 -oE 'https://[a-z0-9-]+\.trycloudflare\.com' <(tail -n +1 -f "$LOG/$n.log") 2>/dev/null || true)
  if [ -n "$url" ]; then
    printf '  ns-%-11s  %s/mcp\n' "$n" "$url"
  else
    printf '  ns-%-11s  <no URL yet - check %s>\n' "$n" "$LOG/$n.log"
  fi
done
echo
echo "Register these (with /mcp) in Claude Science: Add connector -> Remote -> Streamable HTTP."
echo "Stop with: $HERE/stop-tunnels.sh"
